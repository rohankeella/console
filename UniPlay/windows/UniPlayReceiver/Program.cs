using UniPlay.Communication;
using UniPlay.Diagnostics;
using UniPlay.GamepadAdapter;
using UniPlay.InputEngine;

namespace UniPlay.Receiver;

public static class Program
{
    public static async Task Main(string[] args)
    {
        int port = args.Length > 0 && int.TryParse(args[0], out int parsed)
            ? parsed
            : ProtocolConstants.DefaultPort;

        using var cts = new CancellationTokenSource();
        Console.CancelKeyPress += (_, e) =>
        {
            e.Cancel = true;
            cts.Cancel();
        };

        using var udpServer = new UdpServer(port);
        using var tcpServer = new TcpServer(port);
        using IVirtualGamepad gamepad = new ViGEmGamepadAdapter();
        var processor = new InputProcessor();
        var tracker = new PacketLossTracker();
        object sync = new();
        ProcessedInput? lastLogged = null;

        gamepad.Connect();
        Console.WriteLine($"UniPlayReceiver listening on UDP & TCP :{port} (Ctrl+C to stop)");

        ReadOnlyMemory<byte>? HandlePacket(ReadOnlyMemory<byte> payload, string transport)
        {
            if (!PacketCodec.TryDecodeHeader(payload.Span, out var header))
            {
                return null;
            }

            if (header.Type == PacketType.Heartbeat || header.Type == PacketType.Handshake)
            {
                byte[] ack = new byte[ProtocolConstants.HeaderLength + 2];
                int len = PacketCodec.EncodeAck(ack, header.Sequence);
                return ack.AsMemory(0, len);
            }

            if (PacketCodec.TryDecodeInputState(payload.Span, out header, out var raw))
            {
                ProcessedInput processed;
                bool shouldLog = false;
                lock (sync)
                {
                    tracker.Record(header.Sequence);
                    processed = processor.Process(in raw);
                    gamepad.SubmitReport(in processed);
                    if (lastLogged is null || !processed.Equals(lastLogged.Value))
                    {
                        lastLogged = processed;
                        shouldLog = true;
                    }
                }

                if (shouldLog)
                {
                    Console.WriteLine(
                        $"[{transport} RX #{header.Sequence}] Buttons=0x{processed.Buttons:X4} " +
                        $"LS=({processed.LeftStickX},{processed.LeftStickY}) " +
                        $"RS=({processed.RightStickX},{processed.RightStickY}) " +
                        $"LT={processed.LeftTrigger} RT={processed.RightTrigger}");
                }
            }

            return null;
        }

        Task udpTask = udpServer.RunAsync(async (payload, remote) =>
        {
            var reply = HandlePacket(payload, "UDP");
            if (reply is { } ack)
            {
                await udpServer.SendAsync(ack, remote, cts.Token).ConfigureAwait(false);
            }
        }, cts.Token);

        Task tcpTask = tcpServer.RunAsync(async (payload, stream) =>
        {
            var reply = HandlePacket(payload, "USB-TCP");
            if (reply is { } ack)
            {
                await stream.WriteAsync(ack, cts.Token).ConfigureAwait(false);
            }
        }, cts.Token);

        await Task.WhenAll(udpTask, tcpTask);

        var stats = tracker.Snapshot();
        Console.WriteLine($"Shutdown. Received={stats.PacketsReceived}, Dropped={stats.PacketsDropped}");
    }
}

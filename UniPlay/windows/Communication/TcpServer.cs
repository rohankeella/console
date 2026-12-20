using System.Buffers.Binary;
using System.Net;
using System.Net.Sockets;

namespace UniPlay.Communication;

/// <summary>
/// Self-framed TCP server for USB connections via <c>adb reverse tcp:26760 tcp:26760</c>.
/// </summary>
public sealed class TcpServer : IDisposable
{
    private readonly TcpListener _listener;

    public TcpServer(int port = ProtocolConstants.DefaultPort)
    {
        Port = port;
        _listener = new TcpListener(IPAddress.Any, port);
        _listener.Server.NoDelay = true;
    }

    public int Port { get; }

    public async Task RunAsync(
        Func<ReadOnlyMemory<byte>, Stream, ValueTask> onPacket,
        CancellationToken cancellationToken)
    {
        _listener.Start();
        try
        {
            while (!cancellationToken.IsCancellationRequested)
            {
                TcpClient client;
                try
                {
                    client = await _listener.AcceptTcpClientAsync(cancellationToken).ConfigureAwait(false);
                }
                catch (OperationCanceledException)
                {
                    break;
                }

                client.NoDelay = true;
                _ = HandleClientAsync(client, onPacket, cancellationToken);
            }
        }
        finally
        {
            _listener.Stop();
        }
    }

    private static async Task HandleClientAsync(
        TcpClient client,
        Func<ReadOnlyMemory<byte>, Stream, ValueTask> onPacket,
        CancellationToken cancellationToken)
    {
        using (client)
        await using (NetworkStream stream = client.GetStream())
        {
            byte[] headerBuf = new byte[ProtocolConstants.HeaderLength];
            while (!cancellationToken.IsCancellationRequested)
            {
                if (!await ReadExactAsync(stream, headerBuf, cancellationToken).ConfigureAwait(false))
                {
                    break;
                }

                ushort magic = BinaryPrimitives.ReadUInt16BigEndian(headerBuf.AsSpan(0, 2));
                if (magic != ProtocolConstants.Magic)
                {
                    break;
                }

                ushort payloadLen = BinaryPrimitives.ReadUInt16BigEndian(headerBuf.AsSpan(6, 2));
                if (payloadLen > 1024)
                {
                    break;
                }

                byte[] packet = new byte[ProtocolConstants.HeaderLength + payloadLen];
                Buffer.BlockCopy(headerBuf, 0, packet, 0, ProtocolConstants.HeaderLength);
                if (payloadLen > 0 &&
                    !await ReadExactAsync(stream, packet.AsMemory(ProtocolConstants.HeaderLength, payloadLen), cancellationToken).ConfigureAwait(false))
                {
                    break;
                }

                await onPacket(packet, stream).ConfigureAwait(false);
            }
        }
    }

    private static async Task<bool> ReadExactAsync(
        Stream stream,
        Memory<byte> buffer,
        CancellationToken cancellationToken)
    {
        int offset = 0;
        while (offset < buffer.Length)
        {
            int read = await stream.ReadAsync(buffer[offset..], cancellationToken).ConfigureAwait(false);
            if (read == 0)
            {
                return false;
            }
            offset += read;
        }
        return true;
    }

    public void Dispose() => _listener.Stop();
}

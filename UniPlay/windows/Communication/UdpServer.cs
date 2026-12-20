using System.Net;
using System.Net.Sockets;

namespace UniPlay.Communication;

public sealed class UdpServer : IDisposable
{
    private readonly UdpClient _client;

    public UdpServer(int port = ProtocolConstants.DefaultPort)
    {
        Port = port;
        _client = new UdpClient(new IPEndPoint(IPAddress.Any, port));
    }

    public int Port { get; }

    public async Task RunAsync(
        Func<ReadOnlyMemory<byte>, IPEndPoint, ValueTask> onDatagram,
        CancellationToken cancellationToken)
    {
        while (!cancellationToken.IsCancellationRequested)
        {
            UdpReceiveResult result;
            try
            {
                result = await _client.ReceiveAsync(cancellationToken).ConfigureAwait(false);
            }
            catch (OperationCanceledException)
            {
                break;
            }

            await onDatagram(result.Buffer, result.RemoteEndPoint).ConfigureAwait(false);
        }
    }

    public ValueTask<int> SendAsync(ReadOnlyMemory<byte> datagram, IPEndPoint remoteEndPoint, CancellationToken cancellationToken = default)
        => _client.SendAsync(datagram, remoteEndPoint, cancellationToken);

    public void Dispose() => _client.Dispose();
}

using UniPlay.Communication;
using Xunit;

namespace UniPlay.Receiver.Tests;

public sealed class PacketCodecTests
{
    [Fact]
    public void EncodeAndDecodeInputState_RoundTripsAllFields()
    {
        var original = new RawInputState(
            TimestampMs: 987654,
            Buttons: 0x0021,
            LeftStickX: 32767,
            LeftStickY: -32768,
            RightStickX: -1200,
            RightStickY: 4500,
            LeftTrigger: 128,
            RightTrigger: 255);

        Span<byte> buffer = stackalloc byte[24];
        int written = PacketCodec.EncodeInputState(buffer, sequence: 77, in original);

        Assert.Equal(24, written);
        Assert.True(PacketCodec.TryDecodeInputState(buffer, out var header, out var decoded));
        Assert.Equal(ProtocolConstants.Magic, header.Magic);
        Assert.Equal(ProtocolConstants.Version, header.Version);
        Assert.Equal(PacketType.InputState, header.Type);
        Assert.Equal((ushort)77, header.Sequence);
        Assert.Equal(original, decoded);
    }

    [Fact]
    public void TryDecodeInputState_RejectsInvalidMagic()
    {
        byte[] invalid = new byte[24];
        Assert.False(PacketCodec.TryDecodeInputState(invalid, out _, out _));
    }
}

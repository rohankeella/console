using System.Buffers.Binary;

namespace UniPlay.Communication;

/// <summary>
/// Big-endian binary codec aligned with <c>protocol/packet-schema.md</c>.
/// </summary>
public static class PacketCodec
{
    public static bool TryDecodeHeader(ReadOnlySpan<byte> buffer, out PacketHeader header)
    {
        header = default;
        if (buffer.Length < ProtocolConstants.HeaderLength)
        {
            return false;
        }

        ushort magic = BinaryPrimitives.ReadUInt16BigEndian(buffer[0..2]);
        byte version = buffer[2];
        byte typeByte = buffer[3];
        ushort sequence = BinaryPrimitives.ReadUInt16BigEndian(buffer[4..6]);
        ushort payloadLen = BinaryPrimitives.ReadUInt16BigEndian(buffer[6..8]);

        if (magic != ProtocolConstants.Magic || version != ProtocolConstants.Version)
        {
            return false;
        }

        header = new PacketHeader(magic, version, (PacketType)typeByte, sequence, payloadLen);
        return true;
    }

    public static bool TryDecodeInputState(
        ReadOnlySpan<byte> packet,
        out PacketHeader header,
        out RawInputState state)
    {
        state = default;
        if (!TryDecodeHeader(packet, out header))
        {
            return false;
        }

        if (header.Type != PacketType.InputState ||
            header.PayloadLength != ProtocolConstants.InputStatePayloadLength ||
            packet.Length < ProtocolConstants.HeaderLength + ProtocolConstants.InputStatePayloadLength)
        {
            return false;
        }

        var payload = packet[ProtocolConstants.HeaderLength..];
        uint timestampMs = BinaryPrimitives.ReadUInt32BigEndian(payload[0..4]);
        ushort buttons = BinaryPrimitives.ReadUInt16BigEndian(payload[4..6]);
        short lx = BinaryPrimitives.ReadInt16BigEndian(payload[6..8]);
        short ly = BinaryPrimitives.ReadInt16BigEndian(payload[8..10]);
        short rx = BinaryPrimitives.ReadInt16BigEndian(payload[10..12]);
        short ry = BinaryPrimitives.ReadInt16BigEndian(payload[12..14]);
        byte lt = payload[14];
        byte rt = payload[15];

        state = new RawInputState(timestampMs, buttons, lx, ly, rx, ry, lt, rt);
        return true;
    }

    public static int EncodeInputState(Span<byte> destination, ushort sequence, in RawInputState state)
    {
        const int totalLength = ProtocolConstants.HeaderLength + ProtocolConstants.InputStatePayloadLength;
        if (destination.Length < totalLength)
        {
            throw new ArgumentException($"Destination buffer must be at least {totalLength} bytes.", nameof(destination));
        }

        BinaryPrimitives.WriteUInt16BigEndian(destination[0..2], ProtocolConstants.Magic);
        destination[2] = ProtocolConstants.Version;
        destination[3] = (byte)PacketType.InputState;
        BinaryPrimitives.WriteUInt16BigEndian(destination[4..6], sequence);
        BinaryPrimitives.WriteUInt16BigEndian(destination[6..8], ProtocolConstants.InputStatePayloadLength);

        var payload = destination[ProtocolConstants.HeaderLength..];
        BinaryPrimitives.WriteUInt32BigEndian(payload[0..4], state.TimestampMs);
        BinaryPrimitives.WriteUInt16BigEndian(payload[4..6], state.Buttons);
        BinaryPrimitives.WriteInt16BigEndian(payload[6..8], state.LeftStickX);
        BinaryPrimitives.WriteInt16BigEndian(payload[8..10], state.LeftStickY);
        BinaryPrimitives.WriteInt16BigEndian(payload[10..12], state.RightStickX);
        BinaryPrimitives.WriteInt16BigEndian(payload[12..14], state.RightStickY);
        payload[14] = state.LeftTrigger;
        payload[15] = state.RightTrigger;

        return totalLength;
    }

    public static int EncodeAck(Span<byte> destination, ushort sequence)
    {
        const int totalLength = ProtocolConstants.HeaderLength + 2;
        if (destination.Length < totalLength)
        {
            throw new ArgumentException($"Destination buffer must be at least {totalLength} bytes.", nameof(destination));
        }

        BinaryPrimitives.WriteUInt16BigEndian(destination[0..2], ProtocolConstants.Magic);
        destination[2] = ProtocolConstants.Version;
        destination[3] = (byte)PacketType.Ack;
        BinaryPrimitives.WriteUInt16BigEndian(destination[4..6], sequence);
        BinaryPrimitives.WriteUInt16BigEndian(destination[6..8], 2);
        BinaryPrimitives.WriteUInt16BigEndian(destination[8..10], sequence);
        return totalLength;
    }
}

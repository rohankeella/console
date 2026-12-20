namespace UniPlay.Communication;

public static class ProtocolConstants
{
    public const ushort Magic = 0x5550; // "UP"
    public const byte Version = 0x01;
    public const int DefaultPort = 26760;
    public const int HeaderLength = 8;
    public const int InputStatePayloadLength = 16;
}

public enum PacketType : byte
{
    Heartbeat = 0x01,
    InputState = 0x02,
    Handshake = 0x03,
    HapticFeedback = 0x04,
    Ack = 0x05,
}

public readonly record struct PacketHeader(
    ushort Magic,
    byte Version,
    PacketType Type,
    ushort Sequence,
    ushort PayloadLength);

public readonly record struct RawInputState(
    uint TimestampMs,
    ushort Buttons,
    short LeftStickX,
    short LeftStickY,
    short RightStickX,
    short RightStickY,
    byte LeftTrigger,
    byte RightTrigger);

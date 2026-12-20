/// Protocol and transport constants aligned with `protocol/packet-schema.md`.
class UniPlayConstants {
  UniPlayConstants._();

  static const int packetMagic = 0x5550; // "UP"
  static const int protocolVersion = 1;
  static const int defaultUdpPort = 26760;
  static const int headerLength = 8;
  static const int inputStatePayloadLength = 16;

  static const int typeHeartbeat = 0x01;
  static const int typeInputState = 0x02;
  static const int typeHandshake = 0x03;
  static const int typeHapticFeedback = 0x04;
  static const int typeAck = 0x05;
}

/// Digital button bitmask values aligned with `protocol/input-mapping.md`.
class GamepadButtonMask {
  GamepadButtonMask._();

  static const int a = 1 << 0;
  static const int b = 1 << 1;
  static const int x = 1 << 2;
  static const int y = 1 << 3;
  static const int lb = 1 << 4;
  static const int rb = 1 << 5;
  static const int back = 1 << 6;
  static const int start = 1 << 7;
  static const int ls = 1 << 8;
  static const int rs = 1 << 9;
  static const int dpadUp = 1 << 10;
  static const int dpadDown = 1 << 11;
  static const int dpadLeft = 1 << 12;
  static const int dpadRight = 1 << 13;
  static const int guide = 1 << 14;
}

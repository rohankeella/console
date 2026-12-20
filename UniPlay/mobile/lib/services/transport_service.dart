import 'dart:typed_data';

import '../core/constants.dart';

/// Supported transport modes between the mobile app and `UniPlayReceiver`.
enum ConnectionMode {
  /// Wireless LAN or Android USB Tethering via UDP (`:26760`).
  wifiUdp,

  /// Wired USB Debugging via `adb reverse tcp:26760 tcp:26760` (`127.0.0.1:26760`).
  usbAdbTcp,
}

/// Shared contract for UDP and USB-TCP transports.
abstract class ControllerTransport {
  void Function(bool connected)? onConnectionStatusChanged;

  bool get isSocketOpen;
  bool get isAckActive;

  Future<void> connect(
    String host, {
    int port = UniPlayConstants.defaultUdpPort,
  });

  int sendBytes(Uint8List payload);

  Future<void> disconnect();

  static Uint8List buildHeartbeatPacket(int sequence) {
    final data = ByteData(UniPlayConstants.headerLength + 8);
    data.setUint16(0, UniPlayConstants.packetMagic, Endian.big);
    data.setUint8(2, UniPlayConstants.protocolVersion);
    data.setUint8(3, UniPlayConstants.typeHeartbeat);
    data.setUint16(4, sequence & 0xFFFF, Endian.big);
    data.setUint16(6, 8, Endian.big);
    data.setUint32(
      8,
      DateTime.now().millisecondsSinceEpoch & 0xFFFFFFFF,
      Endian.big,
    );
    data.setUint32(12, 1, Endian.big);
    return data.buffer.asUint8List();
  }

  static bool isValidAckPacket(Uint8List bytes) {
    if (bytes.length < UniPlayConstants.headerLength) return false;
    final view = ByteData.sublistView(bytes);
    return view.getUint16(0, Endian.big) == UniPlayConstants.packetMagic &&
        view.getUint8(2) == UniPlayConstants.protocolVersion &&
        view.getUint8(3) == UniPlayConstants.typeAck;
  }
}

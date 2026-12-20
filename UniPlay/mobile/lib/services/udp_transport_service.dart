import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../core/constants.dart';
import 'transport_service.dart';

/// UDP socket transport for Wi-Fi LAN or Android USB RNDIS Tethering.
class UdpTransportService implements ControllerTransport {
  RawDatagramSocket? _socket;
  InternetAddress? _targetAddress;
  int _targetPort = UniPlayConstants.defaultUdpPort;
  StreamSubscription<RawSocketEvent>? _subscription;
  Timer? _heartbeatTimer;
  DateTime? _lastAckAt;
  int _heartbeatSeq = 1;

  @override
  void Function(bool connected)? onConnectionStatusChanged;

  @override
  bool get isSocketOpen => _socket != null && _targetAddress != null;

  @override
  bool get isAckActive {
    final last = _lastAckAt;
    if (last == null) return false;
    return DateTime.now().difference(last) < const Duration(seconds: 3);
  }

  @override
  Future<void> connect(
    String host, {
    int port = UniPlayConstants.defaultUdpPort,
  }) async {
    await disconnect();
    final addresses = await InternetAddress.lookup(host);
    if (addresses.isEmpty) {
      throw SocketException('Unable to resolve host: $host');
    }
    _targetAddress = addresses.first;
    _targetPort = port;
    _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);

    _subscription = _socket!.listen((event) {
      if (event != RawSocketEvent.read) return;
      final datagram = _socket?.receive();
      if (datagram == null) return;
      if (ControllerTransport.isValidAckPacket(datagram.data)) {
        final wasActive = isAckActive;
        _lastAckAt = DateTime.now();
        if (!wasActive) {
          onConnectionStatusChanged?.call(true);
        }
      }
    });

    _sendHeartbeat();
    _heartbeatTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        _sendHeartbeat();
        if (!isAckActive) {
          onConnectionStatusChanged?.call(false);
        }
      },
    );
  }

  void _sendHeartbeat() {
    sendBytes(ControllerTransport.buildHeartbeatPacket(_heartbeatSeq++));
  }

  @override
  int sendBytes(Uint8List payload) {
    final socket = _socket;
    final target = _targetAddress;
    if (socket == null || target == null) {
      return 0;
    }
    return socket.send(payload, target, _targetPort);
  }

  @override
  Future<void> disconnect() async {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    await _subscription?.cancel();
    _subscription = null;
    _socket?.close();
    _socket = null;
    _targetAddress = null;
    _lastAckAt = null;
    onConnectionStatusChanged?.call(false);
  }
}

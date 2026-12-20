import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../core/constants.dart';
import 'transport_service.dart';

/// Wired USB TCP transport used with `adb reverse tcp:26760 tcp:26760`.
class TcpTransportService implements ControllerTransport {
  Socket? _socket;
  StreamSubscription<Uint8List>? _subscription;
  Timer? _heartbeatTimer;
  DateTime? _lastAckAt;
  int _heartbeatSeq = 1;
  final List<int> _rxBuffer = <int>[];

  @override
  void Function(bool connected)? onConnectionStatusChanged;

  @override
  bool get isSocketOpen => _socket != null;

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
    final socket = await Socket.connect(
      host,
      port,
      timeout: const Duration(seconds: 3),
    );
    socket.setOption(SocketOption.tcpNoDelay, true);
    _socket = socket;

    _subscription = socket.listen(
      _onData,
      onError: (_) => disconnect(),
      onDone: () => disconnect(),
      cancelOnError: true,
    );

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

  void _onData(Uint8List chunk) {
    _rxBuffer.addAll(chunk);
    while (_rxBuffer.length >= UniPlayConstants.headerLength) {
      final headerBytes = Uint8List.fromList(
        _rxBuffer.sublist(0, UniPlayConstants.headerLength),
      );
      final view = ByteData.sublistView(headerBytes);
      if (view.getUint16(0, Endian.big) != UniPlayConstants.packetMagic) {
        _rxBuffer.clear();
        return;
      }
      final payloadLen = view.getUint16(6, Endian.big);
      final totalLen = UniPlayConstants.headerLength + payloadLen;
      if (_rxBuffer.length < totalLen) {
        return;
      }
      final packet = Uint8List.fromList(_rxBuffer.sublist(0, totalLen));
      _rxBuffer.removeRange(0, totalLen);

      if (ControllerTransport.isValidAckPacket(packet)) {
        final wasActive = isAckActive;
        _lastAckAt = DateTime.now();
        if (!wasActive) {
          onConnectionStatusChanged?.call(true);
        }
      }
    }
  }

  void _sendHeartbeat() {
    sendBytes(ControllerTransport.buildHeartbeatPacket(_heartbeatSeq++));
  }

  @override
  int sendBytes(Uint8List payload) {
    final socket = _socket;
    if (socket == null) return 0;
    try {
      socket.add(payload);
      return payload.length;
    } catch (_) {
      return 0;
    }
  }

  @override
  Future<void> disconnect() async {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    await _subscription?.cancel();
    _subscription = null;
    await _socket?.close();
    _socket?.destroy();
    _socket = null;
    _rxBuffer.clear();
    _lastAckAt = null;
    onConnectionStatusChanged?.call(false);
  }
}

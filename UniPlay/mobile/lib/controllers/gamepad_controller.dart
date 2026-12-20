import 'package:flutter/foundation.dart';

import '../models/input_packet.dart';
import '../services/tcp_transport_service.dart';
import '../services/transport_service.dart';
import '../services/udp_transport_service.dart';

/// Coordinates virtual gamepad state updates and UDP/USB-TCP frame transmission.
class GamepadController extends ChangeNotifier {
  GamepadController({
    ControllerTransport? udpTransport,
    ControllerTransport? tcpTransport,
  })  : _udpTransport = udpTransport ?? UdpTransportService(),
        _tcpTransport = tcpTransport ?? TcpTransportService() {
    _activeTransport = _udpTransport;
    _attachListener(_udpTransport);
    _attachListener(_tcpTransport);
  }

  final ControllerTransport _udpTransport;
  final ControllerTransport _tcpTransport;
  late ControllerTransport _activeTransport;
  final Stopwatch _clock = Stopwatch()..start();

  InputState _state = const InputState();
  ConnectionMode _mode = ConnectionMode.wifiUdp;
  int _sequence = 0;
  bool _connected = false;
  String? _lastError;

  InputState get state => _state;
  ConnectionMode get mode => _mode;
  bool get isConnected => _connected;
  String? get lastError => _lastError;

  void _attachListener(ControllerTransport transport) {
    transport.onConnectionStatusChanged = (ackActive) {
      if (!identical(transport, _activeTransport)) return;
      if (_connected != ackActive) {
        _connected = ackActive;
        notifyListeners();
      }
    };
  }

  Future<bool> connect(
    String host,
    int port, {
    ConnectionMode? mode,
  }) async {
    final targetMode = mode ?? _mode;
    final nextTransport = targetMode == ConnectionMode.usbAdbTcp
        ? _tcpTransport
        : _udpTransport;

    if (!identical(nextTransport, _activeTransport)) {
      await _activeTransport.disconnect();
      _activeTransport = nextTransport;
    }
    _mode = targetMode;

    try {
      await _activeTransport.connect(host, port: port);
      _lastError = null;
      await Future<void>.delayed(const Duration(milliseconds: 250));
      _connected = _activeTransport.isAckActive;
      notifyListeners();
      return true;
    } catch (err) {
      _connected = false;
      _lastError = err.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> disconnect() async {
    await _activeTransport.disconnect();
    _connected = false;
    notifyListeners();
  }

  void setButton(int mask, bool pressed) {
    final nextButtons =
        pressed ? (_state.buttons | mask) : (_state.buttons & ~mask);
    if (nextButtons == _state.buttons) return;
    _state = _state.copyWith(buttons: nextButtons);
    _emitState();
  }

  void setLeftStick(double x, double y) {
    _state = _state.copyWith(leftStickX: x, leftStickY: y);
    _emitState();
  }

  void setRightStick(double x, double y) {
    _state = _state.copyWith(rightStickX: x, rightStickY: y);
    _emitState();
  }

  void setLeftTrigger(double value) {
    _state = _state.copyWith(leftTrigger: value.clamp(0.0, 1.0));
    _emitState();
  }

  void setRightTrigger(double value) {
    _state = _state.copyWith(rightTrigger: value.clamp(0.0, 1.0));
    _emitState();
  }

  void resetAllInputs() {
    _state = const InputState();
    _emitState();
  }

  void _emitState() {
    if (_activeTransport.isSocketOpen) {
      final bytes = _state.toPacketBytes(
        sequence: _sequence++,
        timestampMs: _clock.elapsedMilliseconds,
      );
      _activeTransport.sendBytes(bytes);
    }
    notifyListeners();
  }
}

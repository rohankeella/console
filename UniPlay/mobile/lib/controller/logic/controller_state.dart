import 'package:flutter/foundation.dart';

import '../../controllers/gamepad_controller.dart';
import 'input_mapper.dart';

/// Holds visual + protocol controller state and relays inputs to [GamepadController].
class ControllerStateNotifier extends ChangeNotifier {
  ControllerStateNotifier({required GamepadController gamepadController})
      : _gamepad = gamepadController {
    _gamepad.addListener(_onTransportChanged);
  }

  final GamepadController _gamepad;

  final Set<DpadDirection> _pressedDpad = <DpadDirection>{};
  final Set<FaceButton> _pressedFace = <FaceButton>{};
  final Set<ShoulderButton> _pressedShoulders = <ShoulderButton>{};
  final Set<SystemButton> _pressedSystem = <SystemButton>{};

  double _leftX = 0.0;
  double _leftY = 0.0;
  double _rightX = 0.0;
  double _rightY = 0.0;
  double _deadzone = 0.05;
  double _sensitivity = 1.0;
  bool _touchpadActive = false;

  bool get isConnected => _gamepad.isConnected;
  String? get lastError => _gamepad.lastError;
  double get deadzone => _deadzone;
  double get sensitivity => _sensitivity;
  bool get touchpadActive => _touchpadActive;

  bool isDpadPressed(DpadDirection dir) => _pressedDpad.contains(dir);
  bool isFacePressed(FaceButton btn) => _pressedFace.contains(btn);
  bool isShoulderPressed(ShoulderButton btn) => _pressedShoulders.contains(btn);
  bool isSystemPressed(SystemButton btn) => _pressedSystem.contains(btn);

  double get leftStickX => _leftX;
  double get leftStickY => _leftY;
  double get rightStickX => _rightX;
  double get rightStickY => _rightY;

  void setDpad(DpadDirection dir, bool pressed) {
    if (_updateSet(_pressedDpad, dir, pressed)) {
      _gamepad.setButton(InputMapper.dpadMask(dir), pressed);
      notifyListeners();
    }
  }

  void setFaceButton(FaceButton button, bool pressed) {
    if (_updateSet(_pressedFace, button, pressed)) {
      _gamepad.setButton(InputMapper.faceMask(button), pressed);
      notifyListeners();
    }
  }

  void setShoulderButton(ShoulderButton button, bool pressed) {
    if (!_updateSet(_pressedShoulders, button, pressed)) return;
    final mask = InputMapper.shoulderMask(button);
    if (mask != null) {
      _gamepad.setButton(mask, pressed);
    } else if (button == ShoulderButton.l2) {
      _gamepad.setLeftTrigger(pressed ? 1.0 : 0.0);
    } else if (button == ShoulderButton.r2) {
      _gamepad.setRightTrigger(pressed ? 1.0 : 0.0);
    }
    notifyListeners();
  }

  void setSystemButton(SystemButton button, bool pressed) {
    if (_updateSet(_pressedSystem, button, pressed)) {
      _gamepad.setButton(InputMapper.systemMask(button), pressed);
      notifyListeners();
    }
  }

  void setLeftStick(double x, double y) {
    _leftX = x;
    _leftY = y;
    _gamepad.setLeftStick(x, y);
    notifyListeners();
  }

  void setRightStick(double x, double y) {
    _rightX = x;
    _rightY = y;
    _gamepad.setRightStick(x, y);
    notifyListeners();
  }

  void toggleTouchpad() {
    _touchpadActive = !_touchpadActive;
    notifyListeners();
  }

  void updateTuning({required double deadzone, required double sensitivity}) {
    _deadzone = deadzone.clamp(0.0, 0.4);
    _sensitivity = sensitivity.clamp(0.5, 2.0);
    notifyListeners();
  }

  void resetAll() {
    _pressedDpad.clear();
    _pressedFace.clear();
    _pressedShoulders.clear();
    _pressedSystem.clear();
    _leftX = 0.0;
    _leftY = 0.0;
    _rightX = 0.0;
    _rightY = 0.0;
    _touchpadActive = false;
    _gamepad.resetAllInputs();
    notifyListeners();
  }

  Future<bool> reconnect(String host, int port) => _gamepad.connect(host, port);

  Future<void> disconnect() => _gamepad.disconnect();

  bool _updateSet<T>(Set<T> target, T value, bool add) {
    return add ? target.add(value) : target.remove(value);
  }

  void _onTransportChanged() => notifyListeners();

  @override
  void dispose() {
    _gamepad.removeListener(_onTransportChanged);
    super.dispose();
  }
}

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:uniplay_mobile/controller/logic/controller_state.dart';
import 'package:uniplay_mobile/controller/logic/input_mapper.dart';
import 'package:uniplay_mobile/controller/logic/touch_handler.dart';
import 'package:uniplay_mobile/controllers/gamepad_controller.dart';
import 'package:uniplay_mobile/core/constants.dart';
import 'package:uniplay_mobile/services/transport_service.dart';
import 'package:uniplay_mobile/services/udp_transport_service.dart';

void main() {
  group('InputMapper', () {
    test('maps PlayStation buttons to protocol bitmasks', () {
      expect(InputMapper.faceMask(FaceButton.cross), GamepadButtonMask.a);
      expect(InputMapper.faceMask(FaceButton.circle), GamepadButtonMask.b);
      expect(InputMapper.faceMask(FaceButton.square), GamepadButtonMask.x);
      expect(InputMapper.faceMask(FaceButton.triangle), GamepadButtonMask.y);
      expect(InputMapper.systemMask(SystemButton.share), GamepadButtonMask.back);
      expect(InputMapper.systemMask(SystemButton.options), GamepadButtonMask.start);
      expect(InputMapper.systemMask(SystemButton.ps), GamepadButtonMask.guide);
      expect(InputMapper.systemMask(SystemButton.l3), GamepadButtonMask.ls);
      expect(InputMapper.systemMask(SystemButton.r3), GamepadButtonMask.rs);
    });
  });

  group('TouchHandler', () {
    test('zeroes coordinates within radial deadzone and clamps outer travel', () {
      final deadzoneSample = TouchHandler.computeStickSample(
        localPosition: const Offset(51, 50),
        radius: 50,
        deadzone: 0.1,
      );
      expect(deadzoneSample.normalizedX, 0.0);
      expect(deadzoneSample.normalizedY, 0.0);

      final maxRight = TouchHandler.computeStickSample(
        localPosition: const Offset(150, 50),
        radius: 50,
        deadzone: 0.1,
      );
      expect(maxRight.thumbOffset.dx, closeTo(50.0, 1e-6));
      expect(maxRight.normalizedX, closeTo(1.0, 1e-6));
      expect(maxRight.normalizedY, closeTo(0.0, 1e-6));
    });
  });

  group('ControllerStateNotifier', () {
    test('updates gamepad state and resets cleanly', () {
      final gamepad = GamepadController(udpTransport: UdpTransportService());
      final notifier = ControllerStateNotifier(gamepadController: gamepad);

      notifier.setFaceButton(FaceButton.cross, true);
      notifier.setShoulderButton(ShoulderButton.l2, true);
      notifier.setLeftStick(0.75, -0.5);

      expect(gamepad.state.buttons & GamepadButtonMask.a, isNonZero);
      expect(gamepad.state.leftTrigger, 1.0);
      expect(gamepad.state.leftStickX, 0.75);
      expect(gamepad.state.leftStickY, -0.5);

      notifier.resetAll();
      expect(gamepad.state.buttons, 0);
      expect(gamepad.state.leftTrigger, 0.0);
      expect(gamepad.state.leftStickX, 0.0);
      expect(notifier.isFacePressed(FaceButton.cross), isFalse);
    });

    test('builds heartbeat and validates ACK header', () {
      final hb = ControllerTransport.buildHeartbeatPacket(5);
      expect(hb.length, 16);
      expect(ControllerTransport.isValidAckPacket(hb), isFalse);
    });
  });
}

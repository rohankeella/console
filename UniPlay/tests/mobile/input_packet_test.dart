import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:uniplay_mobile/core/constants.dart';
import 'package:uniplay_mobile/models/input_packet.dart';
import 'package:uniplay_mobile/utils/math_utils.dart';

void main() {
  group('InputState packet encoding', () {
    test('encodes 24-byte big-endian INPUT_STATE packet', () {
      const state = InputState(
        buttons: GamepadButtonMask.a | GamepadButtonMask.rb,
        leftStickX: 1.0,
        leftStickY: -1.0,
        rightStickX: 0.0,
        rightStickY: 0.5,
        leftTrigger: 0.0,
        rightTrigger: 1.0,
      );

      final bytes = state.toPacketBytes(sequence: 42, timestampMs: 123456);
      expect(bytes.length, 24);

      final view = ByteData.sublistView(bytes);
      expect(view.getUint16(0, Endian.big), UniPlayConstants.packetMagic);
      expect(view.getUint8(2), UniPlayConstants.protocolVersion);
      expect(view.getUint8(3), UniPlayConstants.typeInputState);
      expect(view.getUint16(4, Endian.big), 42);
      expect(view.getUint16(6, Endian.big), 16);

      expect(view.getUint32(8, Endian.big), 123456);
      expect(view.getUint16(12, Endian.big), 0x0021);
      expect(view.getInt16(14, Endian.big), 32767);
      expect(view.getInt16(16, Endian.big), -32768);
      expect(view.getInt16(18, Endian.big), 0);
      expect(view.getUint8(22), 0);
      expect(view.getUint8(23), 255);
    });

    test('clamps out-of-range stick and trigger inputs', () {
      expect(MathUtils.normalizeAxisToInt16(2.5), 32767);
      expect(MathUtils.normalizeAxisToInt16(-2.5), -32768);
      expect(MathUtils.normalizeTriggerToUint8(1.5), 255);
      expect(MathUtils.normalizeTriggerToUint8(-0.2), 0);
    });
  });
}

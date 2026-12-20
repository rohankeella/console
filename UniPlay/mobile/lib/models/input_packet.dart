import 'dart:typed_data';

import '../core/constants.dart';
import '../utils/math_utils.dart';

/// Immutable snapshot of controller state encoded into a 24-byte `INPUT_STATE` packet.
class InputState {
  const InputState({
    this.buttons = 0,
    this.leftStickX = 0.0,
    this.leftStickY = 0.0,
    this.rightStickX = 0.0,
    this.rightStickY = 0.0,
    this.leftTrigger = 0.0,
    this.rightTrigger = 0.0,
  });

  final int buttons;
  final double leftStickX;
  final double leftStickY;
  final double rightStickX;
  final double rightStickY;
  final double leftTrigger;
  final double rightTrigger;

  InputState copyWith({
    int? buttons,
    double? leftStickX,
    double? leftStickY,
    double? rightStickX,
    double? rightStickY,
    double? leftTrigger,
    double? rightTrigger,
  }) {
    return InputState(
      buttons: buttons ?? this.buttons,
      leftStickX: leftStickX ?? this.leftStickX,
      leftStickY: leftStickY ?? this.leftStickY,
      rightStickX: rightStickX ?? this.rightStickX,
      rightStickY: rightStickY ?? this.rightStickY,
      leftTrigger: leftTrigger ?? this.leftTrigger,
      rightTrigger: rightTrigger ?? this.rightTrigger,
    );
  }

  /// Encodes header + payload in network byte order (big-endian).
  Uint8List toPacketBytes({required int sequence, required int timestampMs}) {
    final totalLength =
        UniPlayConstants.headerLength + UniPlayConstants.inputStatePayloadLength;
    final data = ByteData(totalLength);

    // Common header (8 bytes)
    data.setUint16(0, UniPlayConstants.packetMagic, Endian.big);
    data.setUint8(2, UniPlayConstants.protocolVersion);
    data.setUint8(3, UniPlayConstants.typeInputState);
    data.setUint16(4, sequence & 0xFFFF, Endian.big);
    data.setUint16(6, UniPlayConstants.inputStatePayloadLength, Endian.big);

    // INPUT_STATE payload (16 bytes)
    data.setUint32(8, timestampMs & 0xFFFFFFFF, Endian.big);
    data.setUint16(12, buttons & 0xFFFF, Endian.big);
    data.setInt16(14, MathUtils.normalizeAxisToInt16(leftStickX), Endian.big);
    data.setInt16(16, MathUtils.normalizeAxisToInt16(leftStickY), Endian.big);
    data.setInt16(18, MathUtils.normalizeAxisToInt16(rightStickX), Endian.big);
    data.setInt16(20, MathUtils.normalizeAxisToInt16(rightStickY), Endian.big);
    data.setUint8(22, MathUtils.normalizeTriggerToUint8(leftTrigger));
    data.setUint8(23, MathUtils.normalizeTriggerToUint8(rightTrigger));

    return data.buffer.asUint8List();
  }
}

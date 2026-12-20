/// Numeric conversion and clamping helpers for controller axis encoding.
class MathUtils {
  MathUtils._();

  /// Converts a normalized `[-1.0, 1.0]` axis value to signed `int16`.
  static int normalizeAxisToInt16(double value) {
    final clamped = value.clamp(-1.0, 1.0);
    if (clamped >= 0.0) {
      return (clamped * 32767).round();
    }
    return (clamped * 32768).round();
  }

  /// Converts a normalized `[0.0, 1.0]` trigger value to unsigned `uint8`.
  static int normalizeTriggerToUint8(double value) {
    return (value.clamp(0.0, 1.0) * 255).round();
  }
}

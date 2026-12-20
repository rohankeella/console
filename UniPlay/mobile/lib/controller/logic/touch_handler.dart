import 'dart:math' as math;
import 'dart:ui';

/// Normalized stick coordinates plus clamped pixel offset for thumb rendering.
class StickTouchSample {
  const StickTouchSample({
    required this.thumbOffset,
    required this.normalizedX,
    required this.normalizedY,
  });

  final Offset thumbOffset;
  final double normalizedX;
  final double normalizedY;
}

/// Touch gesture math for virtual analog sticks and touchpad interactions.
class TouchHandler {
  const TouchHandler._();

  static StickTouchSample computeStickSample({
    required Offset localPosition,
    required double radius,
    double deadzone = 0.05,
    double sensitivity = 1.0,
  }) {
    if (radius <= 0) {
      return const StickTouchSample(
        thumbOffset: Offset.zero,
        normalizedX: 0.0,
        normalizedY: 0.0,
      );
    }

    final center = Offset(radius, radius);
    final delta = localPosition - center;
    final distance = delta.distance;
    final clampedOffset = distance > radius ? (delta / distance) * radius : delta;

    final rawX = (clampedOffset.dx / radius).clamp(-1.0, 1.0);
    final rawY = (-clampedOffset.dy / radius).clamp(-1.0, 1.0);
    final magnitude = math.sqrt(rawX * rawX + rawY * rawY);

    if (magnitude <= deadzone || magnitude <= 1e-6) {
      return StickTouchSample(
        thumbOffset: clampedOffset,
        normalizedX: 0.0,
        normalizedY: 0.0,
      );
    }

    final rescaled = ((math.min(magnitude, 1.0) - deadzone) / (1.0 - deadzone)) *
        sensitivity;
    final scale = rescaled.clamp(0.0, 1.0) / magnitude;

    return StickTouchSample(
      thumbOffset: clampedOffset,
      normalizedX: (rawX * scale).clamp(-1.0, 1.0),
      normalizedY: (rawY * scale).clamp(-1.0, 1.0),
    );
  }
}

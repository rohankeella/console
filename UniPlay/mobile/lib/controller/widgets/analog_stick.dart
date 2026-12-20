import 'package:flutter/material.dart';

import '../logic/touch_handler.dart';

/// Glowing virtual thumbstick paired with its adjacent `L3` / `R3` stick-click button.
class ControllerAnalogStick extends StatefulWidget {
  const ControllerAnalogStick({
    super.key,
    required this.glowColor,
    required this.stickClickLabel,
    required this.isStickClickPressed,
    required this.onStickChanged,
    required this.onStickClickChanged,
    this.deadzone = 0.05,
    this.sensitivity = 1.0,
    this.radius = 52,
  });

  final Color glowColor;
  final String stickClickLabel;
  final bool isStickClickPressed;
  final void Function(double x, double y) onStickChanged;
  final ValueChanged<bool> onStickClickChanged;
  final double deadzone;
  final double sensitivity;
  final double radius;

  @override
  State<ControllerAnalogStick> createState() => _ControllerAnalogStickState();
}

class _ControllerAnalogStickState extends State<ControllerAnalogStick> {
  Offset _thumbOffset = Offset.zero;

  void _handleTouch(Offset localPosition) {
    final sample = TouchHandler.computeStickSample(
      localPosition: localPosition,
      radius: widget.radius,
      deadzone: widget.deadzone,
      sensitivity: widget.sensitivity,
    );
    setState(() => _thumbOffset = sample.thumbOffset);
    widget.onStickChanged(sample.normalizedX, sample.normalizedY);
  }

  void _reset() {
    setState(() => _thumbOffset = Offset.zero);
    widget.onStickChanged(0.0, 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final diameter = widget.radius * 2;
    final knobSize = widget.radius * 0.82;
    final clickSize = widget.radius * 0.68;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onPanStart: (details) => _handleTouch(details.localPosition),
          onPanUpdate: (details) => _handleTouch(details.localPosition),
          onPanEnd: (_) => _reset(),
          onPanCancel: _reset,
          child: Container(
            width: diameter,
            height: diameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0A142D),
              border: Border.all(color: const Color(0xFF475569), width: 6),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size.square(diameter * 0.72),
                  painter: _StickDirectionHintsPainter(),
                ),
                Transform.translate(
                  offset: _thumbOffset,
                  child: Container(
                    width: knobSize,
                    height: knobSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          widget.glowColor.withAlpha(240),
                          widget.glowColor.withAlpha(170),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.glowColor.withAlpha(150),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Listener(
          onPointerDown: (_) => widget.onStickClickChanged(true),
          onPointerUp: (_) => widget.onStickClickChanged(false),
          onPointerCancel: (_) => widget.onStickClickChanged(false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 50),
            width: clickSize,
            height: clickSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.isStickClickPressed
                  ? widget.glowColor
                  : const Color(0xFFEBE4F2),
            ),
            alignment: Alignment.center,
            child: Text(
              widget.stickClickLabel,
              style: TextStyle(
                color: widget.isStickClickPressed ? Colors.white : const Color(0xFF111827),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StickDirectionHintsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withAlpha(130)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.44;
    const arm = 5.0;

    // Top, Bottom, Left, Right subtle chevron accents
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - arm, c.dy - r + arm)
        ..lineTo(c.dx, c.dy - r)
        ..lineTo(c.dx + arm, c.dy - r + arm),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - arm, c.dy + r - arm)
        ..lineTo(c.dx, c.dy + r)
        ..lineTo(c.dx + arm, c.dy + r - arm),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - r + arm, c.dy - arm)
        ..lineTo(c.dx - r, c.dy)
        ..lineTo(c.dx - r + arm, c.dy + arm),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + r - arm, c.dy - arm)
        ..lineTo(c.dx + r, c.dy)
        ..lineTo(c.dx + r - arm, c.dy + arm),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

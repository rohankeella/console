import 'package:flutter/material.dart';

import '../logic/input_mapper.dart';

/// PlayStation diamond cluster (`△`, `□`, `○`, `✕`) inside pill capsules.
class FaceButtons extends StatelessWidget {
  const FaceButtons({
    super.key,
    required this.isPressed,
    required this.onChanged,
    this.size = 160,
  });

  final bool Function(FaceButton button) isPressed;
  final void Function(FaceButton button, bool pressed) onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final pillW = size * 0.36;
    final pillH = size * 0.25;

    return SizedBox(
      width: size,
      height: size * 0.86,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            child: _FaceButtonCapsule(
              button: FaceButton.triangle,
              width: pillW,
              height: pillH,
              pressed: isPressed(FaceButton.triangle),
              onChanged: (p) => onChanged(FaceButton.triangle, p),
            ),
          ),
          Positioned(
            left: 0,
            child: _FaceButtonCapsule(
              button: FaceButton.square,
              width: pillW,
              height: pillH,
              pressed: isPressed(FaceButton.square),
              onChanged: (p) => onChanged(FaceButton.square, p),
            ),
          ),
          Positioned(
            right: 0,
            child: _FaceButtonCapsule(
              button: FaceButton.circle,
              width: pillW,
              height: pillH,
              pressed: isPressed(FaceButton.circle),
              onChanged: (p) => onChanged(FaceButton.circle, p),
            ),
          ),
          Positioned(
            bottom: 0,
            child: _FaceButtonCapsule(
              button: FaceButton.cross,
              width: pillW,
              height: pillH,
              pressed: isPressed(FaceButton.cross),
              onChanged: (p) => onChanged(FaceButton.cross, p),
            ),
          ),
        ],
      ),
    );
  }
}

class _FaceButtonCapsule extends StatelessWidget {
  const _FaceButtonCapsule({
    required this.button,
    required this.width,
    required this.height,
    required this.pressed,
    required this.onChanged,
  });

  final FaceButton button;
  final double width;
  final double height;
  final bool pressed;
  final ValueChanged<bool> onChanged;

  Color get _symbolColor {
    switch (button) {
      case FaceButton.triangle:
        return const Color(0xFF22C55E);
      case FaceButton.square:
        return const Color(0xFF8B5CF6);
      case FaceButton.circle:
        return const Color(0xFFEF4444);
      case FaceButton.cross:
        return const Color(0xFF4F46E5);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => onChanged(true),
      onPointerUp: (_) => onChanged(false),
      onPointerCancel: (_) => onChanged(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 50),
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: pressed ? _symbolColor.withAlpha(50) : const Color(0xFF0A142D),
          borderRadius: BorderRadius.circular(height / 2),
          border: Border.all(
            color: pressed ? _symbolColor : const Color(0xFFD1D5DB),
            width: 1.3,
          ),
        ),
        alignment: Alignment.center,
        child: CustomPaint(
          size: Size.square(height * 0.5),
          painter: _FaceSymbolPainter(button: button, color: _symbolColor),
        ),
      ),
    );
  }
}

class _FaceSymbolPainter extends CustomPainter {
  const _FaceSymbolPainter({required this.button, required this.color});

  final FaceButton button;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    switch (button) {
      case FaceButton.triangle:
        final path = Path()
          ..moveTo(w / 2, h * 0.1)
          ..lineTo(w * 0.9, h * 0.88)
          ..lineTo(w * 0.1, h * 0.88)
          ..close();
        canvas.drawPath(path, paint);
      case FaceButton.square:
        canvas.drawRect(
          Rect.fromLTWH(w * 0.15, h * 0.15, w * 0.7, h * 0.7),
          paint,
        );
      case FaceButton.circle:
        canvas.drawCircle(Offset(w / 2, h / 2), w * 0.36, paint);
      case FaceButton.cross:
        canvas.drawLine(Offset(w * 0.18, h * 0.18), Offset(w * 0.82, h * 0.82), paint);
        canvas.drawLine(Offset(w * 0.82, h * 0.18), Offset(w * 0.18, h * 0.82), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FaceSymbolPainter oldDelegate) {
    return oldDelegate.button != button || oldDelegate.color != color;
  }
}

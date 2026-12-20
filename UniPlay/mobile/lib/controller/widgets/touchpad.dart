import 'package:flutter/material.dart';

/// Center touchpad toggle/surface and recenter/reset control pill.
class Touchpad extends StatelessWidget {
  const Touchpad({
    super.key,
    required this.touchpadActive,
    required this.onToggleTouchpad,
    required this.onResetController,
    this.onTouchpadDelta,
    this.scale = 1.0,
  });

  final bool touchpadActive;
  final VoidCallback onToggleTouchpad;
  final VoidCallback onResetController;
  final void Function(double dx, double dy)? onTouchpadDelta;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final pillW = 58 * scale;
    final pillH = 36 * scale;
    final iconSize = 18 * scale;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onToggleTouchpad,
          onPanUpdate: touchpadActive && onTouchpadDelta != null
              ? (details) {
                  onTouchpadDelta!(
                    (details.delta.dx / (24 * scale)).clamp(-1.0, 1.0),
                    (-details.delta.dy / (24 * scale)).clamp(-1.0, 1.0),
                  );
                }
              : null,
          onPanEnd: touchpadActive && onTouchpadDelta != null
              ? (_) => onTouchpadDelta!(0.0, 0.0)
              : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            width: touchpadActive ? pillW * 1.35 : pillW,
            height: touchpadActive ? pillH * 1.2 : pillH,
            decoration: BoxDecoration(
              color: touchpadActive
                  ? const Color(0xFF1E3A8A)
                  : const Color(0xFF0A142D),
              borderRadius: BorderRadius.circular(18 * scale),
              border: Border.all(
                color: touchpadActive
                    ? const Color(0xFF60A5FA)
                    : const Color(0xFF8E9AAF),
                width: 1.2,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.touch_app, color: Colors.white, size: iconSize),
          ),
        ),
        SizedBox(height: 14 * scale),
        InkWell(
          onTap: onResetController,
          borderRadius: BorderRadius.circular(22 * scale),
          child: Container(
            width: pillW,
            height: pillH,
            decoration: BoxDecoration(
              color: const Color(0xFF0A142D),
              borderRadius: BorderRadius.circular(18 * scale),
              border: Border.all(color: const Color(0xFF8E9AAF), width: 1.2),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.refresh, color: Colors.white, size: iconSize),
          ),
        ),
      ],
    );
  }
}

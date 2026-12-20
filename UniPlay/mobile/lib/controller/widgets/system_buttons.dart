import 'package:flutter/material.dart';

import '../logic/input_mapper.dart';

/// Pill-shaped `SHARE` / `OPTIONS` buttons and circular `PS` guide button.
class SystemButtonPill extends StatelessWidget {
  const SystemButtonPill({
    super.key,
    required this.label,
    required this.button,
    required this.pressed,
    required this.onChanged,
    this.scale = 1.0,
  });

  final String label;
  final SystemButton button;
  final bool pressed;
  final void Function(SystemButton button, bool pressed) onChanged;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final w = 64 * scale;
    final h = 34 * scale;
    return Listener(
      onPointerDown: (_) => onChanged(button, true),
      onPointerUp: (_) => onChanged(button, false),
      onPointerCancel: (_) => onChanged(button, false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 50),
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: pressed ? const Color(0xFF1E3A5F) : const Color(0xFF0A142D),
          borderRadius: BorderRadius.circular(h / 2),
          border: Border.all(
            color: pressed ? const Color(0xFF60A5FA) : const Color(0xFF8E9AAF),
            width: 1.2,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: (10 * scale).clamp(8.5, 13.0),
            fontWeight: FontWeight.w500,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }
}

class PsGuideButton extends StatelessWidget {
  const PsGuideButton({
    super.key,
    required this.pressed,
    required this.onChanged,
    this.scale = 1.0,
  });

  final bool pressed;
  final void Function(SystemButton button, bool pressed) onChanged;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final size = 46 * scale;
    return Listener(
      onPointerDown: (_) => onChanged(SystemButton.ps, true),
      onPointerUp: (_) => onChanged(SystemButton.ps, false),
      onPointerCancel: (_) => onChanged(SystemButton.ps, false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 50),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pressed ? const Color(0xFF1E3A5F) : const Color(0xFF0A142D),
          border: Border.all(
            color: pressed ? const Color(0xFF60A5FA) : const Color(0xFF8E9AAF),
            width: 1.2,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          'PS',
          style: TextStyle(
            color: Colors.white,
            fontSize: (11 * scale).clamp(9.0, 14.0),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../logic/input_mapper.dart';

/// Circular D-pad housing four directional arrow keys.
class Dpad extends StatelessWidget {
  const Dpad({
    super.key,
    required this.isPressed,
    required this.onChanged,
    this.size = 152,
  });

  final bool Function(DpadDirection dir) isPressed;
  final void Function(DpadDirection dir, bool pressed) onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final keySize = size * 0.28;
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF263044),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: size * 0.06,
            child: _DpadKey(
              icon: Icons.arrow_upward,
              size: keySize,
              pressed: isPressed(DpadDirection.up),
              onChanged: (p) => onChanged(DpadDirection.up, p),
            ),
          ),
          Positioned(
            bottom: size * 0.06,
            child: _DpadKey(
              icon: Icons.arrow_downward,
              size: keySize,
              pressed: isPressed(DpadDirection.down),
              onChanged: (p) => onChanged(DpadDirection.down, p),
            ),
          ),
          Positioned(
            left: size * 0.06,
            child: _DpadKey(
              icon: Icons.arrow_back,
              size: keySize,
              pressed: isPressed(DpadDirection.left),
              onChanged: (p) => onChanged(DpadDirection.left, p),
            ),
          ),
          Positioned(
            right: size * 0.06,
            child: _DpadKey(
              icon: Icons.arrow_forward,
              size: keySize,
              pressed: isPressed(DpadDirection.right),
              onChanged: (p) => onChanged(DpadDirection.right, p),
            ),
          ),
        ],
      ),
    );
  }
}

class _DpadKey extends StatelessWidget {
  const _DpadKey({
    required this.icon,
    required this.size,
    required this.pressed,
    required this.onChanged,
  });

  final IconData icon;
  final double size;
  final bool pressed;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => onChanged(true),
      onPointerUp: (_) => onChanged(false),
      onPointerCancel: (_) => onChanged(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 50),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: pressed ? const Color(0xFF3B4D6B) : const Color(0xFF2B364B),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: pressed ? const Color(0xFF93C5FD) : Colors.white,
            width: 1.4,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: Colors.white, size: size * 0.48),
      ),
    );
  }
}

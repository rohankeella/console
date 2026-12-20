import 'package:flutter/material.dart';

import '../logic/input_mapper.dart';

/// Pair of stacked shoulder/trigger buttons (`L2`/`L1` on left, `R2`/`R1` on right).
class ShoulderButtons extends StatelessWidget {
  const ShoulderButtons({
    super.key,
    required this.isLeft,
    required this.isTriggerPressed,
    required this.isBumperPressed,
    required this.onShoulderChanged,
    this.width = 96,
    this.height = 34,
  });

  final bool isLeft;
  final bool isTriggerPressed;
  final bool isBumperPressed;
  final void Function(ShoulderButton button, bool pressed) onShoulderChanged;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final triggerButton = isLeft ? ShoulderButton.l2 : ShoulderButton.r2;
    final bumperButton = isLeft ? ShoulderButton.l1 : ShoulderButton.r1;

    final triggerBorderRadius = isLeft
        ? const BorderRadius.only(bottomRight: Radius.circular(18))
        : const BorderRadius.only(bottomLeft: Radius.circular(18));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ShoulderButtonTile(
          label: isLeft ? 'L2' : 'R2',
          width: width,
          height: height,
          pressed: isTriggerPressed,
          borderRadius: triggerBorderRadius,
          onChanged: (p) => onShoulderChanged(triggerButton, p),
        ),
        const SizedBox(height: 6),
        _ShoulderButtonTile(
          label: isLeft ? 'L1' : 'R1',
          width: width,
          height: height,
          pressed: isBumperPressed,
          borderRadius: BorderRadius.zero,
          onChanged: (p) => onShoulderChanged(bumperButton, p),
        ),
      ],
    );
  }
}

class _ShoulderButtonTile extends StatelessWidget {
  const _ShoulderButtonTile({
    required this.label,
    required this.width,
    required this.height,
    required this.pressed,
    required this.borderRadius,
    required this.onChanged,
  });

  final String label;
  final double width;
  final double height;
  final bool pressed;
  final BorderRadius borderRadius;
  final ValueChanged<bool> onChanged;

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
          color: pressed ? const Color(0xFF1E3A5F) : const Color(0xFF0A142D),
          borderRadius: borderRadius,
          border: Border.all(
            color: pressed ? const Color(0xFF60A5FA) : const Color(0xFF8E9AAF),
            width: 1.2,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

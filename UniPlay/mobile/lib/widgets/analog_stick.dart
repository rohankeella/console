import 'package:flutter/material.dart';

/// Touch analog thumbstick returning normalized `[-1.0, 1.0]` X/Y coordinates.
class AnalogStick extends StatefulWidget {
  const AnalogStick({
    super.key,
    required this.label,
    required this.onChanged,
    this.radius = 64,
  });

  final String label;
  final void Function(double x, double y) onChanged;
  final double radius;

  @override
  State<AnalogStick> createState() => _AnalogStickState();
}

class _AnalogStickState extends State<AnalogStick> {
  Offset _offset = Offset.zero;

  void _updatePosition(Offset localPosition) {
    final center = Offset(widget.radius, widget.radius);
    final delta = localPosition - center;
    final distance = delta.distance;
    final clamped = distance > widget.radius
        ? delta / distance * widget.radius
        : delta;
    setState(() => _offset = clamped);
    widget.onChanged(
      (clamped.dx / widget.radius).clamp(-1.0, 1.0),
      (-clamped.dy / widget.radius).clamp(-1.0, 1.0),
    );
  }

  void _reset() {
    setState(() => _offset = Offset.zero);
    widget.onChanged(0.0, 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final diameter = widget.radius * 2;
    return GestureDetector(
      onPanStart: (details) => _updatePosition(details.localPosition),
      onPanUpdate: (details) => _updatePosition(details.localPosition),
      onPanEnd: (_) => _reset(),
      onPanCancel: _reset,
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.surfaceContainerHighest.withAlpha(153),
          border: Border.all(color: scheme.outline, width: 2),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: _offset,
              child: Container(
                width: widget.radius * 0.7,
                height: widget.radius * 0.7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary,
                ),
                alignment: Alignment.center,
                child: Text(widget.label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

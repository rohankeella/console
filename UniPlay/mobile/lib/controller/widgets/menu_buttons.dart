import 'package:flutter/material.dart';

/// Top-center navigation/action links (`Enter IP again`, `Home Page`, `Settings`).
class MenuButtons extends StatelessWidget {
  const MenuButtons({
    super.key,
    required this.onEnterIp,
    required this.onHomePage,
    required this.onSettings,
  });

  final VoidCallback onEnterIp;
  final VoidCallback onHomePage;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MenuTextAction(label: 'Enter IP again', onTap: onEnterIp),
        const SizedBox(width: 14),
        _MenuTextAction(label: 'Home Page', onTap: onHomePage),
        const SizedBox(width: 14),
        _MenuTextAction(label: 'Settings', onTap: onSettings),
      ],
    );
  }
}

class _MenuTextAction extends StatelessWidget {
  const _MenuTextAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

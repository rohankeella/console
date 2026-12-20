import 'package:flutter/material.dart';

import '../../services/transport_service.dart';

/// Displays live receiver connection status (`Not connected` / `Connected` + transport mode).
class ConnectionStatus extends StatelessWidget {
  const ConnectionStatus({
    super.key,
    required this.isConnected,
    this.mode = ConnectionMode.wifiUdp,
  });

  final bool isConnected;
  final ConnectionMode mode;

  @override
  Widget build(BuildContext context) {
    final label = isConnected
        ? (mode == ConnectionMode.usbAdbTcp ? 'Connected (USB)' : 'Connected')
        : 'Not connected';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isConnected ? Icons.check_circle : Icons.close,
          color: isConnected ? const Color(0xFF22C55E) : const Color(0xFFDC2626),
          size: 18,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

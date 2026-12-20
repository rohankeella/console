import 'package:flutter/material.dart';

import '../controller/controller_screen.dart';
import '../controllers/gamepad_controller.dart';
import '../core/constants.dart';
import '../services/transport_service.dart';

/// Landing screen to choose Wi-Fi/USB-Tether (UDP) or USB Cable ADB (TCP) and connect.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final GamepadController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _hostController = TextEditingController(text: '192.168.1.100');
  final _portController = TextEditingController(
    text: UniPlayConstants.defaultUdpPort.toString(),
  );
  ConnectionMode _mode = ConnectionMode.usbAdbTcp;
  bool _connecting = false;

  @override
  void initState() {
    super.initState();
    _syncHostForMode(_mode);
  }

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    super.dispose();
  }

  void _syncHostForMode(ConnectionMode next) {
    setState(() {
      _mode = next;
      _hostController.text =
          next == ConnectionMode.usbAdbTcp ? '127.0.0.1' : '192.168.1.100';
    });
  }

  Future<void> _connectAndOpen() async {
    setState(() => _connecting = true);
    final port = int.tryParse(_portController.text.trim()) ??
        UniPlayConstants.defaultUdpPort;
    final ok = await widget.controller.connect(
      _hostController.text.trim(),
      port,
      mode: _mode,
    );
    if (!mounted) return;
    setState(() => _connecting = false);

    if (ok) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ControllerScreen(controller: widget.controller),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.controller.lastError ?? 'Connection failed'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUsbAdb = _mode == ConnectionMode.usbAdbTcp;

    return Scaffold(
      backgroundColor: const Color(0xFF071026),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A142D),
        title: const Text('UniPlay Controller'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<ConnectionMode>(
                    segments: const [
                      ButtonSegment(
                        value: ConnectionMode.usbAdbTcp,
                        icon: Icon(Icons.usb),
                        label: Text('USB Cable (ADB)'),
                      ),
                      ButtonSegment(
                        value: ConnectionMode.wifiUdp,
                        icon: Icon(Icons.wifi),
                        label: Text('Wi-Fi / Tether (UDP)'),
                      ),
                    ],
                    selected: <ConnectionMode>{_mode},
                    onSelectionChanged: (selection) {
                      _syncHostForMode(selection.first);
                    },
                  ),
                  const SizedBox(height: 16),
                  if (isUsbAdb)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0E1A38),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: const Text(
                        'USB Cable Mode: Enable USB Debugging on your phone, '
                        'connect via USB, and run connect_usb.ps1 '
                        '(adb reverse tcp:26760 tcp:26760) on Windows.',
                        style: TextStyle(fontSize: 12, color: Color(0xFFCBD5E1)),
                      ),
                    ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _hostController,
                    readOnly: isUsbAdb,
                    decoration: InputDecoration(
                      labelText: isUsbAdb
                          ? 'USB Loopback Host (ADB Reverse)'
                          : 'Windows Receiver IP (Wi-Fi / USB Tether)',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _portController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Port (Default 26760)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _connecting ? null : _connectAndOpen,
                    icon: Icon(isUsbAdb ? Icons.usb : Icons.sports_esports),
                    label: Text(_connecting ? 'Connecting...' : 'Connect'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _connecting
                        ? null
                        : () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    ControllerScreen(controller: widget.controller),
                              ),
                            );
                          },
                    child: const Text('Open Controller Layout'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

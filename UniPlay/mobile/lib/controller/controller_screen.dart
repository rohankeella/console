import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/gamepad_controller.dart';
import '../core/constants.dart';
import '../services/transport_service.dart';
import 'logic/controller_state.dart';
import 'logic/input_mapper.dart';
import 'widgets/analog_stick.dart';
import 'widgets/connection_status.dart';
import 'widgets/dpad.dart';
import 'widgets/face_buttons.dart';
import 'widgets/menu_buttons.dart';
import 'widgets/shoulder_buttons.dart';
import 'widgets/system_buttons.dart';
import 'widgets/touchpad.dart';

/// Full-screen landscape PlayStation-style virtual controller surface that scales to any screen.
class ControllerScreen extends StatefulWidget {
  const ControllerScreen({super.key, required this.controller});

  final GamepadController controller;

  @override
  State<ControllerScreen> createState() => _ControllerScreenState();
}

class _ControllerScreenState extends State<ControllerScreen> {
  late final ControllerStateNotifier _state;

  @override
  void initState() {
    super.initState();
    _state = ControllerStateNotifier(gamepadController: widget.controller);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    _state.dispose();
    super.dispose();
  }

  Future<void> _showEnterIpDialog() async {
    var selectedMode = widget.controller.mode;
    final hostCtrl = TextEditingController(
      text: selectedMode == ConnectionMode.usbAdbTcp ? '127.0.0.1' : '192.168.1.100',
    );
    final portCtrl = TextEditingController(
      text: UniPlayConstants.defaultUdpPort.toString(),
    );

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isUsb = selectedMode == ConnectionMode.usbAdbTcp;
          return AlertDialog(
            title: const Text('Connect to Receiver'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SegmentedButton<ConnectionMode>(
                    segments: const [
                      ButtonSegment(
                        value: ConnectionMode.usbAdbTcp,
                        label: Text('USB (ADB)'),
                      ),
                      ButtonSegment(
                        value: ConnectionMode.wifiUdp,
                        label: Text('Wi-Fi / Tether'),
                      ),
                    ],
                    selected: <ConnectionMode>{selectedMode},
                    onSelectionChanged: (sel) {
                      setModalState(() {
                        selectedMode = sel.first;
                        hostCtrl.text = selectedMode == ConnectionMode.usbAdbTcp
                            ? '127.0.0.1'
                            : '192.168.1.100';
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: hostCtrl,
                    readOnly: isUsb,
                    decoration: InputDecoration(
                      labelText: isUsb ? 'USB ADB Host' : 'PC IP Address',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: portCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Port'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Connect'),
              ),
            ],
          );
        },
      ),
    );

    if (submitted == true && mounted) {
      final port =
          int.tryParse(portCtrl.text.trim()) ?? UniPlayConstants.defaultUdpPort;
      await widget.controller.connect(
        hostCtrl.text.trim(),
        port,
        mode: selectedMode,
      );
    }

    hostCtrl.dispose();
    portCtrl.dispose();
  }

  Future<void> _showSettingsDialog() async {
    var deadzone = _state.deadzone;
    var sensitivity = _state.sensitivity;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Controller Tuning'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Deadzone: ${(deadzone * 100).round()}%'),
              Slider(
                value: deadzone,
                min: 0.0,
                max: 0.35,
                onChanged: (v) => setModalState(() => deadzone = v),
              ),
              Text('Sensitivity: ${sensitivity.toStringAsFixed(2)}x'),
              Slider(
                value: sensitivity,
                min: 0.5,
                max: 2.0,
                onChanged: (v) => setModalState(() => sensitivity = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () {
                _state.updateTuning(deadzone: deadzone, sensitivity: sensitivity);
                Navigator.of(ctx).pop();
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _goHomePage() async {
    await _state.disconnect();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF071026),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _state,
          builder: (context, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final scale = math
                    .min(constraints.maxWidth / 820, constraints.maxHeight / 390)
                    .clamp(0.55, 1.45);
                final dpadSize = 148 * scale;
                final faceSize = 156 * scale;
                final stickRadius = 48 * scale;

                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16 * scale,
                    vertical: 8 * scale,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top row: L2/L1 | ConnectionStatus + MenuButtons | R2/R1
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShoulderButtons(
                            isLeft: true,
                            width: 94 * scale,
                            height: 32 * scale,
                            isTriggerPressed:
                                _state.isShoulderPressed(ShoulderButton.l2),
                            isBumperPressed:
                                _state.isShoulderPressed(ShoulderButton.l1),
                            onShoulderChanged: _state.setShoulderButton,
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10 * scale,
                                vertical: 10 * scale,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    ConnectionStatus(
                                      isConnected: _state.isConnected,
                                      mode: widget.controller.mode,
                                    ),
                                    SizedBox(width: 24 * scale),
                                    MenuButtons(
                                      onEnterIp: _showEnterIpDialog,
                                      onHomePage: _goHomePage,
                                      onSettings: _showSettingsDialog,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          ShoulderButtons(
                            isLeft: false,
                            width: 94 * scale,
                            height: 32 * scale,
                            isTriggerPressed:
                                _state.isShoulderPressed(ShoulderButton.r2),
                            isBumperPressed:
                                _state.isShoulderPressed(ShoulderButton.r1),
                            onShoulderChanged: _state.setShoulderButton,
                          ),
                        ],
                      ),

                      // Middle row: D-pad | SHARE + Touchpad/Reset + OPTIONS | Face buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Dpad(
                            size: dpadSize,
                            isPressed: _state.isDpadPressed,
                            onChanged: _state.setDpad,
                          ),
                          SystemButtonPill(
                            label: 'SHARE',
                            button: SystemButton.share,
                            pressed: _state.isSystemPressed(SystemButton.share),
                            onChanged: _state.setSystemButton,
                            scale: scale,
                          ),
                          Touchpad(
                            touchpadActive: _state.touchpadActive,
                            onToggleTouchpad: _state.toggleTouchpad,
                            onResetController: _state.resetAll,
                            onTouchpadDelta: _state.setRightStick,
                            scale: scale,
                          ),
                          SystemButtonPill(
                            label: 'OPTIONS',
                            button: SystemButton.options,
                            pressed: _state.isSystemPressed(SystemButton.options),
                            onChanged: _state.setSystemButton,
                            scale: scale,
                          ),
                          FaceButtons(
                            size: faceSize,
                            isPressed: _state.isFacePressed,
                            onChanged: _state.setFaceButton,
                          ),
                        ],
                      ),

                      // Bottom row: Left Stick + L3 | PS button | Right Stick + R3
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 36 * scale),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            ControllerAnalogStick(
                              glowColor: const Color(0xFF3B82F6),
                              stickClickLabel: 'L3',
                              radius: stickRadius,
                              deadzone: _state.deadzone,
                              sensitivity: _state.sensitivity,
                              isStickClickPressed:
                                  _state.isSystemPressed(SystemButton.l3),
                              onStickChanged: _state.setLeftStick,
                              onStickClickChanged: (p) =>
                                  _state.setSystemButton(SystemButton.l3, p),
                            ),
                            PsGuideButton(
                              pressed: _state.isSystemPressed(SystemButton.ps),
                              onChanged: _state.setSystemButton,
                              scale: scale,
                            ),
                            ControllerAnalogStick(
                              glowColor: const Color(0xFFEF4444),
                              stickClickLabel: 'R3',
                              radius: stickRadius,
                              deadzone: _state.deadzone,
                              sensitivity: _state.sensitivity,
                              isStickClickPressed:
                                  _state.isSystemPressed(SystemButton.r3),
                              onStickChanged: _state.setRightStick,
                              onStickClickChanged: (p) =>
                                  _state.setSystemButton(SystemButton.r3, p),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

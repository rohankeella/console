import 'package:flutter/material.dart';

import 'controllers/gamepad_controller.dart';
import 'screens/home_screen.dart';
import 'themes/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = GamepadController();
  runApp(UniPlayApp(controller: controller));
}

/// Root widget for the UniPlay mobile controller application.
class UniPlayApp extends StatelessWidget {
  const UniPlayApp({super.key, required this.controller});

  final GamepadController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniPlay',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: HomeScreen(controller: controller),
    );
  }
}

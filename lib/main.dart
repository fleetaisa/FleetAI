import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/views/splash_screen.dart';

void main() {
  runApp(const FleetAiApp());
}

class FleetAiApp extends StatelessWidget {
  const FleetAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GROW Fleet AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}

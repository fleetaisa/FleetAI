import 'package:flutter/material.dart';

class AppColors {
  // 1. Primary Brand Accent Palette
  static const Color electricPurple = Color(0xFF7A3CFF);
  static const Color aiViolet = Color(0xFF8B5CF6);
  static const Color neuralBlue = Color(0xFF5D68FF);
  static const Color routeAzure = Color(0xFF2D8CFF);
  static const Color signalCyan = Color(0xFF16D4FF);

  // 2. Dark Theme Surface & Background Palette
  static const Color deepNavy = Color(0xFF07111F);
  static const Color panelNavy = Color(0xFF0E1628);

  // 3. Neutral Typography & Iconography Palette
  static const Color textWhite = Color(0xFFF5F7FB);
  static const Color mutedGray = Color(0xFF8D96A8);

  // 4. Reusable Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      electricPurple,
      signalCyan,
    ],
  );
}

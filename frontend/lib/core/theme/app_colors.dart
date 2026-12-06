import 'package:flutter/material.dart';

class AppColors {
  // Primary palette - vibrant purple/blue
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF9D97FF);
  static const Color primaryDark = Color(0xFF4A43CC);

  // Secondary - warm orange
  static const Color secondary = Color(0xFFFF7043);
  static const Color secondaryLight = Color(0xFFFF9A76);
  static const Color secondaryDark = Color(0xFFCC5528);

  // Accent - yellow gold
  static const Color accent = Color(0xFFFFD700);
  static const Color accentLight = Color(0xFFFFE44D);
  static const Color accentDark = Color(0xFFCCAA00);

  // Game colors
  static const Color success = Color(0xFF4CAF50);
  static const Color successLight = Color(0xFF81C784);
  static const Color error = Color(0xFFE53935);
  static const Color errorLight = Color(0xFFEF9A9A);
  static const Color warning = Color(0xFFFF9800);

  // Backgrounds
  static const Color background = Color(0xFFF5F0FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEEEBFF);

  // Text colors
  static const Color textPrimary = Color(0xFF1A1035);
  static const Color textSecondary = Color(0xFF6B6880);
  static const Color textLight = Color(0xFFFFFFFF);

  // Level colors
  static const Color level1 = Color(0xFF4FC3F7);
  static const Color level2 = Color(0xFF81C784);
  static const Color level3 = Color(0xFFFF8A65);
  static const Color level4 = Color(0xFFBA68C8);
  static const Color level5 = Color(0xFFFFD54F);

  // Operation colors
  static const Color addition = Color(0xFF42A5F5);
  static const Color subtraction = Color(0xFFEF5350);
  static const Color multiplication = Color(0xFF66BB6A);
  static const Color division = Color(0xFFAB47BC);
  static const Color mixed = Color(0xFFFF7043);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6C63FF), Color(0xFF9D97FF)],
  );

  static const LinearGradient gameGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A1035), Color(0xFF2D1B69)],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
  );

  static const LinearGradient errorGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE53935), Color(0xFFEF9A9A)],
  );
}

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Dark cinematic background palette
  static const Color background = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF14141C);
  static const Color surfaceElevated = Color(0xFF1E1E2A);
  static const Color surfaceBorder = Color(0xFF2A2A3A);

  // Gold accent (cinematic feel)
  static const Color primary = Color(0xFFD4A843);
  static const Color primaryLight = Color(0xFFE8C46A);
  static const Color primaryDark = Color(0xFFA8832E);
  static const Color primaryGlow = Color(0x40D4A843);

  // Purple accent (AI/magic feel)
  static const Color accent = Color(0xFF8B5CF6);
  static const Color accentLight = Color(0xFFA78BFA);
  static const Color accentGlow = Color(0x408B5CF6);

  // Text
  static const Color textPrimary = Color(0xFFF5F5F0);
  static const Color textSecondary = Color(0xFFAAAAAA);
  static const Color textMuted = Color(0xFF666680);

  // Status
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFEF5350);
  static const Color warning = Color(0xFFFF9800);

  // Gradient presets
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFD4A843), Color(0xFFE8C46A), Color(0xFFA8832E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFFC084FC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF0A0A0F), Color(0xFF14141C)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cinematicOverlay = LinearGradient(
    colors: [Color(0x00000000), Color(0xCC000000)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

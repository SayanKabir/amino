

import 'package:flutter/material.dart';

abstract final class AppColors {
  // ── Background & Surface ──
  static const Color background = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF12121A);
  static const Color surfaceLight = Color(0xFF1A1A26);
  static const Color surfaceContainer = Color(0xFF1E1E2E);

  // ── Glassmorphism ──
  static Color glass = Colors.white.withValues(alpha: 0.06);
  static Color glassBorder = Colors.white.withValues(alpha: 0.12);
  static Color glassHighlight = Colors.white.withValues(alpha: 0.18);
  static const double glassBlur = 20.0;

  // ── Primary / Accent ──
  static const Color primary = Color(0xFF00E5CC);
  static const Color primaryDim = Color(0xFF00B8A3);
  static const Color primaryGlow = Color(0x4000E5CC);

  // ── Macro Colors ──
  static const Color calories = Color(0xFF00E5CC);
  static const Color protein = Color(0xFFB388FF);
  static const Color carbs = Color(0xFFFFD54F);
  static const Color fiber = Color(0xFF69F0AE);

  // ── Hydration ──
  static const Color water = Color(0xFF40C4FF);
  static const Color waterDeep = Color(0xFF0288D1);
  static const Color waterGlow = Color(0x4040C4FF);

  // ── Text ──
  static const Color textPrimary = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0xFFAAAAAF);
  static const Color textTertiary = Color(0xFF6B6B73);

  // ── Semantic ──
  static const Color success = Color(0xFF69F0AE);
  static const Color warning = Color(0xFFFFD54F);
  static const Color error = Color(0xFFFF5252);

  // ── Gradients ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00E5CC), Color(0xFF00B4D8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient waterGradient = LinearGradient(
    colors: [Color(0xFF0288D1), Color(0xFF40C4FF)],
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [Color(0xFF12121A), Color(0xFF1A1A26)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static LinearGradient glassBorderGradient = LinearGradient(
    colors: [
      Colors.white.withValues(alpha: 0.15),
      Colors.white.withValues(alpha: 0.05),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

import 'package:flutter/material.dart';

/// Central palette for the reel-style English tutor.
class AppColors {
  AppColors._();

  // Background
  static const Color bgTop = Color(0xFF070B1F);
  static const Color bgMid = Color(0xFF141034);
  static const Color bgBottom = Color(0xFF251750);
  static const Color surface = Color(0xFF1B1A33);
  static const Color surfaceLight = Color(0xFF272647);
  static const Color border = Color(0x33FFFFFF);

  // Brand
  static const Color accent = Color(0xFFFFB020);
  static const Color violet = Color(0xFF7C5CFF);
  static const Color pink = Color(0xFFE85DFF);
  static const Color success = Color(0xFF2ED573);
  static const Color danger = Color(0xFFFF4757);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xB3FFFFFF);
  static const Color textMuted = Color(0x66FFFFFF);

  static const LinearGradient feedGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgTop, bgMid, bgBottom],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violet, pink],
  );

  static const LinearGradient ctaGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [accent, Color(0xFFFF7A45)],
  );
}

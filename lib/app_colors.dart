import 'package:flutter/material.dart';

/// Shared color tokens matching the names expected by the main team project.
/// If the team repo already defines AppColors elsewhere, replace imports to
/// point to the shared file and remove this file during final merge.
abstract final class AppColors {
  static const Color primary = Color(0xFF7B1FA2);
  static const Color primaryDark = Color(0xFF6A1B9A);
  static const Color softLavender = Color(0xFFE1BEE7);
  static const Color deepPurple = Color(0xFF4A148C);

  static const Color background = Color(0xFFF6F2FA);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE1D8EA);
  static const Color textDark = Color(0xFF1E1B24);
  static const Color textMuted = Color(0xFF665D73);

  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFEF6C00);
  static const Color danger = Color(0xFFC62828);
}

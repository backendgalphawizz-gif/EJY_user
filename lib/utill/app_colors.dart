import 'package:flutter/material.dart';

/// Central brand + semantic palette. Brand red is used across headers,
/// primary actions and system bars; neutrals keep surfaces calm.
class AppColors {
  AppColors._();

  // Brand
  static const Color brandPrimary = Color(0xFFFF3030);
  static const Color brandPrimaryDark = Color(0xFFD91F1F);
  static const Color brandPrimarySoft = Color(0xFFFFECEC);
  static const Color brandPrimarySoftDark = Color(0xFF3A1F21);
  static const Color accentOrange = Color(0xFFFE961C);

  // Semantic
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFE8F7EE);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFEF5E6);
  static const Color info = Color(0xFF2563EB);
  static const Color infoSoft = Color(0xFFEAF1FE);
  static const Color error = Color(0xFFDC2626);

  // Light neutrals
  static const Color lightBackground = Color(0xFFF6F7F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F3F6);
  static const Color lightOutline = Color(0xFFE4E7EC);
  static const Color lightTextPrimary = Color(0xFF111827);
  static const Color lightTextSecondary = Color(0xFF4B5563);
  static const Color lightTextMuted = Color(0xFF9CA3AF);

  // Dark neutrals
  static const Color darkBackground = Color(0xFF121316);
  static const Color darkSurface = Color(0xFF1C1E22);
  static const Color darkSurfaceVariant = Color(0xFF26292E);
  static const Color darkOutline = Color(0xFF34383F);
  static const Color darkTextPrimary = Color(0xFFF3F4F6);
  static const Color darkTextSecondary = Color(0xFFC4C8CF);
  static const Color darkTextMuted = Color(0xFF8B919A);

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color background(BuildContext context) =>
      _isDark(context) ? darkBackground : lightBackground;
  static Color surface(BuildContext context) =>
      _isDark(context) ? darkSurface : lightSurface;
  static Color surfaceVariant(BuildContext context) =>
      _isDark(context) ? darkSurfaceVariant : lightSurfaceVariant;
  static Color outline(BuildContext context) =>
      _isDark(context) ? darkOutline : lightOutline;
  static Color textPrimary(BuildContext context) =>
      _isDark(context) ? darkTextPrimary : lightTextPrimary;
  static Color textSecondary(BuildContext context) =>
      _isDark(context) ? darkTextSecondary : lightTextSecondary;
  static Color textMuted(BuildContext context) =>
      _isDark(context) ? darkTextMuted : lightTextMuted;
  static Color primarySoft(BuildContext context) =>
      _isDark(context) ? brandPrimarySoftDark : brandPrimarySoft;

  static List<BoxShadow> cardShadow(BuildContext context) => _isDark(context)
      ? const []
      : [
          BoxShadow(
            color: const Color(0xFF101828).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ];
}

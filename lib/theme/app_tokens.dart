import 'package:flutter/material.dart';

/// Shared design tokens derived from DESIGN.md.
class AppTokens {
  static const Color navy = Color(0xFF172033);
  static const Color cream = Color(0xFFF4F1EA);
  static const Color gold = Color(0xFFE8B85C);
  static const Color darkBg = Color(0xFF0F1522);
  static const Color darkCard = Color(0xFF182131);
  static const Color darkInput = Color(0xFF202A3A);

  // Radius scale (R-11)
  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 20;
  static const double radiusHero = 24;

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color pageBg(BuildContext context) =>
      isDark(context) ? darkBg : cream;

  static Color cardBg(BuildContext context) =>
      isDark(context) ? darkCard : Colors.white;

  static Color inputBg(BuildContext context) =>
      isDark(context) ? darkInput : cream;

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? Colors.white : navy;

  /// Meets WCAG AA (>= 4.5:1) on both light and dark surfaces.
  static Color textMuted(BuildContext context) =>
      isDark(context) ? const Color(0xFFB4BDCC) : const Color(0xFF525B6C);

  /// Muted text on dark navy hero cards (#172033).
  static const Color textMutedOnNavy = Color(0xFFC8D0DE);

  static Color primaryBtnBg(BuildContext context) =>
      isDark(context) ? gold : navy;

  static Color primaryBtnFg(BuildContext context) =>
      isDark(context) ? navy : Colors.white;

  static Color accentOrNavy(BuildContext context) =>
      isDark(context) ? gold : navy;

  /// Contrast-safe semantic colors (>= 4.5:1 on card surfaces).
  static Color incomeColor(BuildContext context) =>
      isDark(context) ? const Color(0xFF6FD49B) : const Color(0xFF1F6E43);

  static Color expenseColor(BuildContext context) =>
      isDark(context) ? const Color(0xFFF08A8A) : const Color(0xFFC23B3B);

  static Color warningColor(BuildContext context) =>
      isDark(context) ? const Color(0xFFF5B759) : const Color(0xFF9A5B00);

  /// AppBar badge container that adapts cleanly in dark mode (R-34).
  static Color appBarBadgeBg(BuildContext context) =>
      isDark(context) ? darkCard : navy;

  static Color appBarBadgeFg(BuildContext context) =>
      isDark(context) ? gold : Colors.white;
}

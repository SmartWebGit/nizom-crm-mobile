import 'package:flutter/material.dart';

/// Type scale of the friendly design (DESIGN.md, "Типографика"). Material role → design name:
///
/// | Role | Design name | Size / line / weight |
/// |---|---|---|
/// | titleLarge | title | 30 / 36 / 700 |
/// | headlineMedium | greeting | 28 / 34 / 700 |
/// | titleMedium | section | 20 / 28 / 700 |
/// | titleSmall | h3 | 17 / 24 / 600 |
/// | bodyLarge | field value | 17 / 24 / 400 |
/// | bodyMedium | body | 16 / 24 / 400 |
/// | bodySmall | sub (captions under a title) | 14 / 20 / 400 |
/// | headlineSmall | metric (numbers, sums) | 28 / 32 / 700, tabular |
/// | labelLarge | chip, button label | 16 / 20 / 600 |
/// | labelMedium, labelSmall | caption, badge, nav label | 13 / 18 / 600 |
///
/// 13 is the smallest size the app uses.
abstract final class AppTypography {
  /// Onest: has all Tajik letters (ӣ ӯ қ ғ ҳ ҷ) and tabular figures. Files are in `assets/fonts/`
  /// and declared in pubspec.yaml. Manrope from the web has no Tajik letters.
  static const String fontFamily = 'Onest';

  static const TextTheme textTheme = TextTheme(
    headlineMedium: TextStyle(
      fontSize: 28,
      height: 34 / 28,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.56,
    ),
    // metric: numbers, sums, KPI. Tabular figures keep digits aligned in columns.
    headlineSmall: TextStyle(
      fontSize: 28,
      height: 32 / 28,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.28,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    // title: screen title
    titleLarge: TextStyle(
      fontSize: 30,
      height: 36 / 30,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
    ),
    // section: block title
    titleMedium: TextStyle(
      fontSize: 20,
      height: 28 / 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
    ),
    // h3: row titles, lesson names
    titleSmall: TextStyle(
      fontSize: 17,
      height: 24 / 17,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(
      fontSize: 17,
      height: 24 / 17,
      fontWeight: FontWeight.w400,
    ),
    // body
    bodyMedium: TextStyle(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w400,
    ),
    // sub: captions under a title (use onSurfaceVariant for the color)
    bodySmall: TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w400,
    ),
    labelLarge: TextStyle(
      fontSize: 16,
      height: 20 / 16,
      fontWeight: FontWeight.w600,
    ),
    // caption / badge (13 is the smallest size we use)
    labelMedium: TextStyle(
      fontSize: 13,
      height: 18 / 13,
      fontWeight: FontWeight.w600,
    ),
    labelSmall: TextStyle(
      fontSize: 13,
      height: 18 / 13,
      fontWeight: FontWeight.w600,
    ),
  );
}

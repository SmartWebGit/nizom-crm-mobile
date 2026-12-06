import 'package:material_ui/material_ui.dart';

/// Type scale of the tactile kit (DESIGN.md, "Типографика"). Material role → kit name:
///
/// | Role | Kit name | Size / line / weight |
/// |---|---|---|
/// | titleLarge | title | 26 / 32 / 800 |
/// | headlineMedium | big sum | 28 / 34 / 800, tabular |
/// | headlineSmall | heading | 22 / 28 / 800, tabular |
/// | titleMedium | block title (sheet, dialog, header name) | 18 / 24 / 800 |
/// | titleSmall | row (name in a row) | 15 / 20 / 700 |
/// | bodyLarge | field value | 15 / 20 / 600 |
/// | bodyMedium | body | 14 / 20 / 600 |
/// | bodySmall | caption (under a row, badge text with w700) | 12 / 16 / 600 |
/// | labelLarge | button | 16 / 20 / 800 |
/// | labelMedium | control label (field label, segment, tab, chip) | 13 / 16 / 700 |
/// | labelSmall | label (COLUMN HEADER, counter) | 11 / 14 / 700 |
///
/// 11 is the smallest size the app uses. 800 only for titles, sums and buttons. Figures are tabular
/// everywhere, so sums and grades line up.
abstract final class AppTypography {
  /// Manrope, as in the team guide: a variable font, so `fontWeight` picks the weight. Files are in
  /// `assets/fonts/` and declared in pubspec.yaml.
  static const String fontFamily = 'Manrope';

  /// Manrope has no Tajik letters (ӣ ӯ қ ғ ҳ ҷ): they are taken from Onest.
  static const List<String> fontFamilyFallback = ['Onest'];

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static const TextTheme textTheme = TextTheme(
    // big sum: the total on a hero card
    headlineMedium: TextStyle(
      fontSize: 28,
      height: 34 / 28,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.28,
      fontFeatures: _tabular,
    ),
    // heading: lesson name on the hero, metrics (92%, 9,0), the student's name
    headlineSmall: TextStyle(
      fontSize: 22,
      height: 28 / 22,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.22,
      fontFeatures: _tabular,
    ),
    // title: screen title
    titleLarge: TextStyle(
      fontSize: 26,
      height: 32 / 26,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.26,
      fontFeatures: _tabular,
    ),
    // block title: sheet, dialog, the name in a header, the app bar
    titleMedium: TextStyle(
      fontSize: 18,
      height: 24 / 18,
      fontWeight: FontWeight.w800,
      fontFeatures: _tabular,
    ),
    // row: the name or title of a row
    titleSmall: TextStyle(
      fontSize: 15,
      height: 20 / 15,
      fontWeight: FontWeight.w700,
      fontFeatures: _tabular,
    ),
    // field value
    bodyLarge: TextStyle(
      fontSize: 15,
      height: 20 / 15,
      fontWeight: FontWeight.w600,
      fontFeatures: _tabular,
    ),
    // body
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w600,
      fontFeatures: _tabular,
    ),
    // caption under a row (use onSurfaceVariant for the color)
    bodySmall: TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w600,
      fontFeatures: _tabular,
    ),
    // button
    labelLarge: TextStyle(
      fontSize: 16,
      height: 20 / 16,
      fontWeight: FontWeight.w800,
      fontFeatures: _tabular,
    ),
    // control label: above a field, segment, tab, chip, the 46 button
    labelMedium: TextStyle(
      fontSize: 13,
      height: 16 / 13,
      fontWeight: FontWeight.w700,
      fontFeatures: _tabular,
    ),
    // label: COLUMN HEADER, counters (11 is the smallest size we use)
    labelSmall: TextStyle(
      fontSize: 11,
      height: 14 / 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.44,
      fontFeatures: _tabular,
    ),
  );
}

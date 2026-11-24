import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

import 'journal_lesson_chip.dart';

/// Sizes of the month table. The names column and the scrolling part are separate columns that
/// must line up row by row, so every row has the same fixed height in both.
abstract final class JournalGridMetrics {
  /// The names column. A short name ("Sharipov R.") fits on one line, a long one takes two.
  static const double nameWidth = 112;

  /// The "Total" column, the first one of the scrolling part.
  static const double totalWidth = 64;

  /// One lesson: a column of the same width as a day of the strip.
  static const double cellWidth = JournalLessonChip.width;
  static const double headerHeight = JournalLessonChip.height;
  static const double rowHeight = AppSizes.rowTall;

  /// The colored square inside a cell. The whole cell (56 × 64) is the touch target.
  static const double tileSize = 48;
}

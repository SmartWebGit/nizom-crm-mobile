import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';

/// Sizes of the month table (DESIGN.md, "Журнал · месяц"). The names column and the scrolling part
/// are separate columns that must line up row by row, so every row has the same fixed height in
/// both.
abstract final class JournalGridMetrics {
  /// The names column: the avatar and the name in two lines.
  static const double nameWidth = 128;

  /// The total column, at the end of the scrolling part.
  static const double totalWidth = 56;

  /// One lesson. An exam is wider: its scores have up to three digits.
  static const double cellWidth = 44;
  static const double examWidth = 56;
  static const double headerHeight = 46;
  static const double rowHeight = 46;

  /// The colored plate inside a cell. The whole cell is the touch target.
  static const double tileWidth = 34;
  static const double examTileWidth = 46;
  static const double tileHeight = 32;

  /// The width of a lesson's column.
  static double lessonWidth(LessonType type) =>
      type == LessonType.exam ? examWidth : cellWidth;
}

import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';

/// A period by its name, counted anew by Dushanbe's calendar each time it is used: a quick pick of
/// the period sheet, and what a template remembers (`periodPreset`, `nizom-docs/api/reports.md`).
enum ReportPeriodPreset {
  today,
  yesterday,
  thisWeek,
  thisMonth,
  lastMonth;

  /// The names are the web's own (`reports/id/configs/periodPresets.ts`): the server only keeps
  /// them.
  static ReportPeriodPreset? parse(Object? value) {
    for (final preset in values) {
      if (preset.name == value) return preset;
    }
    return null;
  }

  /// What a template of a report with such a period can remember: the ones the web knows too, so a
  /// shared template means the same days on both.
  static List<ReportPeriodPreset> forTemplate(ReportPeriodType type) =>
      switch (type) {
        ReportPeriodType.range => const [today, thisWeek, thisMonth, lastMonth],
        ReportPeriodType.month ||
        ReportPeriodType.months => const [thisMonth, lastMonth],
        ReportPeriodType.none => const [],
      };

  /// The days of this preset, both included.
  ({DateTime from, DateTime to}) days([DateTime? now]) {
    final clock = now ?? dushanbeNow();
    final day = DateTime(clock.year, clock.month, clock.day);
    return switch (this) {
      today => (from: day, to: day),
      yesterday => (
        from: DateTime(day.year, day.month, day.day - 1),
        to: DateTime(day.year, day.month, day.day - 1),
      ),
      thisWeek => (
        from: DateTime(day.year, day.month, day.day - day.weekday + 1),
        to: day,
      ),
      thisMonth => (from: DateTime(day.year, day.month), to: day),
      lastMonth => (
        from: DateTime(day.year, day.month - 1),
        to: DateTime(day.year, day.month, 0),
      ),
    };
  }

  /// [query] with this period, in the form a report of [type] asks for it.
  ReportQuery applyTo(
    ReportQuery query,
    ReportPeriodType type, [
    DateTime? now,
  ]) {
    final (:from, :to) = days(now);
    final month = DateTime(from.year, from.month);
    return switch (type) {
      ReportPeriodType.range => query.withPeriod(from: from, to: to),
      ReportPeriodType.month => query.withPeriod(month: month),
      ReportPeriodType.months => query.withPeriod(
        fromMonth: month,
        toMonth: month,
      ),
      ReportPeriodType.none => query,
    };
  }
}

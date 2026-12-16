import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';

/// Why a chosen period would be refused (400) by `/run` (`nizom-docs/api/reports.md`, "Ошибки").
enum ReportPeriodError { startAfterEnd, tooLong }

/// The longest `months` period the server takes.
const int reportMaxMonths = 12;

/// What is wrong with the period of [query] for [spec]; `null` when the server will take it.
ReportPeriodError? reportPeriodError(ReportPeriodSpec spec, ReportQuery query) {
  switch (spec.type) {
    case ReportPeriodType.range:
      final from = query.from;
      final to = query.to;
      if (from == null || to == null) return null;
      if (from.isAfter(to)) return ReportPeriodError.startAfterEnd;
      final maxDays = spec.maxDays;
      if (maxDays != null && to.difference(from).inDays + 1 > maxDays) {
        return ReportPeriodError.tooLong;
      }
      return null;
    case ReportPeriodType.months:
      final from = query.fromMonth;
      final to = query.toMonth;
      if (from == null || to == null) return null;
      if (from.isAfter(to)) return ReportPeriodError.startAfterEnd;
      final months = (to.year - from.year) * 12 + to.month - from.month + 1;
      return months > reportMaxMonths ? ReportPeriodError.tooLong : null;
    case ReportPeriodType.month:
    case ReportPeriodType.none:
      return null;
  }
}

/// The months a month picker offers, the newest first: a quarter ahead (a forecast may look
/// forward) and two years back, by Dushanbe.
List<DateTime> reportMonthChoices([DateTime? now]) {
  final clock = now ?? dushanbeNow();
  return [
    for (var shift = 3; shift >= -23; shift--)
      DateTime(clock.year, clock.month + shift),
  ];
}

/// This month by Dushanbe, as its first day.
DateTime reportThisMonth([DateTime? now]) {
  final clock = now ?? dushanbeNow();
  return DateTime(clock.year, clock.month);
}

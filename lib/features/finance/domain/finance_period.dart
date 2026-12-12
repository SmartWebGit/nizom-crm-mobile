import 'package:nizom_crm_mobile/core/utils/date.dart';

/// The periods the money screens offer on a phone: a day to check the till, a month to sum up.
/// Days are counted by Dushanbe, as the server counts them.
enum FinancePeriod {
  today,
  yesterday,
  thisMonth,
  lastMonth;

  /// The first and the last day of the period, both included, by Dushanbe's calendar.
  ({DateTime from, DateTime to}) range([DateTime? now]) {
    final clock = now ?? dushanbeNow();
    final day = DateTime(clock.year, clock.month, clock.day);
    return switch (this) {
      FinancePeriod.today => (from: day, to: day),
      FinancePeriod.yesterday => (
        from: DateTime(day.year, day.month, day.day - 1),
        to: DateTime(day.year, day.month, day.day - 1),
      ),
      FinancePeriod.thisMonth => (from: DateTime(day.year, day.month), to: day),
      FinancePeriod.lastMonth => (
        from: DateTime(day.year, day.month - 1),
        to: DateTime(day.year, day.month, 0),
      ),
    };
  }
}

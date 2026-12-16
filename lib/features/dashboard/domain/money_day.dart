import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// The branch's money of one day (`GET /api/Transaction/chart-data`, `nizom-docs/api/transactions.md`):
/// income and expense after reversals; for an Admin the expense is without salaries.
class MoneyDay {
  const MoneyDay({
    required this.date,
    required this.income,
    required this.expense,
  });

  final DateTime date;
  final num income;
  final num expense;

  bool get isEmpty => income == 0 && expense == 0;

  static MoneyDay? fromJson(Map<String, dynamic> json) {
    final date = parseDate(json['date']);
    if (date == null) return null;
    return MoneyDay(
      date: date,
      income: looseNum(json['income']) ?? 0,
      expense: looseNum(json['expense']) ?? 0,
    );
  }
}

/// The days of a period and their sums.
class MoneyDays {
  const MoneyDays(this.days);

  final List<MoneyDay> days;

  num get income => days.fold<num>(0, (sum, day) => sum + day.income);
  num get expense => days.fold<num>(0, (sum, day) => sum + day.expense);
}

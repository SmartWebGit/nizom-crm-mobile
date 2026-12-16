import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';

/// One month of "How we grow" (`GET /api/Dashboard/monthly-trends`, `nizom-docs/api/dashboard.md`):
/// the same figures as the analytics of that month; the current month so far. For an Admin the
/// expense is without salaries and [net] is `null`.
class MonthlyTrend {
  const MonthlyTrend({
    required this.month,
    this.isCurrent = false,
    this.income = 0,
    this.expense = 0,
    this.net,
    this.expectedAmount = 0,
    this.paidAmount = 0,
    this.collectionRate,
    this.activeStudents = 0,
    this.joinedStudents = 0,
    this.leftStudents = 0,
    this.attendancePercent,
  });

  /// The first day of the month.
  final DateTime month;
  final bool isCurrent;
  final num income;
  final num expense;
  final num? net;
  final num expectedAmount;
  final num paidAmount;

  /// `null` when nothing was due.
  final num? collectionRate;
  final int activeStudents;
  final int joinedStudents;
  final int leftStudents;

  /// `null` when there were no lessons.
  final num? attendancePercent;

  static MonthlyTrend? fromJson(Map<String, dynamic> json) {
    final month = parseApiMonth(json['month']);
    if (month == null) return null;
    return MonthlyTrend(
      month: month,
      isCurrent: json['isCurrent'] == true,
      income: looseNum(json['income']) ?? 0,
      expense: looseNum(json['expense']) ?? 0,
      net: looseNum(json['net']),
      expectedAmount: looseNum(json['expectedAmount']) ?? 0,
      paidAmount: looseNum(json['paidAmount']) ?? 0,
      collectionRate: looseNum(json['collectionRate']),
      activeStudents: looseInt(json['activeStudents']) ?? 0,
      joinedStudents: looseInt(json['joinedStudents']) ?? 0,
      leftStudents: looseInt(json['leftStudents']) ?? 0,
      attendancePercent: looseNum(json['attendancePercent']),
    );
  }

  /// `data` of the answer: the months, the oldest first.
  static List<MonthlyTrend> listFromJson(Map<String, dynamic> data) => [
    for (final item in data['months'] as List? ?? const [])
      if (item is Map<String, dynamic>) ?MonthlyTrend.fromJson(item),
  ];
}

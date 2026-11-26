import 'package:nizom_crm_mobile/core/utils/date.dart';

/// One line of a payslip (`payroll-payslip.md` §2.3): what, how it was counted, why, the sum.
class PayslipLine {
  const PayslipLine({
    required this.title,
    required this.amount,
    this.details,
    this.note,
  });

  factory PayslipLine.fromJson(Map<String, dynamic> json) => PayslipLine(
    title: (json['title'] as String?)?.trim() ?? '',
    amount: (json['amount'] as num?) ?? 0,
    details: _text(json['details']),
    note: _text(json['note']),
  );

  final String title;
  final num amount;

  /// "20% от 2000".
  final String? details;

  /// The reason or a correction ("исправлено (посчитано 400): …").
  final String? note;
}

/// The mentor's payslip for one month (`GET /api/MyPayroll/records/{id}/payslip`; only approved or
/// paid months, others are 404). `statusDisplay` and `paymentMethodDisplay` from the backend are
/// not localised, so the app shows the status by [status] only.
class Payslip {
  const Payslip({
    required this.recordId,
    required this.month,
    required this.year,
    required this.status,
    required this.isFinal,
    required this.accruals,
    required this.accrualsTotal,
    required this.deductions,
    required this.deductionsTotal,
    required this.netAmount,
    this.fullName,
    this.centerName,
    this.approvedDate,
    this.paidDate,
    this.plannedWorkDays = 0,
    this.workedDays = 0,
  });

  factory Payslip.fromJson(Map<String, dynamic> json) {
    List<PayslipLine> lines(Object? value) => [
      if (value is List)
        for (final item in value.whereType<Map<String, dynamic>>())
          PayslipLine.fromJson(item),
    ];
    return Payslip(
      recordId: (json['recordId'] as num?)?.toInt() ?? 0,
      fullName: _text(json['fullName']),
      centerName: _text(json['centerName']),
      month: (json['month'] as num?)?.toInt() ?? 1,
      year: (json['year'] as num?)?.toInt() ?? 2026,
      status: (json['status'] as num?)?.toInt() ?? 0,
      isFinal: json['isFinal'] == true,
      approvedDate: parseDate(json['approvedDate']),
      paidDate: parseDate(json['paidDate']),
      plannedWorkDays: (json['plannedWorkDays'] as num?)?.toInt() ?? 0,
      workedDays: (json['workedDays'] as num?)?.toInt() ?? 0,
      accruals: lines(json['accruals']),
      accrualsTotal: (json['accrualsTotal'] as num?) ?? 0,
      deductions: lines(json['deductions']),
      deductionsTotal: (json['deductionsTotal'] as num?) ?? 0,
      netAmount: (json['netAmount'] as num?) ?? 0,
    );
  }

  final int recordId;
  final String? fullName;
  final String? centerName;
  final int month;
  final int year;

  /// 2 Approved, 3 Paid (see `PayrollStatusLabel`).
  final int status;

  /// `false`: the sums are not final yet — the PDF says "Draft".
  final bool isFinal;
  final DateTime? approvedDate;
  final DateTime? paidDate;

  /// 0: no work schedule, the timesheet line is not shown.
  final int plannedWorkDays;
  final int workedDays;
  final List<PayslipLine> accruals;
  final num accrualsTotal;
  final List<PayslipLine> deductions;
  final num deductionsTotal;
  final num netAmount;

  /// Whether the month has a payslip at all: the backend gives one only for approved or paid months.
  static bool isAvailableFor(int status) => status == 2 || status == 3;
}

String? _text(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

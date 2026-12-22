import 'package:nizom_crm_mobile/core/enums/payroll_component_kind.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';

/// One line of how a sum came to be (`lines` of the card): a kind of pay for a period.
class PayrollLine {
  const PayrollLine({
    required this.kind,
    required this.groupName,
    required this.periodFrom,
    required this.periodTo,
    required this.quantity,
    required this.base,
    required this.amount,
    required this.sourcePeriod,
  });

  /// `null` for a kind this app does not know.
  static PayrollLine? tryParse(Map<String, dynamic> json) {
    final kind = PayrollComponentKind.fromValue(json['kind']);
    if (kind == null) return null;
    final month = looseInt(json['sourceMonth']);
    final year = looseInt(json['sourceYear']);
    return PayrollLine(
      kind: kind,
      groupName: nonEmptyString(json['groupName']),
      periodFrom: parseDate(json['periodFrom']),
      periodTo: parseDate(json['periodTo']),
      quantity: looseNum(json['quantity']),
      base: looseNum(json['base']),
      amount: looseNum(json['amount']) ?? 0,
      sourcePeriod: month == null || year == null
          ? null
          : '${month.toString().padLeft(2, '0')}.$year',
    );
  }

  final PayrollComponentKind kind;
  final String? groupName;
  final DateTime? periodFrom;
  final DateTime? periodTo;

  /// Days, hours or lessons.
  final num? quantity;

  /// "Out of how many".
  final num? base;
  final num amount;

  /// A late payment for that month (`08.2026`), not this month's own line.
  final String? sourcePeriod;
}

/// What happened to a record (`events`): who did what, when.
class PayrollEvent {
  const PayrollEvent({
    required this.kind,
    required this.amount,
    required this.reason,
    required this.userName,
    required this.at,
  });

  static PayrollEvent? tryParse(Map<String, dynamic> json) {
    final kind = looseInt(json['kind']);
    if (kind == null) return null;
    return PayrollEvent(
      kind: kind,
      amount: looseNum(json['amount']),
      reason: nonEmptyString(json['reason']),
      userName: nonEmptyString(json['userName']),
      at: parseDate(json['at']),
    );
  }

  /// `PayrollEventKind`: 0 calculated, 1 approved, 2 unapproved, 3 paid, 4 adjustment added,
  /// 5 changed, 6 deleted, 7 debt carried.
  final int kind;
  final num? amount;
  final String? reason;
  final String? userName;
  final DateTime? at;
}

/// A person's pay for a month: `GET /api/Payroll/records/{id}` (`nizom-docs/api/salary.md`, §5).
class PayrollRecord {
  const PayrollRecord({
    required this.id,
    required this.mentorId,
    required this.employeeUserId,
    required this.fullName,
    required this.month,
    required this.year,
    required this.status,
    required this.isStale,
    required this.correctionWarnings,
    required this.plannedWorkDays,
    required this.workedDays,
    required this.amounts,
    required this.bonusAmount,
    required this.fineAmount,
    required this.advanceDeduction,
    required this.debtCarriedIn,
    required this.debtCarriedOut,
    required this.correctionsAmount,
    required this.grossAmount,
    required this.netAmount,
    this.roundedNetAmount,
    required this.paymentMethod,
    required this.paidDate,
    required this.lines,
    required this.adjustments,
    required this.events,
  });

  factory PayrollRecord.fromJson(Map<String, dynamic> json) {
    List<T> list<T>(String key, T? Function(Map<String, dynamic>) parse) {
      final value = json[key];
      return [
        if (value is List)
          for (final item in value)
            if (item is Map<String, dynamic>) ?parse(item),
      ];
    }

    num amount(String key) => looseNum(json[key]) ?? 0;
    return PayrollRecord(
      id: looseInt(json['id']) ?? 0,
      mentorId: looseInt(json['mentorId']),
      employeeUserId: looseInt(json['employeeUserId']),
      fullName: trimmedString(json['fullName']),
      month: looseInt(json['month']) ?? 0,
      year: looseInt(json['year']) ?? 0,
      status: PayrollStatus.fromValue(json['status']),
      isStale: json['isStale'] == true,
      correctionWarnings: looseInt(json['correctionWarnings']) ?? 0,
      plannedWorkDays: looseInt(json['plannedWorkDays']),
      workedDays: looseInt(json['workedDays']),
      amounts: {
        PayrollComponentKind.fixed: amount('fixedAmount'),
        PayrollComponentKind.daily: amount('dailyAmount'),
        PayrollComponentKind.hourly: amount('hourlyAmount'),
        PayrollComponentKind.perLesson: amount('perLessonAmount'),
        PayrollComponentKind.perGroup: amount('perGroupAmount'),
        PayrollComponentKind.percentage: amount('percentageAmount'),
      },
      bonusAmount: amount('bonusAmount'),
      fineAmount: amount('fineAmount'),
      advanceDeduction: amount('advanceDeduction'),
      debtCarriedIn: amount('debtCarriedIn'),
      debtCarriedOut: amount('debtCarriedOut'),
      correctionsAmount: amount('correctionsAmount'),
      grossAmount: amount('grossAmount'),
      netAmount: amount('netAmount'),
      roundedNetAmount: looseNum(json['roundedNetAmount']),
      paymentMethod: looseInt(json['paymentMethod']),
      paidDate: parseDate(json['paidDate']),
      lines: list('lines', PayrollLine.tryParse),
      adjustments: list('adjustments', PayrollAdjustment.tryParse),
      events: list('events', PayrollEvent.tryParse),
    );
  }

  final int id;
  final int? mentorId;
  final int? employeeUserId;
  final String fullName;
  final int month;
  final int year;
  final PayrollStatus status;

  /// Calculated, and the data changed after: "Recalculate".
  final bool isStale;
  final int correctionWarnings;
  final int? plannedWorkDays;
  final int? workedDays;

  /// The pay of each kind (zero ones are not shown).
  final Map<PayrollComponentKind, num> amounts;
  final num bonusAmount;
  final num fineAmount;
  final num advanceDeduction;
  final num debtCarriedIn;
  final num debtCarriedOut;
  final num correctionsAmount;
  final num grossAmount;
  final num netAmount;

  /// [netAmount] in whole somoni: what "approve" pays unless the exact sum is chosen. `null` from
  /// an older server.
  final num? roundedNetAmount;
  final int? paymentMethod;
  final DateTime? paidDate;
  final List<PayrollLine> lines;
  final List<PayrollAdjustment> adjustments;
  final List<PayrollEvent> events;

  /// A month closed for changes: approved or paid.
  bool get isLocked =>
      status == PayrollStatus.approved || status == PayrollStatus.paid;
}

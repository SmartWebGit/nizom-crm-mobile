import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';

/// Where a correction goes (`nizom-docs/api/payroll-corrections.md` §3, §7): an existing record, or
/// a person and a month. The second creates a draft when the month is not calculated yet (an
/// advance in the middle of it), and carries a correction of a closed month into the next one.
class PayrollTarget {
  const PayrollTarget.record(int this.recordId)
    : mentorId = null,
      employeeUserId = null,
      month = null,
      year = null,
      correctsRecordId = null;

  const PayrollTarget._person({
    required this.mentorId,
    required this.employeeUserId,
    required this.month,
    required this.year,
    this.correctsRecordId,
  }) : recordId = null;

  /// The month of a person from the month's list, with or without a record.
  factory PayrollTarget.ofRow(
    PayrollCloseRow row, {
    required int month,
    required int year,
  }) => switch (row.recordId) {
    final id? => PayrollTarget.record(id),
    null => PayrollTarget._person(
      mentorId: row.mentorId,
      employeeUserId: row.employeeUserId,
      month: month,
      year: year,
    ),
  };

  /// The record itself while it can be changed; the month after it once it is approved or paid.
  factory PayrollTarget.ofRecord(PayrollRecord record) {
    if (!record.isLocked) return PayrollTarget.record(record.id);
    final next = DateTime(record.year, record.month + 1);
    return PayrollTarget._person(
      mentorId: record.mentorId,
      employeeUserId: record.employeeUserId,
      month: next.month,
      year: next.year,
      correctsRecordId: record.id,
    );
  }

  final int? recordId;
  final int? mentorId;
  final int? employeeUserId;
  final int? month;
  final int? year;

  /// The closed record a later month corrects.
  final int? correctsRecordId;

  /// The correction lands in the next month.
  bool get isNextMonth => correctsRecordId != null;

  /// The addressing part of a request. [centerId] only matters without a record: a SuperAdmin has to
  /// name the branch of the draft.
  Map<String, Object?> toJson({int? centerId}) => recordId != null
      ? {'payrollRecordId': recordId}
      : {
          'mentorId': ?mentorId,
          'employeeUserId': ?employeeUserId,
          'month': month,
          'year': year,
          'centerId': ?centerId,
          'correctsPayrollRecordId': ?correctsRecordId,
        };
}

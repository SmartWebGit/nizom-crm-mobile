import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_event.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_group.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_line.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_substitution.dart';

part 'payroll_record.freezed.dart';
part 'payroll_record.g.dart';

/// The objects of the list at [key] whose [field] this app knows: a kind of a newer server stays
/// out instead of being shown as something else.
List<Map<String, dynamic>> _known(
  Map<dynamic, dynamic> json,
  String key,
  String field,
  Object? Function(Object? value) read,
) {
  final value = json[key];
  return [
    if (value is List)
      for (final item in value)
        if (item is Map<String, dynamic> && read(item[field]) != null) item,
  ];
}

Object? _knownLines(Map<dynamic, dynamic> json, String key) =>
    _known(json, key, 'kind', PayrollComponentKind.fromValue);

Object? _knownAdjustments(Map<dynamic, dynamic> json, String key) =>
    _known(json, key, 'type', PayrollAdjustmentType.fromValue);

Object? _knownEvents(Map<dynamic, dynamic> json, String key) =>
    _known(json, key, 'kind', PayrollEventKind.fromValue);

/// A person's pay for a month: `GET /api/Payroll/records/{id}` (`nizom-docs/api/salary.md`, §5).
@Freezed(toJson: false)
abstract class PayrollRecord with _$PayrollRecord {
  const factory PayrollRecord({
    @JsonKey(defaultValue: 0) required int id,
    int? mentorId,
    int? employeeUserId,
    @JsonKey(fromJson: trimmedString) required String fullName,
    @JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,
    @JsonKey(fromJson: nonEmptyString) String? centerName,
    @Default(0) int month,
    @Default(0) int year,
    @JsonKey(fromJson: PayrollStatus.fromValue) required PayrollStatus status,

    /// Calculated, and the data changed after: "Recalculate".
    @Default(false) bool isStale,

    /// Line corrections the calculation has moved away from.
    @Default(0) int correctionWarnings,
    int? plannedWorkDays,
    int? workedDays,
    @Default(0) num fixedAmount,
    @Default(0) num dailyAmount,
    @Default(0) num hourlyAmount,
    @Default(0) num perLessonAmount,
    @Default(0) num perGroupAmount,

    /// This month's percent and the late payments' one.
    @Default(0) num percentageAmount,

    /// The hours of [hourlyAmount], the groups of [perGroupAmount], the payments
    /// [percentageAmount] is taken of (the late ones not among them).
    @Default(0) num totalHours,
    @Default(0) num totalGroup,
    @Default(0) num totalStudentPayments,
    @Default(0) num bonusAmount,
    @Default(0) num fineAmount,
    @Default(0) num advanceDeduction,
    @Default(0) num debtCarriedIn,
    @Default(0) num debtCarriedOut,

    /// Line corrections, lines of one's own and the rounding, signed; a part of [grossAmount].
    @Default(0) num correctionsAmount,
    @Default(0) num grossAmount,
    @Default(0) num netAmount,

    /// [netAmount] in whole somoni: what "approve" pays unless the exact sum is chosen. `null` from
    /// an older server.
    num? roundedNetAmount,
    @JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? paymentMethod,
    @JsonKey(fromJson: parseDate) DateTime? approvedDate,
    @JsonKey(fromJson: parseDate) DateTime? paidDate,

    /// The page of the online receipt, once it is paid.
    @JsonKey(fromJson: nonEmptyString) String? receiptCode,
    @JsonKey(readValue: _knownLines)
    @Default(<PayrollLine>[])
    List<PayrollLine> lines,
    @JsonKey(readValue: _knownAdjustments)
    @Default(<PayrollAdjustment>[])
    List<PayrollAdjustment> adjustments,

    /// The newest first.
    @JsonKey(readValue: _knownEvents)
    @Default(<PayrollEvent>[])
    List<PayrollEvent> events,

    /// Only a teacher has these two.
    @JsonKey(readValue: objectList)
    @Default(<PayrollGroup>[])
    List<PayrollGroup> groups,
    @JsonKey(readValue: objectList)
    @Default(<PayrollSubstitution>[])
    List<PayrollSubstitution> substitutions,
  }) = _PayrollRecord;

  const PayrollRecord._();

  factory PayrollRecord.fromJson(Map<String, dynamic> json) =>
      _$PayrollRecordFromJson(json);

  /// A month closed for changes: approved or paid.
  bool get isLocked =>
      status == PayrollStatus.approved || status == PayrollStatus.paid;

  /// There is a sum to show and a payslip to send: counted, approved or paid.
  bool get isCalculated => isLocked || status == PayrollStatus.calculated;

  bool get isMentor => mentorId != null;

  /// Whose month it is: the same key as of the person's row in the month's list.
  SalaryPersonMonth get personMonth => (
    mentorId: mentorId,
    employeeUserId: employeeUserId,
    month: month,
    year: year,
  );

  /// "08.2026", as in the name of the payslip's file.
  String get period => '${month.toString().padLeft(2, '0')}.$year';

  num amountOf(PayrollComponentKind kind) => switch (kind) {
    PayrollComponentKind.fixed => fixedAmount,
    PayrollComponentKind.daily => dailyAmount,
    PayrollComponentKind.hourly => hourlyAmount,
    PayrollComponentKind.perLesson => perLessonAmount,
    PayrollComponentKind.perGroup => perGroupAmount,
    PayrollComponentKind.percentage => percentageAmount,
  };

  num sumOf(PayrollAdjustmentType type) => adjustments
      .where((adjustment) => adjustment.type == type)
      .fold(0, (sum, adjustment) => sum + adjustment.amount);

  /// What the corrected lines add or take, to the diram: [correctionsAmount] without the lines of
  /// one's own and the rounding (subtracting 0.40 leaves dust that would read as "+0").
  num get lineCorrectionsAmount =>
      ((correctionsAmount -
                  sumOf(PayrollAdjustmentType.manualLine) -
                  sumOf(PayrollAdjustmentType.rounding)) *
              100)
          .round() /
      100;

  /// This month's own lines.
  List<PayrollLine> get ownLines =>
      lines.where((line) => !line.isLate).toList();

  /// Late payments for closed months, the oldest month first.
  List<PayrollLine> get lateLines =>
      lines.where((line) => line.isLate).toList()..sort(
        (a, b) => [
          a.sourceYear!.compareTo(b.sourceYear!),
          a.sourceMonth!.compareTo(b.sourceMonth!),
          (a.groupName ?? '').compareTo(b.groupName ?? ''),
        ].firstWhere((order) => order != 0, orElse: () => 0),
      );

  /// What stands in the list of corrections: a corrected line says it on the line itself.
  List<PayrollAdjustment> get ownAdjustments => adjustments
      .where((item) => item.type != PayrollAdjustmentType.lineCorrection)
      .toList();

  /// The salary followed the days worked, so the timesheet explains the sum.
  bool get isFixedByWorkedDays => lines.any(
    (line) => line.kind == PayrollComponentKind.fixed && line.fixedByWorkedDays,
  );

  int get unconfirmedLessonCount =>
      groups.fold(0, (sum, group) => sum + group.unconfirmedLessonCount);
}

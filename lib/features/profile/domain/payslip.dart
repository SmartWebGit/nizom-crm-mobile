import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'payslip.freezed.dart';
part 'payslip.g.dart';

/// One line of a payslip (`payroll-payslip.md` §2.3): what, how it was counted, why, the sum.
@Freezed(toJson: false)
abstract class PayslipLine with _$PayslipLine {
  const factory PayslipLine({
    @JsonKey(fromJson: trimmedString) required String title,
    @JsonKey(defaultValue: 0) required num amount,

    /// "20% от 2000".
    @JsonKey(fromJson: nonEmptyString) String? details,

    /// The reason or a correction ("исправлено (посчитано 400): …").
    @JsonKey(fromJson: nonEmptyString) String? note,
  }) = _PayslipLine;

  factory PayslipLine.fromJson(Map<String, dynamic> json) =>
      _$PayslipLineFromJson(json);
}

/// The mentor's payslip for one month (`GET /api/MyPayroll/records/{id}/payslip`; only approved or
/// paid months, others are 404). `statusDisplay` and `paymentMethodDisplay` from the backend are
/// not localised, so the app shows the status by [status] only.
@Freezed(toJson: false)
abstract class Payslip with _$Payslip {
  const factory Payslip({
    @JsonKey(defaultValue: 0) required int recordId,
    @JsonKey(defaultValue: 1) required int month,
    @JsonKey(defaultValue: 2026) required int year,

    /// Only approved or paid months have a payslip (see `PayrollStatusLabel`).
    @JsonKey(fromJson: PayrollStatus.fromValue) required PayrollStatus status,

    /// `false`: the sums are not final yet — the PDF says "Draft".
    @JsonKey(defaultValue: false) required bool isFinal,
    @JsonKey(readValue: objectList, defaultValue: <PayslipLine>[])
    required List<PayslipLine> accruals,
    @JsonKey(defaultValue: 0) required num accrualsTotal,
    @JsonKey(readValue: objectList, defaultValue: <PayslipLine>[])
    required List<PayslipLine> deductions,
    @JsonKey(defaultValue: 0) required num deductionsTotal,
    @JsonKey(defaultValue: 0) required num netAmount,

    /// [netAmount] in whole somoni; `null` from an older server.
    num? roundedNetAmount,
    @JsonKey(fromJson: nonEmptyString) String? fullName,
    @JsonKey(fromJson: nonEmptyString) String? centerName,
    @JsonKey(fromJson: parseDate) DateTime? approvedDate,
    @JsonKey(fromJson: parseDate) DateTime? paidDate,

    /// 0: no work schedule, the timesheet line is not shown.
    @Default(0) int plannedWorkDays,
    @Default(0) int workedDays,
  }) = _Payslip;

  factory Payslip.fromJson(Map<String, dynamic> json) =>
      _$PayslipFromJson(json);
}

/// The name the shared PDF gets: `payslip-2026-08.pdf`. Ours, not the server's
/// `Content-Disposition` one, so a full name never ends up in a file name on the phone.
extension PayslipFileName on Payslip {
  String get pdfFileName =>
      'payslip-$year-${month.toString().padLeft(2, '0')}.pdf';
}

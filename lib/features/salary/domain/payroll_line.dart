import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'payroll_line.freezed.dart';
part 'payroll_line.g.dart';

/// The record drops the lines of a kind this app does not know before they get here
/// (`payroll_record.dart`), so the fallback is never seen.
PayrollComponentKind _kind(Object? value) =>
    PayrollComponentKind.fromValue(value) ?? PayrollComponentKind.fixed;

/// One line of how a sum came to be (`lines` of the card, `nizom-docs/api/payroll-contracts.md`
/// §7): a kind of pay for a period, what the server counted and what stands after a correction by
/// hand (`payroll-corrections.md` §10).
@Freezed(toJson: false)
abstract class PayrollLine with _$PayrollLine {
  const factory PayrollLine({
    @JsonKey(fromJson: _kind) required PayrollComponentKind kind,

    /// What a correction is sent with, exactly as it came. `null` from an older server: such a line
    /// cannot be corrected.
    @JsonKey(fromJson: nonEmptyString) String? key,
    @JsonKey(fromJson: nonEmptyString) String? groupName,
    @JsonKey(fromJson: parseDay) DateTime? periodFrom,
    @JsonKey(fromJson: parseDay) DateTime? periodTo,

    /// Days, hours or held lessons.
    num? quantity,

    /// "Out of how many": the month's days or all the group's lessons.
    num? base,

    /// Somoni, or a percent when [kind] is a share.
    num? rate,

    /// The students' payments the percent is taken of.
    num? baseAmount,

    /// The salary was counted by the days worked, not in full.
    @Default(false) bool fixedByWorkedDays,

    /// The final sum: with the correction when there is one. Below zero for a late refund of a
    /// payment already counted (`salary.md` §8.2).
    @Default(0) num amount,

    /// What the server counts now.
    num? calculatedAmount,
    @Default(false) bool isCorrected,

    /// The correction itself, an adjustment of the type "line correction".
    int? correctionId,
    @JsonKey(fromJson: nonEmptyString) String? correctionReason,

    /// What was counted when the correction was saved.
    num? calculatedAmountAtCorrection,

    /// The calculation moved on after the correction; the hand-made sum still stands.
    @Default(false) bool calculationChanged,

    /// The calculation has no such line any more: only the correction holds it.
    @Default(false) bool missingFromCalculation,
    int? sourceMonth,
    int? sourceYear,
  }) = _PayrollLine;

  const PayrollLine._();

  factory PayrollLine.fromJson(Map<String, dynamic> json) =>
      _$PayrollLineFromJson(json);

  /// The percent of a payment for an already approved month that came late (`salary.md` §8).
  bool get isLate => sourceMonth != null && sourceYear != null;

  /// `08.2026`: the study month a late payment is for.
  String? get sourcePeriod =>
      isLate ? '${sourceMonth.toString().padLeft(2, '0')}.$sourceYear' : null;

  /// Whether the dates say nothing new: the line covers the whole of its month.
  bool get coversWholeMonth {
    final from = periodFrom;
    final to = periodTo;
    if (from == null || to == null) return true;
    // Day 0 of the next month is the last day of this one.
    return from.day == 1 && to == DateTime(from.year, from.month + 1, 0);
  }
}

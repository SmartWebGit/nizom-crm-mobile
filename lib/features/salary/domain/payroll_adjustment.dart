import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'payroll_adjustment.freezed.dart';
part 'payroll_adjustment.g.dart';

/// The kind of a correction of a month's pay (`AdjustmentType`,
/// `nizom-docs/api/payroll-corrections.md`, §2).
enum PayrollAdjustmentType {
  bonus(0),
  fine(1),
  advance(2),
  debtCarriedOut(3),
  debtCarriedIn(4),

  /// The sum of a counted line changed by hand: shown on the line itself.
  lineCorrection(5),

  /// "Other": a line with a title of its own, signed.
  manualLine(6),

  /// The server's line that rounds the payout to whole somoni at approval, signed; never changed by
  /// hand.
  rounding(7);

  const PayrollAdjustmentType(this.value);

  final int value;

  static PayrollAdjustmentType? fromValue(Object? value) {
    for (final type in values) {
      if (type.value == value) return type;
    }
    return null;
  }

  /// What a person can add by hand, in the order of the form.
  static const manual = [bonus, fine, advance, manualLine];

  /// The amount is taken off the pay; the others are signed or added.
  bool get isDeduction =>
      this == fine || this == advance || this == debtCarriedIn;
}

/// Unknown types are dropped by the record (`payroll_record.dart`), so the fallback is never seen.
PayrollAdjustmentType _type(Object? value) =>
    PayrollAdjustmentType.fromValue(value) ?? PayrollAdjustmentType.bonus;

/// One correction in a record's card: a bonus, a fine, an advance, a carried debt, a line of one's
/// own.
@Freezed(toJson: false)
abstract class PayrollAdjustment with _$PayrollAdjustment {
  const factory PayrollAdjustment({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(fromJson: _type) required PayrollAdjustmentType type,
    @Default(0) num amount,
    @JsonKey(fromJson: nonEmptyString) String? reason,
    @JsonKey(name: 'createdByUserName', fromJson: nonEmptyString)
    String? createdBy,
    @JsonKey(fromJson: parseDate) DateTime? createdAt,

    /// The cash expense of an advance: deleting the advance removes it too.
    int? transactionId,

    /// `08.2026`: the month it belongs to, when not this one.
    @JsonKey(fromJson: nonEmptyString) String? sourcePeriod,

    /// The caption of a line of one's own.
    @JsonKey(fromJson: nonEmptyString) String? title,
    @Default(false) bool canEdit,
    @Default(false) bool canDelete,
  }) = _PayrollAdjustment;

  const PayrollAdjustment._();

  factory PayrollAdjustment.fromJson(Map<String, dynamic> json) =>
      _$PayrollAdjustmentFromJson(json);

  /// What it does to the payout: below zero when it takes money away.
  num get signedAmount => type.isDeduction ? -amount : amount;
}

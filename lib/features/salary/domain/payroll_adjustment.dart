import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// The kind of a correction of a month's pay (`AdjustmentType`,
/// `nizom-docs/api/payroll-corrections.md`, §2).
enum PayrollAdjustmentType {
  bonus(0),
  fine(1),
  advance(2),
  debtCarriedOut(3),
  debtCarriedIn(4),
  lineCorrection(5),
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

  /// What a person can add by hand here (the others have their own routes).
  static const manual = [bonus, fine, advance];

  /// The amount is taken off the pay.
  bool get isDeduction =>
      this == fine || this == advance || this == debtCarriedIn;
}

/// One correction in a record's card: a bonus, a fine, an advance, a carried debt.
class PayrollAdjustment {
  const PayrollAdjustment({
    required this.id,
    required this.type,
    required this.amount,
    required this.reason,
    required this.createdBy,
    required this.createdAt,
    required this.sourcePeriod,
    required this.title,
    required this.canEdit,
    required this.canDelete,
  });

  /// `null` for a type this app does not know.
  static PayrollAdjustment? tryParse(Map<String, dynamic> json) {
    final type = PayrollAdjustmentType.fromValue(json['type']);
    if (type == null) return null;
    return PayrollAdjustment(
      id: looseInt(json['id']) ?? 0,
      type: type,
      amount: looseNum(json['amount']) ?? 0,
      reason: nonEmptyString(json['reason']),
      createdBy: nonEmptyString(json['createdByUserName']),
      createdAt: parseDate(json['createdAt']),
      sourcePeriod: nonEmptyString(json['sourcePeriod']),
      title: nonEmptyString(json['title']),
      canEdit: json['canEdit'] == true,
      canDelete: json['canDelete'] == true,
    );
  }

  final int id;
  final PayrollAdjustmentType type;
  final num amount;
  final String? reason;
  final String? createdBy;
  final DateTime? createdAt;

  /// `08.2026`: the month it belongs to, when not this one.
  final String? sourcePeriod;

  /// The caption of a hand-made line.
  final String? title;
  final bool canEdit;
  final bool canDelete;
}

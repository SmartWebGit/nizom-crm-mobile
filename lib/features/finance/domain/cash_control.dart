import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'cash_control.freezed.dart';
part 'cash_control.g.dart';

/// The manager's check of the cashiers for a period (`GET /api/CashControl/summary`,
/// `nizom-docs/api/cash-control.md`): the totals, one line per cashier and what needs a look.
@Freezed(toJson: false)
abstract class CashControlSummary with _$CashControlSummary {
  const factory CashControlSummary({
    @JsonKey(readValue: _readTotals) required CashierTotals totals,
    @JsonKey(readValue: objectList)
    @Default(<CashierTotals>[])
    List<CashierTotals> cashiers,
    @Default(0) int openComplaints,
    @Default(0) int smsProblems,
    @Default(0) int suspiciousPhones,
    @Default(0) int chargeAnomalies,
    @Default(0) int attendingNotPaying,
  }) = _CashControlSummary;

  factory CashControlSummary.fromJson(Map<String, dynamic> json) =>
      _$CashControlSummaryFromJson(json);
}

Object? _readTotals(Map<dynamic, dynamic> json, String key) =>
    jsonObject(json[key]) ?? const <String, dynamic>{};

/// What one cashier (or everyone, in `totals`) took and gave back. `userId` is `null` for the
/// automatic operations and for the totals line.
@Freezed(toJson: false)
abstract class CashierTotals with _$CashierTotals {
  const factory CashierTotals({
    int? userId,
    @JsonKey(fromJson: nonEmptyString) String? name,
    @Default(0) int topUpCount,
    @Default(0) num topUpCash,
    @Default(0) num topUpNonCash,
    @Default(0) num topUpUnknownMethod,
    @Default(0) int withdrawCount,
    @Default(0) num withdrawAmount,
    @Default(0) int reversalCount,
    @Default(0) num reversalAmount,

    /// Top-ups and refunds without a single printed paper receipt.
    @Default(0) int withoutReceiptCount,
    @Default(0) num withoutReceiptCashAmount,
    @Default(0) int expenseCount,
    @Default(0) num expenseAmount,
  }) = _CashierTotals;

  const CashierTotals._();

  factory CashierTotals.fromJson(Map<String, dynamic> json) =>
      _$CashierTotalsFromJson(json);

  num get topUpTotal => topUpCash + topUpNonCash + topUpUnknownMethod;
}

/// One top-up or refund at the cash desk (`GET /api/CashControl/operations`).
@Freezed(toJson: false)
abstract class CashOperation with _$CashOperation {
  const factory CashOperation({
    @JsonKey(defaultValue: 0) required int accountLogId,
    @JsonKey(fromJson: nonEmptyString) String? receiptCode,

    /// `TopUp` or `Withdraw`.
    @JsonKey(defaultValue: '') required String type,

    /// Signed: a refund is negative.
    @Default(0) num amount,
    @JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? paymentMethod,
    @JsonKey(fromJson: parseDate) DateTime? createdAt,
    @JsonKey(fromJson: nonEmptyString) String? cashierName,
    int? studentId,
    @JsonKey(fromJson: nonEmptyString) String? studentName,
    @JsonKey(fromJson: nonEmptyString) String? note,
    @Default(false) bool isReversed,
    @Default(false) bool receiptPrinted,

    /// `false`: no SMS reached the client; `null`: before SMS were tied to operations.
    bool? clientNotified,
  }) = _CashOperation;

  factory CashOperation.fromJson(Map<String, dynamic> json) =>
      _$CashOperationFromJson(json);
}

/// How the money of a top-up or refund was paid (`method` of `GET /api/CashControl/operations`:
/// `0` cash, `1` card, `3` online; `unknownMethod=true` when it was not given).
enum CashMethodFilter {
  cash,
  card,
  online,
  unknown;

  /// The query parameter of the choice.
  Map<String, Object> get query => switch (this) {
    CashMethodFilter.cash => const {'method': 0},
    CashMethodFilter.card => const {'method': 1},
    CashMethodFilter.online => const {'method': 3},
    CashMethodFilter.unknown => const {'unknownMethod': true},
  };
}

/// What a correction was (`kind` of `GET /api/CashControl/corrections`).
enum CashCorrectionKind {
  reversal(0),
  withdraw(1),
  adjustment(2),
  discount(3);

  const CashCorrectionKind(this.value);

  final int value;

  static CashCorrectionKind? fromValue(Object? value) {
    for (final kind in values) {
      if (kind.value == value) return kind;
    }
    return null;
  }
}

/// A cancellation, refund, correction or discount (`GET /api/CashControl/corrections`): who made
/// it, why and, for a cancellation, what was cancelled and who had made it.
@Freezed(toJson: false)
abstract class CashCorrection with _$CashCorrection {
  const factory CashCorrection({
    @JsonKey(defaultValue: 0) required int accountLogId,
    @JsonKey(fromJson: CashCorrectionKind.fromValue) CashCorrectionKind? kind,
    @Default(0) num amount,
    @JsonKey(fromJson: parseDate) DateTime? createdAt,
    @JsonKey(fromJson: nonEmptyString) String? performedByName,
    int? studentId,
    @JsonKey(fromJson: nonEmptyString) String? studentName,
    @JsonKey(fromJson: nonEmptyString) String? reason,
    @JsonKey(fromJson: nonEmptyString) String? receiptCode,
    @JsonKey(fromJson: _original) CashEntry? original,
  }) = _CashCorrection;

  factory CashCorrection.fromJson(Map<String, dynamic> json) =>
      _$CashCorrectionFromJson(json);
}

CashEntry? _original(Object? value) {
  final json = jsonObject(value);
  return json == null ? null : CashEntry.fromJson(json);
}

/// An operation another line of the cash control points to: the one a cancellation undid, a charge
/// of a month that looks wrong. With its receipt.
@Freezed(toJson: false)
abstract class CashEntry with _$CashEntry {
  const factory CashEntry({
    @JsonKey(defaultValue: '') required String type,
    @Default(0) num amount,
    @JsonKey(fromJson: parseDate) DateTime? createdAt,
    @JsonKey(fromJson: nonEmptyString) String? cashierName,
    @JsonKey(fromJson: nonEmptyString) String? receiptCode,
  }) = _CashEntry;

  factory CashEntry.fromJson(Map<String, dynamic> json) =>
      _$CashEntryFromJson(json);
}

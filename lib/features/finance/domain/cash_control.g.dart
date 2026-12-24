// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_control.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashControlSummary _$CashControlSummaryFromJson(Map<String, dynamic> json) =>
    _CashControlSummary(
      totals: CashierTotals.fromJson(
        _readTotals(json, 'totals') as Map<String, dynamic>,
      ),
      cashiers:
          (objectList(json, 'cashiers') as List<dynamic>?)
              ?.map((e) => CashierTotals.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CashierTotals>[],
      openComplaints: (json['openComplaints'] as num?)?.toInt() ?? 0,
      smsProblems: (json['smsProblems'] as num?)?.toInt() ?? 0,
      suspiciousPhones: (json['suspiciousPhones'] as num?)?.toInt() ?? 0,
      chargeAnomalies: (json['chargeAnomalies'] as num?)?.toInt() ?? 0,
      attendingNotPaying: (json['attendingNotPaying'] as num?)?.toInt() ?? 0,
    );

_CashierTotals _$CashierTotalsFromJson(Map<String, dynamic> json) =>
    _CashierTotals(
      userId: (json['userId'] as num?)?.toInt(),
      name: nonEmptyString(json['name']),
      topUpCount: (json['topUpCount'] as num?)?.toInt() ?? 0,
      topUpCash: json['topUpCash'] as num? ?? 0,
      topUpNonCash: json['topUpNonCash'] as num? ?? 0,
      topUpUnknownMethod: json['topUpUnknownMethod'] as num? ?? 0,
      withdrawCount: (json['withdrawCount'] as num?)?.toInt() ?? 0,
      withdrawAmount: json['withdrawAmount'] as num? ?? 0,
      reversalCount: (json['reversalCount'] as num?)?.toInt() ?? 0,
      reversalAmount: json['reversalAmount'] as num? ?? 0,
      withoutReceiptCount: (json['withoutReceiptCount'] as num?)?.toInt() ?? 0,
      withoutReceiptCashAmount: json['withoutReceiptCashAmount'] as num? ?? 0,
      expenseCount: (json['expenseCount'] as num?)?.toInt() ?? 0,
      expenseAmount: json['expenseAmount'] as num? ?? 0,
    );

_CashOperation _$CashOperationFromJson(Map<String, dynamic> json) =>
    _CashOperation(
      accountLogId: (json['accountLogId'] as num?)?.toInt() ?? 0,
      receiptCode: nonEmptyString(json['receiptCode']),
      type: json['type'] as String? ?? '',
      amount: json['amount'] as num? ?? 0,
      paymentMethod: PaymentMethod.fromValue(json['paymentMethod']),
      createdAt: parseDate(json['createdAt']),
      cashierName: nonEmptyString(json['cashierName']),
      studentId: (json['studentId'] as num?)?.toInt(),
      studentName: nonEmptyString(json['studentName']),
      note: nonEmptyString(json['note']),
      isReversed: json['isReversed'] as bool? ?? false,
      receiptPrinted: json['receiptPrinted'] as bool? ?? false,
      clientNotified: json['clientNotified'] as bool?,
    );

_CashCorrection _$CashCorrectionFromJson(Map<String, dynamic> json) =>
    _CashCorrection(
      accountLogId: (json['accountLogId'] as num?)?.toInt() ?? 0,
      kind: CashCorrectionKind.fromValue(json['kind']),
      amount: json['amount'] as num? ?? 0,
      createdAt: parseDate(json['createdAt']),
      performedByName: nonEmptyString(json['performedByName']),
      studentId: (json['studentId'] as num?)?.toInt(),
      studentName: nonEmptyString(json['studentName']),
      reason: nonEmptyString(json['reason']),
      receiptCode: nonEmptyString(json['receiptCode']),
      original: _original(json['original']),
    );

_CashEntry _$CashEntryFromJson(Map<String, dynamic> json) => _CashEntry(
  type: json['type'] as String? ?? '',
  amount: json['amount'] as num? ?? 0,
  createdAt: parseDate(json['createdAt']),
  cashierName: nonEmptyString(json['cashierName']),
  receiptCode: nonEmptyString(json['receiptCode']),
);

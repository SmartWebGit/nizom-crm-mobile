// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_payment_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudentPaymentSummary _$StudentPaymentSummaryFromJson(
  Map<String, dynamic> json,
) => _StudentPaymentSummary(
  dueDate: parseDate(json['dueDate']),
  isOverdue: _readTotalsOverdue(json, 'isOverdue') as bool? ?? false,
  previousDebt: json['previousDebt'] as num? ?? 0,
  totalDue: json['totalDue'] as num? ?? 0,
  items:
      (objectList(json, 'items') as List<dynamic>?)
          ?.map((e) => StudentPaymentItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  previousDebtItems:
      (objectList(json, 'previousDebtItems') as List<dynamic>?)
          ?.map((e) => StudentPaymentItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

_StudentPaymentItem _$StudentPaymentItemFromJson(Map<String, dynamic> json) =>
    _StudentPaymentItem(
      groupName: json['groupName'] as String? ?? '',
      originalAmount: json['originalAmount'] as num? ?? 0,
      discountAmount: json['discountAmount'] as num? ?? 0,
      paidAmount: json['paidAmount'] as num? ?? 0,
      amount: json['amount'] as num?,
      balance: json['balance'] as num? ?? 0,
      groupId: (json['groupId'] as num?)?.toInt(),
      clusterGroupId: (json['clusterGroupId'] as num?)?.toInt(),
      isCluster: json['isCluster'] as bool? ?? false,
      dueDate: parseDate(json['dueDate']),
      isOverdue: json['isOverdue'] as bool? ?? false,
      periodStart: parseDate(json['periodStart']),
      periodEnd: parseDate(json['periodEnd']),
      year: (json['year'] as num?)?.toInt(),
      month: (json['month'] as num?)?.toInt(),
      cycleId: (json['cycleId'] as num?)?.toInt(),
      clusterCycleId: (json['clusterCycleId'] as num?)?.toInt(),
      canWriteOff: json['canWriteOff'] as bool? ?? false,
    );

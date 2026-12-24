// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_flow_totals.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashFlowTotals _$CashFlowTotalsFromJson(Map<String, dynamic> json) =>
    _CashFlowTotals(
      from: parseDate(json['from']),
      to: parseDate(json['to']),
      totalAmount: json['totalAmount'] as num? ?? 0,
      cashAmount: json['cashAmount'] as num? ?? 0,
      onlineAmount: json['onlineAmount'] as num? ?? 0,
      unknownMethodAmount: json['unknownMethodAmount'] as num? ?? 0,
      count: (json['count'] as num?)?.toInt() ?? 0,
      reversedAmount: json['reversedAmount'] as num? ?? 0,
      reversalCount: (json['reversalCount'] as num?)?.toInt() ?? 0,
      categoryBreakdown:
          (objectList(json, 'categoryBreakdown') as List<dynamic>?)
              ?.map((e) => CashFlowShare.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CashFlowShare>[],
      writtenOffAmount: json['writtenOffAmount'] as num? ?? 0,
      notice: nonEmptyString(json['notice']),
      salaryExcluded: json['salaryExcluded'] as bool? ?? false,
      expenseTitle: nonEmptyString(json['expenseTitle']),
    );

_CashFlowShare _$CashFlowShareFromJson(Map<String, dynamic> json) =>
    _CashFlowShare(
      categoryName: json['categoryName'] as String? ?? '',
      amount: json['amount'] as num? ?? 0,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_day.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashDay _$CashDayFromJson(Map<String, dynamic> json) => _CashDay(
  date: parseDate(json['date']),
  income: json['income'] as num? ?? 0,
  expense: json['expense'] as num? ?? 0,
  netBalance: json['netBalance'] as num?,
);

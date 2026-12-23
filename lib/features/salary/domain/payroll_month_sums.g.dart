// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_month_sums.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollMonthSums _$PayrollMonthSumsFromJson(Map<String, dynamic> json) =>
    _PayrollMonthSums(
      gross: json['totalGrossAmount'] as num? ?? 0,
      bonuses: json['totalBonusAmount'] as num? ?? 0,
      fines: json['totalFineAmount'] as num? ?? 0,
      advances: json['totalAdvanceDeduction'] as num? ?? 0,
      net: json['totalNetAmount'] as num? ?? 0,
      roundedNet: json['totalRoundedNetAmount'] as num?,
    );

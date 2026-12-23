// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_line.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollLine _$PayrollLineFromJson(Map<String, dynamic> json) => _PayrollLine(
  kind: _kind(json['kind']),
  key: nonEmptyString(json['key']),
  groupName: nonEmptyString(json['groupName']),
  periodFrom: parseDay(json['periodFrom']),
  periodTo: parseDay(json['periodTo']),
  quantity: json['quantity'] as num?,
  base: json['base'] as num?,
  rate: json['rate'] as num?,
  baseAmount: json['baseAmount'] as num?,
  fixedByWorkedDays: json['fixedByWorkedDays'] as bool? ?? false,
  amount: json['amount'] as num? ?? 0,
  calculatedAmount: json['calculatedAmount'] as num?,
  isCorrected: json['isCorrected'] as bool? ?? false,
  correctionId: (json['correctionId'] as num?)?.toInt(),
  correctionReason: nonEmptyString(json['correctionReason']),
  calculatedAmountAtCorrection: json['calculatedAmountAtCorrection'] as num?,
  calculationChanged: json['calculationChanged'] as bool? ?? false,
  missingFromCalculation: json['missingFromCalculation'] as bool? ?? false,
  sourceMonth: (json['sourceMonth'] as num?)?.toInt(),
  sourceYear: (json['sourceYear'] as num?)?.toInt(),
);

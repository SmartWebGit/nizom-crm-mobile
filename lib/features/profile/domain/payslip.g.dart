// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payslip.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayslipLine _$PayslipLineFromJson(Map<String, dynamic> json) => _PayslipLine(
  title: trimmedString(json['title']),
  amount: json['amount'] as num? ?? 0,
  details: nonEmptyString(json['details']),
  note: nonEmptyString(json['note']),
);

_Payslip _$PayslipFromJson(Map<String, dynamic> json) => _Payslip(
  recordId: (json['recordId'] as num?)?.toInt() ?? 0,
  month: (json['month'] as num?)?.toInt() ?? 1,
  year: (json['year'] as num?)?.toInt() ?? 2026,
  status: PayrollStatus.fromValue(json['status']),
  isFinal: json['isFinal'] as bool? ?? false,
  accruals:
      (objectList(json, 'accruals') as List<dynamic>?)
          ?.map((e) => PayslipLine.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  accrualsTotal: json['accrualsTotal'] as num? ?? 0,
  deductions:
      (objectList(json, 'deductions') as List<dynamic>?)
          ?.map((e) => PayslipLine.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  deductionsTotal: json['deductionsTotal'] as num? ?? 0,
  netAmount: json['netAmount'] as num? ?? 0,
  roundedNetAmount: json['roundedNetAmount'] as num?,
  fullName: nonEmptyString(json['fullName']),
  centerName: nonEmptyString(json['centerName']),
  approvedDate: parseDate(json['approvedDate']),
  paidDate: parseDate(json['paidDate']),
  plannedWorkDays: (json['plannedWorkDays'] as num?)?.toInt() ?? 0,
  workedDays: (json['workedDays'] as num?)?.toInt() ?? 0,
);

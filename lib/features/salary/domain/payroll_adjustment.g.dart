// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_adjustment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollAdjustment _$PayrollAdjustmentFromJson(Map<String, dynamic> json) =>
    _PayrollAdjustment(
      id: (json['id'] as num?)?.toInt() ?? 0,
      type: _type(json['type']),
      amount: json['amount'] as num? ?? 0,
      reason: nonEmptyString(json['reason']),
      createdBy: nonEmptyString(json['createdByUserName']),
      createdAt: parseDate(json['createdAt']),
      transactionId: (json['transactionId'] as num?)?.toInt(),
      sourcePeriod: nonEmptyString(json['sourcePeriod']),
      title: nonEmptyString(json['title']),
      canEdit: json['canEdit'] as bool? ?? false,
      canDelete: json['canDelete'] as bool? ?? false,
    );

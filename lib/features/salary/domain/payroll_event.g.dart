// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollEvent _$PayrollEventFromJson(Map<String, dynamic> json) =>
    _PayrollEvent(
      kind: _kind(json['kind']),
      adjustmentType: PayrollAdjustmentType.fromValue(json['adjustmentType']),
      amount: json['amount'] as num?,
      previousAmount: json['previousAmount'] as num?,
      reason: nonEmptyString(json['reason']),
      userName: nonEmptyString(json['userName']),
      at: parseDate(json['at']),
    );

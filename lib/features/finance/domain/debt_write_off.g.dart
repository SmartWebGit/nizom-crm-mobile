// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_write_off.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DebtWriteOff _$DebtWriteOffFromJson(Map<String, dynamic> json) =>
    _DebtWriteOff(
      id: (json['id'] as num?)?.toInt() ?? 0,
      studentId: (json['studentId'] as num?)?.toInt(),
      studentName: json['studentName'] as String? ?? '',
      groupId: (json['groupId'] as num?)?.toInt(),
      clusterGroupId: (json['clusterGroupId'] as num?)?.toInt(),
      groupName: nonEmptyString(json['groupName']),
      month: (json['month'] as num?)?.toInt(),
      year: (json['year'] as num?)?.toInt(),
      amount: json['amount'] as num? ?? 0,
      exactAmount: json['exactAmount'] as num?,
      reason: json['reason'] as String? ?? '',
      writtenOffAt: parseDate(json['writtenOffAt']),
      performedByName: nonEmptyString(json['performedByName']),
    );

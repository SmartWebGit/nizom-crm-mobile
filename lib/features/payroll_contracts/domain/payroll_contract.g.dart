// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_contract.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollContract _$PayrollContractFromJson(Map<String, dynamic> json) =>
    _PayrollContract(
      id: (json['id'] as num?)?.toInt() ?? 0,
      effectiveFrom: parseDate(json['effectiveFrom']),
      effectiveTo: parseDate(json['effectiveTo']),
      isCurrent: json['isCurrent'] as bool? ?? false,
      isLocked: json['isLocked'] as bool? ?? false,
      components: _readComponents(json['components']),
      description: json['description'] as String?,
    );

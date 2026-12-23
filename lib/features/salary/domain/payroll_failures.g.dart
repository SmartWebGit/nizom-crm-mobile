// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_failures.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollBulkResult _$PayrollBulkResultFromJson(Map<String, dynamic> json) =>
    _PayrollBulkResult(
      requested: (json['requested'] as num?)?.toInt() ?? 0,
      succeeded: (json['succeeded'] as num?)?.toInt() ?? 0,
      succeededNetAmount: json['succeededNetAmount'] as num? ?? 0,
      failures: json['items'] == null
          ? const <PayrollFailure>[]
          : _readFailures(json['items']),
    );

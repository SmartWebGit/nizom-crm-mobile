// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_column_spec.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReportColumnSpec _$ReportColumnSpecFromJson(Map<String, dynamic> json) =>
    _ReportColumnSpec(
      key: trimmedString(json['key']),
      title: trimmedString(json['title']),
      type: ReportValueType.parse(json['type']),
      byDefault: json['default'] as bool? ?? false,
      always: json['required'] as bool? ?? false,
      sortable: json['sortable'] as bool? ?? false,
    );

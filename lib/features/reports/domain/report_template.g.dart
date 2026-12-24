// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_template.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReportTemplate _$ReportTemplateFromJson(Map<String, dynamic> json) =>
    _ReportTemplate(
      id: (json['id'] as num).toInt(),
      name: trimmedString(json['name']),
      isShared: json['isShared'] as bool? ?? false,
      canEdit: json['canEdit'] as bool? ?? false,
      ownerName: nonEmptyString(json['ownerName']),
      periodPreset: ReportPeriodPreset.parse(json['periodPreset']),
      settings: _readSettings(json['settings']),
    );

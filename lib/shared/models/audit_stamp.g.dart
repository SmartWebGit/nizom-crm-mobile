// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_stamp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuditStamp _$AuditStampFromJson(Map<String, dynamic> json) => _AuditStamp(
  createdAt: parseDate(json['createdAt']),
  createdBy: _actorName(json['createdBy']),
  createdSource: json['createdBySource'] == null
      ? AuditSource.unknown
      : AuditSource.fromValue(json['createdBySource']),
  updatedAt: parseDate(json['updatedAt']),
  updatedBy: _actorName(json['updatedBy']),
  updatedSource: json['updatedBySource'] == null
      ? AuditSource.unknown
      : AuditSource.fromValue(json['updatedBySource']),
);

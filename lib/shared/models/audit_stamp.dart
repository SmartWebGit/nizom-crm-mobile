import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'audit_stamp.freezed.dart';
part 'audit_stamp.g.dart';

/// Why a person is missing from an audit stamp (`nizom-docs/api/audit.md`, "Блок audit в списках").
enum AuditSource {
  /// An employee did it; his name is in the stamp.
  user('User'),

  /// Nobody did: a night job, or an action without a login (a password reset by SMS).
  system('System'),

  /// Unknown: it happened before 2026-10-27, when authors were not recorded yet, or has no date.
  unknown('Unknown');

  const AuditSource(this.value);

  final String value;

  /// An unrecognised value is `unknown`, never an error.
  static AuditSource fromValue(Object? value) {
    for (final source in values) {
      if (source.value == value) return source;
    }
    return unknown;
  }
}

/// The `audit` block of a list row or a record: who created it and who changed it last, and when.
/// The same block comes with the journal, the groups, the students and many other lists.
///
/// Only the names are kept: the ids of the people are of no use on screen.
@Freezed(toJson: false)
abstract class AuditStamp with _$AuditStamp {
  const factory AuditStamp({
    /// Dushanbe wall-clock time; `null` when unknown.
    @JsonKey(fromJson: parseDate) DateTime? createdAt,
    @JsonKey(fromJson: _actorName) String? createdBy,
    @JsonKey(name: 'createdBySource', fromJson: AuditSource.fromValue)
    @Default(AuditSource.unknown)
    AuditSource createdSource,
    @JsonKey(fromJson: parseDate) DateTime? updatedAt,
    @JsonKey(fromJson: _actorName) String? updatedBy,
    @JsonKey(name: 'updatedBySource', fromJson: AuditSource.fromValue)
    @Default(AuditSource.unknown)
    AuditSource updatedSource,
  }) = _AuditStamp;

  factory AuditStamp.fromJson(Map<String, dynamic> json) =>
      _$AuditStampFromJson(json);

  /// `null` when [json] is not a block (the field is missing or `null`).
  static AuditStamp? tryParse(Object? json) =>
      json is Map<String, dynamic> ? AuditStamp.fromJson(json) : null;
}

/// `{ id, name }` of a person; only the name is kept.
String? _actorName(Object? actor) =>
    nonEmptyString(actor is Map<String, dynamic> ? actor['name'] : null);

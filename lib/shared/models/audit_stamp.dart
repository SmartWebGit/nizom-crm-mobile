import 'package:nizom_crm_mobile/core/utils/date.dart';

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
class AuditStamp {
  const AuditStamp({
    this.createdAt,
    this.createdBy,
    this.createdSource = AuditSource.unknown,
    this.updatedAt,
    this.updatedBy,
    this.updatedSource = AuditSource.unknown,
  });

  /// `null` when [json] is not a block (the field is missing or `null`).
  static AuditStamp? tryParse(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    return AuditStamp(
      createdAt: parseDate(json['createdAt']),
      createdBy: _name(json['createdBy']),
      createdSource: AuditSource.fromValue(json['createdBySource']),
      updatedAt: parseDate(json['updatedAt']),
      updatedBy: _name(json['updatedBy']),
      updatedSource: AuditSource.fromValue(json['updatedBySource']),
    );
  }

  /// Dushanbe wall-clock time; `null` when unknown.
  final DateTime? createdAt;
  final String? createdBy;
  final AuditSource createdSource;
  final DateTime? updatedAt;
  final String? updatedBy;
  final AuditSource updatedSource;

  static String? _name(Object? actor) {
    if (actor is! Map<String, dynamic>) return null;
    final name = actor['name'];
    return name is String && name.trim().isNotEmpty ? name.trim() : null;
  }
}

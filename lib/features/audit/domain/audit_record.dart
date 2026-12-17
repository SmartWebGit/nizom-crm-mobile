import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// What happened to a record (`action` of `api/audit.md`).
enum AuditActionKind {
  created('Created'),
  updated('Updated'),
  softDeleted('SoftDeleted'),
  deleted('Deleted'),
  restored('Restored');

  const AuditActionKind(this.key);

  /// The value the API sends and filters by.
  final String key;

  static AuditActionKind? parse(Object? value) {
    for (final kind in values) {
      if (kind.key == value) return kind;
    }
    return null;
  }
}

/// One field of a change: the value before and after (absent on create / delete).
class AuditChange {
  const AuditChange({
    required this.field,
    this.oldValue,
    this.newValue,
    this.hasOld = false,
    this.hasNew = false,
    this.oldText,
    this.newText,
  });

  factory AuditChange.fromJson(Map<String, dynamic> json) => AuditChange(
    field: trimmedString(json['field']),
    oldValue: json['old'],
    newValue: json['new'],
    hasOld: json.containsKey('old'),
    hasNew: json.containsKey('new'),
    oldText: nonEmptyString(json['oldText']),
    newText: nonEmptyString(json['newText']),
  );

  /// The column as in the database (`PhoneNumber`).
  final String field;

  /// A string, a number, a bool or `null` (`"***"` — hidden).
  final Object? oldValue;
  final Object? newValue;
  final bool hasOld;
  final bool hasNew;

  /// For a link (`GroupId`): the name it pointed to.
  final String? oldText;
  final String? newText;
}

/// One row of the change history: a record of a table and its changed fields.
class AuditRecord {
  const AuditRecord({
    required this.id,
    required this.entityType,
    required this.entityId,
    this.entityName,
    this.ownerType,
    this.ownerId,
    this.ownerName,
    this.action,
    this.changes = const [],
    this.occurredAt,
    this.userName,
    this.ipAddress,
  });

  factory AuditRecord.fromJson(Map<String, dynamic> json) {
    final owner = jsonObject(json['owner']);
    final changes = json['changes'];
    return AuditRecord(
      id: looseInt(json['id']) ?? 0,
      entityType: trimmedString(json['entityType']),
      entityId: json['entityId']?.toString() ?? '',
      entityName: nonEmptyString(json['entityName']),
      ownerType: nonEmptyString(owner?['type']),
      ownerId: looseInt(owner?['id']),
      ownerName: nonEmptyString(owner?['name']),
      action: AuditActionKind.parse(json['action']),
      occurredAt: parseDate(json['occurredAt']),
      userName: nonEmptyString(json['userName']),
      ipAddress: nonEmptyString(json['ipAddress']),
      changes: [
        if (changes is List)
          for (final change in changes)
            if (change is Map<String, dynamic>) AuditChange.fromJson(change),
      ],
    );
  }

  final int id;
  final String entityType;
  final String entityId;

  /// The record's name at the time; `null` for tables without one and rows before 28.10.2026.
  final String? entityName;

  /// Whose record it is when it has no card of its own (a parent — the student's).
  final String? ownerType;
  final int? ownerId;
  final String? ownerName;
  final AuditActionKind? action;
  final List<AuditChange> changes;

  /// When, who and from where: filled by the history of one record (`GET /Audit/{type}/{id}`),
  /// where each record stands alone; inside an action these are the action's own.
  final DateTime? occurredAt;

  /// `null` — the system (a night job) or an action without a sign-in.
  final String? userName;
  final String? ipAddress;
}

/// One action of an employee: several records saved together (`GET /api/Audit/actions`).
class AuditAction {
  const AuditAction({
    required this.id,
    required this.primary,
    this.occurredAt,
    this.userId,
    this.userName,
    this.centerName,
    this.ipAddress,
    this.records = const [],
    this.recordCount = 0,
    this.recordsTruncated = false,
  });

  factory AuditAction.fromJson(Map<String, dynamic> json) {
    final records = json['records'];
    final primary = jsonObject(json['primary']);
    return AuditAction(
      id: json['id']?.toString() ?? '',
      occurredAt: parseDate(json['occurredAt']),
      userId: looseInt(json['userId']),
      userName: nonEmptyString(json['userName']),
      centerName: nonEmptyString(json['centerName']),
      ipAddress: nonEmptyString(json['ipAddress']),
      primary: AuditRecord.fromJson(primary ?? const {}),
      records: [
        if (records is List)
          for (final record in records)
            if (record is Map<String, dynamic>) AuditRecord.fromJson(record),
      ],
      recordCount: looseInt(json['recordCount']) ?? 0,
      recordsTruncated: json['recordsTruncated'] == true,
    );
  }

  /// `correlationId`, `job:…` or `row:…`: the key of [GET /actions/{id}].
  final String id;
  final DateTime? occurredAt;

  /// `null` together with [userName]: the system or an action without a sign-in.
  final int? userId;
  final String? userName;
  final String? centerName;
  final String? ipAddress;

  /// The row's title.
  final AuditRecord primary;
  final List<AuditRecord> records;
  final int recordCount;
  final bool recordsTruncated;
}

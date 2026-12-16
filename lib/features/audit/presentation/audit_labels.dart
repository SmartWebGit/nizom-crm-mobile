import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_catalog.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_logs.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_record.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// The backend's mask for secrets (a password hash).
const _hidden = '***';
final _dateOnly = RegExp(r'^\d{4}-\d{2}-\d{2}$');
final _dateTime = RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}');
final _hasZone = RegExp(r'(Z|[+-]\d{2}:\d{2})$');

extension AuditActionKindLabel on AuditActionKind {
  String label(AppLocalizations l10n) => switch (this) {
    AuditActionKind.created => l10n.auditActionCreated,
    AuditActionKind.updated => l10n.auditActionUpdated,
    AuditActionKind.softDeleted => l10n.auditActionSoftDeleted,
    AuditActionKind.deleted => l10n.auditActionDeleted,
    AuditActionKind.restored => l10n.auditActionRestored,
  };

  AppTone get tone => switch (this) {
    AuditActionKind.created => AppTone.success,
    AuditActionKind.updated => AppTone.info,
    AuditActionKind.softDeleted || AuditActionKind.deleted => AppTone.error,
    AuditActionKind.restored => AppTone.warning,
  };
}

extension LoginResultLabel on LoginResult {
  String label(AppLocalizations l10n) => l10n.auditLoginResult(key);

  AppTone get tone => isOk
      ? AppTone.success
      : this == LoginResult.refreshTokenReused ||
            this == LoginResult.lockedNow ||
            this == LoginResult.pwdChangeLockedNow
      ? AppTone.error
      : AppTone.warning;
}

/// "Student", "Wallet operation"; an unknown table — as the API names it.
String auditEntityLabel(AppLocalizations l10n, String type) =>
    l10n.auditEntity(type);

/// "Phone"; an unknown field — as the API names it.
String auditFieldLabel(AppLocalizations l10n, String field) =>
    l10n.auditField(field);

/// "Ivanov Ivan"; `#58` when the name was not kept.
String auditRecordName(AuditRecord record) =>
    record.entityName ?? '#${record.entityId}';

/// "student Ivanov Ivan": whose record it is.
String? auditOwnerLabel(AppLocalizations l10n, AuditRecord record) {
  final type = record.ownerType;
  if (type == null) return null;
  final name = record.ownerName ?? '#${record.ownerId ?? ''}';
  return '${auditEntityLabel(l10n, type).toLowerCase()} $name';
}

/// The fields worth showing: no bookkeeping, no link to the owner on create and delete.
List<AuditChange> visibleAuditChanges(AuditRecord record) {
  final ownerKey = record.ownerType == null ? null : '${record.ownerType}Id';
  final createOrDelete =
      record.action == AuditActionKind.created ||
      record.action == AuditActionKind.deleted;
  return [
    for (final change in record.changes)
      if (!auditTechnicalFields.contains(change.field) &&
          !(createOrDelete && change.field == ownerKey))
        change,
  ];
}

/// One value as text: "—", yes / no, "hidden", dates in Dushanbe, enum values by their label, a
/// link by the name it pointed to.
String auditValueText(
  AppLocalizations l10n,
  String entityType,
  String field,
  Object? value, {
  String? linkName,
}) {
  if (linkName != null) return linkName;
  if (value == null) return '—';
  if (value is bool) return value ? l10n.auditValueYes : l10n.auditValueNo;
  if (value is num) return '$value';
  final text = value.toString();
  if (text == _hidden) return l10n.auditValueHidden;
  if (_dateOnly.hasMatch(text)) return formatDate(text);
  if (_dateTime.hasMatch(text)) {
    return formatDateTime(_hasZone.hasMatch(text) ? text : '${text}Z');
  }
  final enumName = auditFieldEnums['$entityType.$field'];
  if (enumName == null) return text;
  final key = '${enumName}_$text';
  final label = l10n.auditEnum(key);
  return label == key ? text : label;
}

/// "was → became" of one change; a file reads as "added", "removed" or "updated".
String auditChangeText(
  AppLocalizations l10n,
  String entityType,
  AuditChange change,
) {
  if (auditFileFields.contains(change.field)) {
    if (!change.hasOld || change.oldValue == null) return l10n.auditFileAdded;
    if (!change.hasNew || change.newValue == null) return l10n.auditFileRemoved;
    return l10n.auditFileUpdated;
  }
  String text(Object? value, String? link) =>
      auditValueText(l10n, entityType, change.field, value, linkName: link);
  final before = text(change.oldValue, change.oldText);
  final after = text(change.newValue, change.newText);
  if (!change.hasOld) return after;
  if (!change.hasNew) return before;
  return '$before → $after';
}

/// The name of an export: a fixed one by its key, a report as "Report (Excel / PDF)".
String auditExportLabel(AppLocalizations l10n, String type) {
  if (type == 'report-pdf-analytics') return l10n.auditExportAnalytics;
  if (type.startsWith('report-pdf-')) return l10n.auditExportReportPdf;
  if (type.startsWith('report-')) return l10n.auditExportReportExcel;
  return l10n.auditExportType(type.replaceAll('-', '_'));
}

/// "Chrome, Windows" from a user agent; `null` when nothing is recognised.
String? shortUserAgent(String? agent) {
  if (agent == null) return null;
  String? find(List<(String, String)> known) {
    for (final (needle, name) in known) {
      if (agent.contains(needle)) return name;
    }
    return null;
  }

  final browser = find(const [
    ('Edg/', 'Edge'),
    ('OPR/', 'Opera'),
    ('YaBrowser', 'Yandex'),
    ('Chrome/', 'Chrome'),
    ('Firefox/', 'Firefox'),
    ('Safari/', 'Safari'),
    ('Dart/', 'Nizom'),
    ('okhttp', 'Android'),
  ]);
  final system = find(const [
    ('Windows', 'Windows'),
    ('Android', 'Android'),
    ('iPhone', 'iOS'),
    ('iPad', 'iOS'),
    ('Mac OS', 'macOS'),
    ('Linux', 'Linux'),
  ]);
  final parts = {?browser, ?system};
  return parts.isEmpty ? null : parts.join(', ');
}

import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';

/// The words for an [AuditStamp], in the app's language.
extension AuditStampLabel on AuditStamp {
  /// `Changed: Ali Karimov, 27.10.2026 15:25`. Without a person it says `system` for the system
  /// and gives just the date for an old row (nobody was recorded before 2026-10-27). `null` when
  /// the stamp knows neither a person nor a date: there is nothing to say.
  String? updatedLabel(AppLocalizations l10n) {
    final who =
        updatedBy ??
        (updatedSource == AuditSource.system ? l10n.auditSystem : null);
    final at = updatedAt;
    final parts = [who, if (at != null) formatDateTime(at)].whereType<String>();
    if (parts.isEmpty) return null;
    return l10n.auditUpdated(parts.join(', '));
  }
}

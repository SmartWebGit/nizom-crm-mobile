import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_record.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One action of the history: what (the main record), who and when, the first changed fields.
class AuditActionRow extends StatelessWidget {
  const AuditActionRow({
    super.key,
    required this.action,
    this.showBranch = false,
    this.onTap,
  });

  final AuditAction action;
  final bool showBranch;
  final VoidCallback? onTap;

  static const _shownFields = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = action.primary;
    final kind = primary.action;
    final changes = visibleAuditChanges(primary);
    final branch = action.centerName;
    return AppTile(
      title:
          '${auditEntityLabel(l10n, primary.entityType)} · '
          '${auditRecordName(primary)}',
      titleMaxLines: 2,
      subtitle: [
        [
          action.userName ?? l10n.auditSystemName,
          formatDateTime(action.occurredAt),
          if (showBranch && branch != null) branch,
        ].join(' · '),
        ?auditOwnerLabel(l10n, primary),
        for (final change in changes.take(_shownFields))
          '${auditFieldLabel(l10n, change.field)}: '
              '${auditChangeText(l10n, primary.entityType, change)}',
        if (changes.length > _shownFields)
          l10n.auditMoreChanges(changes.length - _shownFields),
      ].join('\n'),
      subtitleMaxLines: 6,
      bottom: kind == null
          ? null
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(label: kind.label(l10n), tone: kind.tone),
            ),
      onTap: onTap,
    );
  }
}

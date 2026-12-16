import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_record.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One record of an action: what it is, whose, and every field that changed.
class AuditRecordView extends StatelessWidget {
  const AuditRecordView({super.key, required this.record});

  final AuditRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final kind = record.action;
    final owner = auditOwnerLabel(l10n, record);
    final changes = visibleAuditChanges(record);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${auditEntityLabel(l10n, record.entityType)} · '
            '${auditRecordName(record)}',
            style: theme.textTheme.titleSmall,
          ),
          if (owner != null)
            Text(
              l10n.auditOwner(owner),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (kind != null) ...[
            const SizedBox(height: AppSpacing.s1h),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(label: kind.label(l10n), tone: kind.tone),
            ),
          ],
          const SizedBox(height: AppSpacing.s2),
          if (changes.isEmpty)
            Text(l10n.auditNoFields, style: theme.textTheme.bodySmall)
          else
            for (final change in changes) ...[
              InfoItem(
                label: auditFieldLabel(l10n, change.field),
                value: auditChangeText(l10n, record.entityType, change),
              ),
              const SizedBox(height: AppSpacing.s1h),
            ],
        ],
      ),
    );
  }
}

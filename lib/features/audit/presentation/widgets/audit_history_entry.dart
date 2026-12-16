import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_record.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One entry of a record's history: when and who, what happened to it and every field that changed.
class AuditHistoryEntry extends StatelessWidget {
  const AuditHistoryEntry({super.key, required this.record});

  final AuditRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final kind = record.action;
    final changes = visibleAuditChanges(record);
    final ip = record.ipAddress;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  formatDateTime(record.occurredAt),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (kind != null)
                StatusBadge(label: kind.label(l10n), tone: kind.tone),
            ],
          ),
          Text(
            [record.userName ?? l10n.auditSystemName, ?ip].join(' · '),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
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

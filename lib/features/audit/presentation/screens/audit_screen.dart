import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_catalog.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_record.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_labels.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/providers/audit_providers.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_action_row.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_action_sheet.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_journal_scaffold.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

const _skeletonAction = AuditAction(
  id: '',
  userName: 'Manager Name',
  primary: AuditRecord(
    id: 0,
    entityType: 'Student',
    entityId: '1',
    entityName: 'Student Full Name',
    action: AuditActionKind.updated,
    changes: [AuditChange(field: 'PhoneNumber', hasOld: true, hasNew: true)],
  ),
);

/// "Change history": who added, changed or deleted what, one action per row; a row opens every
/// record and field of it.
class AuditScreen extends ConsumerWidget {
  const AuditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(auditActionFilterProvider);
    final notifier = ref.read(auditActionFilterProvider.notifier);
    final showBranch =
        ref.watch(currentRoleProvider) == Role.superAdmin &&
        ref.watch(centerIdFilterProvider) == null;
    return AuditJournalScaffold(
      title: l10n.auditTitle,
      hint: l10n.auditHint,
      period: filter.period,
      onPeriod: notifier.setPeriod,
      filters: [
        if (ref.watch(auditActionUserProvider) case final user?)
          FilterOptionChip<int>(
            title: l10n.auditFilterUser,
            value: user.value,
            options: [FilterOption(value: user.value, label: user.label)],
            onChanged: (_) =>
                ref.read(auditActionUserProvider.notifier).clear(),
          ),
        FilterOptionChip<AuditActionKind>(
          title: l10n.auditFilterAction,
          value: filter.value,
          options: [
            for (final kind in AuditActionKind.values)
              FilterOption(value: kind, label: kind.label(l10n)),
          ],
          onChanged: notifier.setValue,
        ),
        FilterOptionChip<String>(
          title: l10n.auditFilterEntity,
          value: ref.watch(auditEntityFilterProvider).value,
          options: [
            for (final type in auditFilterEntityTypes)
              FilterOption(value: type, label: auditEntityLabel(l10n, type)),
          ],
          onChanged: ref.read(auditEntityFilterProvider.notifier).setValue,
        ),
      ],
      list: PagedListView<AuditAction>(
        value: ref.watch(auditActionsProvider),
        padding: const EdgeInsets.all(AppSpacing.screenH),
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.auditEmpty,
        placeholder: _skeletonAction,
        onRefresh: () => ref.refresh(auditActionsProvider.future),
        onLoadMore: () => ref.read(auditActionsProvider.notifier).loadMore(),
        itemBuilder: (context, action) => AuditActionRow(
          action: action,
          showBranch: showBranch,
          onTap: () => AuditActionSheet.show(context, action),
        ),
      ),
    );
  }
}

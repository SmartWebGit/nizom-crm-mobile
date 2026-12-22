import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_add_subject_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// "Subject menu" of a cluster: a row per subject; the staff remove one that no subgroup studies
/// yet (a lock says why the others stay) and add one from the catalog or by a new name.
class ClusterSubjectsBlock extends ConsumerWidget {
  const ClusterSubjectsBlock({super.key, required this.cluster});

  final Cluster cluster;

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    ClusterSubject subject,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (ref.read(isReadOnlyProvider)) {
      messenger.showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.clustersSubjectRemoveConfirm,
      message: l10n.clustersSubjectRemoveMessage(subject.subjectName),
      confirmLabel: l10n.clustersSubjectRemove,
      danger: true,
    );
    if (!confirmed) return;
    try {
      await ref
          .read(clusterActionsProvider)
          .removeSubject(cluster.id, subject.subjectId);
      messenger.showSuccess(
        l10n.clustersSubjectRemoved,
        event: ToastEvent.removed,
      );
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(
          l10n,
          error,
          fallback: l10n.clustersSubjectRemoveError,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final mayEdit = can(ref.watch(currentRoleProvider), AppAction.clustersEdit);
    final isReadOnly = ref.watch(isReadOnlyProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.clustersSubjectsTitle),
        const SizedBox(height: AppSpacing.s1),
        Text(
          l10n.clustersSubjectsHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        if (cluster.subjects.isEmpty)
          EmptyState(message: l10n.clustersNoSubjects),
        for (final (index, subject) in cluster.subjects.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.s1h),
          AppTile(
            title: subject.subjectName,
            subtitle: subject.hasGroup ? l10n.clustersSubjectLocked : null,
            showChevron: false,
            trailing: !mayEdit
                ? null
                : subject.hasGroup
                ? Icon(
                    LucideIcons.lock,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  )
                : AppIconButton(
                    icon: LucideIcons.trash2,
                    variant: AppIconButtonVariant.secondary,
                    tooltip: l10n.clustersSubjectRemove,
                    onPressed: () => _remove(context, ref, subject),
                  ),
          ),
        ],
        if (mayEdit) ...[
          const SizedBox(height: AppSpacing.s3),
          AppButton(
            label: l10n.clustersSubjectAdd,
            icon: LucideIcons.plus,
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            locked: isReadOnly,
            onPressed: () => ClusterAddSubjectSheet.show(context, cluster),
          ),
        ],
      ],
    );
  }
}

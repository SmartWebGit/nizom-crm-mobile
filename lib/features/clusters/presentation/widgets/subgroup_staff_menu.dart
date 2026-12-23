import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_subgroup.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_edit_sheet.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_lessons_sheet.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_schedule_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_activate_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

enum _SubgroupAction { renew, open, edit, schedule, lessons, activate, delete }

/// What the staff do with one subgroup of a cluster group, from a tap on its row: open it as a
/// group (with its journal), edit the name, classroom and mentors, change the schedule, see who
/// taught, activate one that never started, delete it. One whose lessons have run out starts with
/// the way to give it new ones. While the subscription is paused only what reads is there.
abstract final class SubgroupStaffMenu {
  static Future<void> open(
    BuildContext context,
    WidgetRef ref, {
    required int cohortId,
    required ClusterSubgroup subgroup,
  }) async {
    final l10n = context.l10n;
    final readOnly = ref.read(isReadOnlyProvider);
    final action = await showAppMenu<_SubgroupAction>(
      context,
      items: [
        if (!readOnly && subgroup.blockOver)
          AppMenuItem(
            value: _SubgroupAction.renew,
            label: subgroup.byDates
                ? l10n.clustersPickNewDates
                : l10n.clustersExtendTerm,
            icon: LucideIcons.calendarPlus,
          ),
        if (!subgroup.notActivated)
          AppMenuItem(
            value: _SubgroupAction.open,
            label: l10n.clustersSubgroupOpen,
            icon: LucideIcons.bookOpen,
          ),
        if (!readOnly) ...[
          AppMenuItem(
            value: _SubgroupAction.edit,
            label: l10n.clustersSubgroupEdit,
            icon: LucideIcons.pencil,
          ),
          AppMenuItem(
            value: _SubgroupAction.schedule,
            label: l10n.groupSchedule,
            icon: LucideIcons.calendarDays,
          ),
        ],
        if (!subgroup.notActivated)
          AppMenuItem(
            value: _SubgroupAction.lessons,
            label: l10n.clustersWhoTaught,
            icon: LucideIcons.history,
          ),
        if (!readOnly) ...[
          if (subgroup.notActivated)
            AppMenuItem(
              value: _SubgroupAction.activate,
              label: l10n.clustersSubgroupActivate,
              icon: LucideIcons.play,
            ),
          AppMenuItem(
            value: _SubgroupAction.delete,
            label: l10n.clustersSubgroupDelete,
            icon: LucideIcons.trash2,
            danger: true,
          ),
        ],
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _SubgroupAction.open:
        await context.push('${AppRoutes.groups}/${subgroup.groupId}');
      case _SubgroupAction.edit:
        await SubgroupEditSheet.show(
          context,
          cohortId: cohortId,
          subgroup: subgroup,
        );
      case _SubgroupAction.renew || _SubgroupAction.schedule:
        await SubgroupScheduleSheet.show(
          context,
          cohortId: cohortId,
          subgroupId: subgroup.groupId,
          name: subgroup.subject,
        );
      case _SubgroupAction.lessons:
        await SubgroupLessonsSheet.show(
          context,
          cohortId: cohortId,
          subgroupId: subgroup.groupId,
        );
      case _SubgroupAction.activate:
        await _activate(context, ref, cohortId, subgroup);
      case _SubgroupAction.delete:
        await _delete(context, ref, cohortId, subgroup);
    }
  }

  /// The group activation sheet: it asks how the first period is paid when payments count from an
  /// earlier day and says when the month's payment waits for the night job.
  static Future<void> _activate(
    BuildContext context,
    WidgetRef ref,
    int cohortId,
    ClusterSubgroup subgroup,
  ) {
    final actions = ref.read(cohortActionsProvider);
    return GroupActivateSheet.showSubgroup(
      context,
      groupId: subgroup.groupId,
      title: subgroup.subject,
      onActivated: () => actions.subgroupActivated(cohortId),
    );
  }

  static Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    int cohortId,
    ClusterSubgroup subgroup,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.clustersSubgroupDeleteConfirm,
      message: l10n.clustersSubgroupDeleteMessage(subgroup.subject),
      confirmLabel: l10n.clustersSubgroupDelete,
      danger: true,
    );
    if (!confirmed) return;
    try {
      await ref
          .read(cohortActionsProvider)
          .deleteSubgroup(cohortId, subgroup.groupId);
      messenger.showSuccess(
        l10n.clustersSubgroupDeleted,
        event: ToastEvent.removed,
      );
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(
          l10n,
          error,
          fallback: l10n.clustersSubgroupDeleteError,
        ),
      );
    }
  }
}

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
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_edit_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';

enum _CohortAction { edit, activate, delete }

/// The "⋯" of a cluster group for the staff: edit, launch (while it is not launched) and delete;
/// not while the branch's subscription is paused (then the button says why).
class CohortMoreButton extends ConsumerWidget {
  const CohortMoreButton({super.key, required this.cohort});

  final ClusterGroup cohort;

  /// Cluster groups waiting for the server: the menu stays shut meanwhile.
  static final _busy = <int>{};

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    if (_busy.contains(cohort.id)) return;
    final l10n = context.l10n;
    if (ref.read(isReadOnlyProvider)) {
      ScaffoldMessenger.of(context)
          .showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    final role = ref.read(currentRoleProvider);
    final action = await showAppMenu<_CohortAction>(
      context,
      items: [
        if (can(role, AppAction.clusterGroupsEdit))
          AppMenuItem(
            value: _CohortAction.edit,
            label: l10n.clustersCohortEdit,
            icon: LucideIcons.pencil,
          ),
        if (!cohort.started && can(role, AppAction.clusterGroupsActivate))
          AppMenuItem(
            value: _CohortAction.activate,
            label: l10n.clustersCohortActivate,
            icon: LucideIcons.play,
          ),
        if (can(role, AppAction.clusterGroupsDelete))
          AppMenuItem(
            value: _CohortAction.delete,
            label: l10n.clustersCohortDelete,
            icon: LucideIcons.trash2,
            danger: true,
          ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _CohortAction.edit:
        await CohortEditSheet.show(context, cohort);
      case _CohortAction.activate:
        await _activate(context, ref);
      case _CohortAction.delete:
        await _delete(context, ref);
    }
  }

  Future<void> _activate(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.clustersCohortActivateTitle,
      message: l10n.clustersCohortActivateMessage,
      confirmLabel: l10n.clustersCohortActivate,
    );
    if (!confirmed || !_busy.add(cohort.id)) return;
    try {
      final message = await ref.read(cohortActionsProvider).activate(cohort.id);
      messenger.showSuccess(message ?? l10n.clustersCohortActivated);
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(
          l10n,
          error,
          fallback: l10n.clustersCohortActivateError,
        ),
      );
    } finally {
      _busy.remove(cohort.id);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.clustersCohortDeleteConfirm,
      message: l10n.clustersCohortDeleteMessage(cohort.name),
      confirmLabel: l10n.clustersCohortDelete,
      danger: true,
    );
    if (!confirmed || !_busy.add(cohort.id)) return;
    try {
      await ref.read(cohortActionsProvider).delete(cohort.id);
      messenger.showSuccess(l10n.clustersCohortDeleted);
      if (navigator.canPop()) navigator.pop();
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(
          l10n,
          error,
          fallback: l10n.clustersCohortDeleteError,
        ),
      );
    } finally {
      _busy.remove(cohort.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.screenH),
      child: Builder(
        // The menu hangs from the button itself, so it needs the button's own context.
        builder: (buttonContext) => AppIconButton(
          icon: LucideIcons.ellipsis,
          tooltip: context.l10n.clustersCohortMore,
          onPressed: () => _open(buttonContext, ref),
        ),
      ),
    );
  }
}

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
import 'package:nizom_crm_mobile/features/audit/presentation/audit_history_menu_item.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_sheet.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_form_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

enum _ClusterAction { edit, delete, history }

/// The "⋯" of a cluster's card: edit and delete, each for those who may, and not while the
/// branch's subscription is paused (then the button says why).
class ClusterMoreButton extends ConsumerWidget {
  const ClusterMoreButton({super.key, required this.cluster});

  final Cluster cluster;

  /// Whether the signed-in person gets the button at all.
  static bool visibleFor(WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);
    return can(role, AppAction.clustersEdit) ||
        can(role, AppAction.clustersDelete);
  }

  /// Clusters being deleted: the menu stays shut until the server answers.
  static final _deleting = <int>{};

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    if (_deleting.contains(cluster.id)) return;
    final l10n = context.l10n;
    final role = ref.read(currentRoleProvider);
    final readOnly = ref.read(isReadOnlyProvider);
    final history = canViewAuditHistory(role);
    // A paused subscription shuts every change, but the history is only read.
    if (readOnly && !history) {
      ScaffoldMessenger.of(context)
          .showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    final action = await showAppMenu<_ClusterAction>(
      context,
      items: [
        if (!readOnly && can(role, AppAction.clustersEdit))
          AppMenuItem(
            value: _ClusterAction.edit,
            label: l10n.clustersEditAction,
            icon: LucideIcons.pencil,
          ),
        if (history) auditHistoryMenuItem(l10n, _ClusterAction.history),
        if (!readOnly && can(role, AppAction.clustersDelete))
          AppMenuItem(
            value: _ClusterAction.delete,
            label: l10n.clustersDeleteAction,
            icon: LucideIcons.trash2,
            danger: true,
          ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _ClusterAction.history:
        await AuditHistorySheet.show(
          context,
          entityType: 'Cluster',
          entityId: cluster.id,
          title: cluster.name,
        );
      case _ClusterAction.edit:
        await ClusterFormSheet.edit(context, cluster);
      case _ClusterAction.delete:
        await _delete(context, ref);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.clustersDeleteConfirm,
      message: l10n.clustersDeleteMessage(cluster.name),
      confirmLabel: l10n.clustersDeleteAction,
      danger: true,
    );
    if (!confirmed || !context.mounted || !_deleting.add(cluster.id)) return;
    try {
      await ref.read(clusterActionsProvider).delete(cluster.id);
      messenger.showSuccess(l10n.clustersDeleted, event: ToastEvent.removed);
      if (navigator.canPop()) navigator.pop();
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.clustersDeleteError),
      );
    } finally {
      _deleting.remove(cluster.id);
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
          tooltip: context.l10n.clustersMoreActions,
          onPressed: () => _open(buttonContext, ref),
        ),
      ),
    );
  }
}

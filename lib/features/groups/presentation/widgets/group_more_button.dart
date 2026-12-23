import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_history_menu_item.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_form.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_actions.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_activate_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_billing_start_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_mentors_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_term_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/update_profile_picture_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// One step of a group's life, from the "⋯" on the group.
enum GroupLifeAction {
  activate,
  extend,
  complete,
  reactivate,
  billingStart,
  mentors,
  image,
  delete,
  history,
}

/// The steps [role] may take on [group] now (`group-activation.md`): a group not yet started is
/// started; a running one is extended or finished; a finished one is brought back. The payment
/// start date is for a group that has not finished; deleting is always offered to those who may.
List<GroupLifeAction> groupLifeActions(Role? role, Group group) {
  final status = group.status;
  final completed = status == GroupStatus.completed;
  return [
    if (can(role, AppAction.groupsEdit)) ...[
      if (!completed && !group.started) GroupLifeAction.activate,
      if (status == GroupStatus.active && group.started) ...[
        GroupLifeAction.extend,
        GroupLifeAction.complete,
      ],
      if (completed) GroupLifeAction.reactivate,
    ],
    if (!completed && can(role, AppAction.groupsBillingStart))
      GroupLifeAction.billingStart,
    if (can(role, AppAction.groupsEdit)) ...[
      GroupLifeAction.mentors,
      if (GroupForm.of(group) != null) GroupLifeAction.image,
    ],
    if (can(role, AppAction.groupsDelete)) GroupLifeAction.delete,
  ];
}

/// "⋯" on the group for the branch's staff: start, extend, finish, bring back, the payment start
/// date, the extra mentors, the picture and deleting. Not while the branch's subscription is paused (then the button says why).
class GroupMoreButton extends ConsumerWidget {
  const GroupMoreButton({super.key, required this.group});

  final Group group;

  AppMenuItem<GroupLifeAction> _item(
    BuildContext context,
    GroupLifeAction action,
  ) {
    final l10n = context.l10n;
    return switch (action) {
      GroupLifeAction.activate => AppMenuItem(
        value: action,
        label: l10n.groupActivateAction,
        icon: LucideIcons.play,
      ),
      GroupLifeAction.extend => AppMenuItem(
        value: action,
        label: l10n.groupExtendAction,
        icon: LucideIcons.calendarPlus,
      ),
      GroupLifeAction.complete => AppMenuItem(
        value: action,
        label: l10n.groupCompleteAction,
        icon: LucideIcons.flag,
      ),
      GroupLifeAction.reactivate => AppMenuItem(
        value: action,
        label: l10n.groupReactivateAction,
        icon: LucideIcons.rotateCcw,
      ),
      GroupLifeAction.billingStart => AppMenuItem(
        value: action,
        label: l10n.groupBillingStartAction,
        icon: LucideIcons.calendarClock,
      ),
      GroupLifeAction.mentors => AppMenuItem(
        value: action,
        label: l10n.groupMentorsAction,
        icon: LucideIcons.usersRound,
      ),
      GroupLifeAction.image => AppMenuItem(
        value: action,
        label: l10n.groupImageAction,
        icon: LucideIcons.image,
      ),
      GroupLifeAction.delete => AppMenuItem(
        value: action,
        label: l10n.groupDeleteAction,
        icon: LucideIcons.trash2,
        danger: true,
      ),
      GroupLifeAction.history => auditHistoryMenuItem(l10n, action),
    };
  }

  /// Groups with a finish or a delete on its way: the menu stays shut until it answers, so a
  /// second request cannot follow the first.
  static final _busy = <int>{};

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    if (_busy.contains(group.id)) return;
    final role = ref.read(currentRoleProvider);
    final history = canViewAuditHistory(role);
    // A paused subscription shuts every change, but the history is only read.
    if (ref.read(isReadOnlyProvider) && !history) {
      ScaffoldMessenger.of(context)
          .showWarning(context.l10n.subscriptionReadOnlyBanner);
      return;
    }
    final actions = ref.read(isReadOnlyProvider)
        ? <GroupLifeAction>[]
        : groupLifeActions(role, group);
    final action = await showAppMenu<GroupLifeAction>(
      context,
      items: [
        for (final action in actions)
          if (action != GroupLifeAction.delete) _item(context, action),
        if (history) _item(context, GroupLifeAction.history),
        if (actions.contains(GroupLifeAction.delete))
          _item(context, GroupLifeAction.delete),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case GroupLifeAction.history:
        await AuditHistorySheet.show(
          context,
          entityType: 'Group',
          entityId: group.id,
          title: group.name,
        );
      case GroupLifeAction.activate:
        await GroupActivateSheet.show(
          context,
          group,
          onEditBillingStart: actions.contains(GroupLifeAction.billingStart)
              ? () => GroupBillingStartSheet.show(context, group)
              : null,
        );
      case GroupLifeAction.extend:
        await GroupTermSheet.show(context, group, GroupTermAction.extend);
      case GroupLifeAction.reactivate:
        await GroupTermSheet.show(context, group, GroupTermAction.reactivate);
      case GroupLifeAction.billingStart:
        await GroupBillingStartSheet.show(context, group);
      case GroupLifeAction.mentors:
        await GroupMentorsSheet.show(context, group);
      case GroupLifeAction.image:
        await _changeImage(context, ref);
      case GroupLifeAction.complete:
        await _complete(context, ref);
      case GroupLifeAction.delete:
        await _delete(context, ref);
    }
  }

  Future<void> _changeImage(BuildContext context, WidgetRef ref) async {
    final form = GroupForm.of(group);
    if (form == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.l10n.groupImageSaved;
    final actions = ref.read(groupActionsProvider);
    final updated = await UpdateProfilePictureSheet.show(
      context,
      title: context.l10n.groupImageAction,
      currentImageUrl: group.imageUrl,
      userName: group.name,
      upload: (bytes, fileName) =>
          actions.updateImage(group.id, form, bytes, fileName),
    );
    if (updated) messenger.showSuccess(saved);
  }

  Future<void> _complete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.groupCompleteConfirm,
      message: l10n.groupCompleteMessage,
      confirmLabel: l10n.groupCompleteAction,
      danger: true,
    );
    if (!confirmed || !_busy.add(group.id)) return;
    try {
      await ref.read(groupActionsProvider).complete(group.id);
      messenger.showSuccess(l10n.groupCompleted);
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.groupCompleteError),
      );
    } finally {
      _busy.remove(group.id);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.groupDeleteConfirm,
      message: l10n.groupDeleteMessage(group.name),
      confirmLabel: l10n.groupDeleteAction,
      danger: true,
    );
    if (!confirmed || !_busy.add(group.id)) return;
    try {
      await ref.read(groupActionsProvider).delete(group.id);
      messenger.showSuccess(l10n.groupDeleted, event: ToastEvent.removed);
      if (navigator.canPop()) navigator.pop();
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.groupDeleteError),
      );
    } finally {
      _busy.remove(group.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);
    if (groupLifeActions(role, group).isEmpty) return const SizedBox.shrink();
    return Builder(
      // The menu hangs from the button itself, so it needs the button's own context.
      builder: (buttonContext) => AppIconButton(
        icon: LucideIcons.ellipsis,
        tooltip: context.l10n.groupMoreActions,
        onPressed: () => _open(buttonContext, ref),
      ),
    );
  }
}

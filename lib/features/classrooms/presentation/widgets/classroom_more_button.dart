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
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/providers/classroom_actions.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/widgets/classroom_form_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

enum _ClassroomAction { edit, delete, history }

/// The "⋯" of a classroom's card: edit and delete, for those who may, and not while the branch's
/// subscription is paused (then the button says why). A room with active schedule rows is not
/// deleted: the server says so and the toast repeats it.
class ClassroomMoreButton extends ConsumerWidget {
  const ClassroomMoreButton({super.key, required this.classroom});

  final Classroom classroom;

  /// Whether the signed-in person gets the button at all.
  static bool visibleFor(WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);
    return can(role, AppAction.classroomsEdit) ||
        can(role, AppAction.classroomsDelete);
  }

  /// Classrooms being deleted: the menu stays shut until the server answers.
  static final _deleting = <int>{};

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    if (_deleting.contains(classroom.id)) return;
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
    final action = await showAppMenu<_ClassroomAction>(
      context,
      items: [
        if (!readOnly && can(role, AppAction.classroomsEdit))
          AppMenuItem(
            value: _ClassroomAction.edit,
            label: l10n.classroomsEditTitle,
            icon: LucideIcons.pencil,
          ),
        if (history) auditHistoryMenuItem(l10n, _ClassroomAction.history),
        if (!readOnly && can(role, AppAction.classroomsDelete))
          AppMenuItem(
            value: _ClassroomAction.delete,
            label: l10n.classroomsDeleteAction,
            icon: LucideIcons.trash2,
            danger: true,
          ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _ClassroomAction.history:
        await AuditHistorySheet.show(
          context,
          entityType: 'Classroom',
          entityId: classroom.id,
          title: classroom.name,
        );
      case _ClassroomAction.edit:
        await ClassroomFormSheet.edit(context, classroom);
      case _ClassroomAction.delete:
        await _delete(context, ref);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.classroomsDeleteConfirm,
      message: l10n.classroomsDeleteMessage(classroom.name),
      confirmLabel: l10n.classroomsDeleteAction,
      danger: true,
    );
    if (!confirmed || !context.mounted || !_deleting.add(classroom.id)) return;
    try {
      await ref.read(classroomActionsProvider).delete(classroom.id);
      messenger.showSuccess(l10n.classroomsDeleted, event: ToastEvent.removed);
      if (navigator.canPop()) navigator.pop();
    } on Object catch (error) {
      // The server says why in its own words (the room still has lessons).
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.classroomsDeleteError),
      );
    } finally {
      _deleting.remove(classroom.id);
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
          tooltip: context.l10n.classroomsMoreActions,
          onPressed: () => _open(buttonContext, ref),
        ),
      ),
    );
  }
}

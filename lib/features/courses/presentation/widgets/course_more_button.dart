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
import 'package:nizom_crm_mobile/features/courses/domain/course.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_actions.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/widgets/course_form_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

enum _CourseAction { edit, delete, history }

/// The "⋯" of a course's card: edit and delete, for those who may, and not while the branch's
/// subscription is paused (then the button says why). A course with groups is not deleted: the
/// server says so and the toast repeats it.
class CourseMoreButton extends ConsumerWidget {
  const CourseMoreButton({super.key, required this.course});

  final Course course;

  /// Whether the signed-in person gets the button at all.
  static bool visibleFor(WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);
    return can(role, AppAction.coursesEdit) ||
        can(role, AppAction.coursesDelete);
  }

  /// Courses being deleted: the menu stays shut until the server answers.
  static final _deleting = <int>{};

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    if (_deleting.contains(course.id)) return;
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
    final action = await showAppMenu<_CourseAction>(
      context,
      items: [
        if (!readOnly && can(role, AppAction.coursesEdit))
          AppMenuItem(
            value: _CourseAction.edit,
            label: l10n.coursesEditTitle,
            icon: LucideIcons.pencil,
          ),
        if (history) auditHistoryMenuItem(l10n, _CourseAction.history),
        if (!readOnly && can(role, AppAction.coursesDelete))
          AppMenuItem(
            value: _CourseAction.delete,
            label: l10n.coursesDeleteAction,
            icon: LucideIcons.trash2,
            danger: true,
          ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _CourseAction.history:
        await AuditHistorySheet.show(
          context,
          entityType: 'Course',
          entityId: course.id,
          title: course.name,
        );
      case _CourseAction.edit:
        await CourseFormSheet.edit(context, course);
      case _CourseAction.delete:
        await _delete(context, ref);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.coursesDeleteConfirm,
      message: l10n.coursesDeleteMessage(course.name),
      confirmLabel: l10n.coursesDeleteAction,
      danger: true,
    );
    if (!confirmed || !context.mounted || !_deleting.add(course.id)) return;
    try {
      await ref.read(courseActionsProvider).delete(course.id);
      messenger.showSuccess(l10n.coursesDeleted, event: ToastEvent.removed);
      if (navigator.canPop()) navigator.pop();
    } on Object catch (error) {
      // The server says why in its own words (the course still has groups).
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.coursesDeleteError),
      );
    } finally {
      _deleting.remove(course.id);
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
          tooltip: context.l10n.coursesMoreActions,
          onPressed: () => _open(buttonContext, ref),
        ),
      ),
    );
  }
}

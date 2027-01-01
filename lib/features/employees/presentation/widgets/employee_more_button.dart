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
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/providers/employee_actions.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/widgets/employee_document_row.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/widgets/employee_form_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/update_profile_picture_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

enum _EmployeeAction { edit, photo, document, delete, history }

/// The "⋯" of an employee's card: edit, change the photo, upload the document and delete. Only for
/// those who may, and not while the branch's subscription is paused (then the button says why).
class EmployeeMoreButton extends ConsumerWidget {
  const EmployeeMoreButton({super.key, required this.employee});

  final Employee employee;

  /// Whether the signed-in person gets the button for [employee]: editing/deleting only follows
  /// [getEmployeeRowAccess], while Managers and SuperAdmins still see the button for Audit History.
  static bool visibleFor(WidgetRef ref, Employee employee) {
    final role = ref.watch(currentRoleProvider);
    if (canViewAuditHistory(role)) return true;
    final access = getEmployeeRowAccess(
      actorRole: role,
      employeeRole: employee.role,
      actorId: ref.watch(currentUserProvider)?.id,
      employeeId: employee.id,
    );
    return (access.canEdit && can(role, AppAction.employeesEdit)) ||
        (access.canDelete && can(role, AppAction.employeesDelete));
  }

  /// Employees being deleted: the menu stays shut until the server answers.
  static final _deleting = <int>{};

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    if (_deleting.contains(employee.id)) return;
    final l10n = context.l10n;
    final role = ref.read(currentRoleProvider);
    final access = getEmployeeRowAccess(
      actorRole: role,
      employeeRole: employee.role,
      actorId: ref.read(currentUserProvider)?.id,
      employeeId: employee.id,
    );
    final readOnly = ref.read(isReadOnlyProvider);
    final history = canViewAuditHistory(role);
    final mayEdit =
        !readOnly && access.canEdit && can(role, AppAction.employeesEdit);
    final mayDelete =
        !readOnly && access.canDelete && can(role, AppAction.employeesDelete);
    // A paused subscription shuts every change, but the history is only read.
    if (readOnly && !history) {
      ScaffoldMessenger.of(context)
          .showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    final action = await showAppMenu<_EmployeeAction>(
      context,
      items: [
        if (mayEdit) ...[
          AppMenuItem(
            value: _EmployeeAction.edit,
            label: l10n.employeeEditAction,
            icon: LucideIcons.pencil,
          ),
          AppMenuItem(
            value: _EmployeeAction.photo,
            label: l10n.employeePhotoAction,
            icon: LucideIcons.camera,
          ),
          AppMenuItem(
            value: _EmployeeAction.document,
            label: l10n.mentorDocumentUpload,
            icon: LucideIcons.fileUp,
          ),
        ],
        if (history) auditHistoryMenuItem(l10n, _EmployeeAction.history),
        if (mayDelete)
          AppMenuItem(
            value: _EmployeeAction.delete,
            label: l10n.employeeDeleteAction,
            icon: LucideIcons.trash2,
            danger: true,
          ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _EmployeeAction.history:
        await AuditHistorySheet.show(
          context,
          entityType: 'User',
          entityId: employee.id,
          title: employee.fullName,
        );
      case _EmployeeAction.edit:
        await EmployeeFormSheet.edit(context, employee);
      case _EmployeeAction.photo:
        await _changePhoto(context, ref);
      case _EmployeeAction.document:
        await EmployeeDocumentRow.upload(context, ref, employee);
      case _EmployeeAction.delete:
        await _delete(context, ref);
    }
  }

  Future<void> _changePhoto(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.l10n.studentPhotoSaved;
    final actions = ref.read(employeeActionsProvider);
    final updated = await UpdateProfilePictureSheet.show(
      context,
      currentImageUrl: employee.imageUrl,
      userName: employee.fullName,
      upload: (bytes, fileName) =>
          actions.updatePhoto(employee, bytes, fileName),
    );
    if (updated) messenger.showSuccess(saved);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.employeeDeleteConfirm,
      message: l10n.employeeDeleteMessage(employee.fullName),
      confirmLabel: l10n.employeeDeleteAction,
      danger: true,
    );
    if (!confirmed || !context.mounted || !_deleting.add(employee.id)) return;
    try {
      await ref.read(employeeActionsProvider).delete(employee.id);
      messenger.showSuccess(l10n.employeeDeleted, event: ToastEvent.removed);
      if (navigator.canPop()) navigator.pop();
    } on Object catch (error) {
      // The server says why in its own words (oneself, a senior, the last SuperAdmin).
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.employeeDeleteError),
      );
    } finally {
      _deleting.remove(employee.id);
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
          tooltip: context.l10n.employeeMoreActions,
          onPressed: () => _open(buttonContext, ref),
        ),
      ),
    );
  }
}

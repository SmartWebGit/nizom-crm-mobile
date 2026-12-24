import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_history_menu_item.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_actions.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/debt_write_off_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_form.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/student_group_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/update_profile_picture_sheet.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_draft.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/student_actions.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/staff_student_document_row.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_form_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

enum _StudentAction {
  message,
  addToGroup,
  writeOff,
  edit,
  photo,
  document,
  delete,
  history,
}

/// "⋯" on the staff's student card: write an SMS, add to a group, forgive a debt (when the server allows one),
/// change the details, the photo or the document, delete the student.
/// Only for those who may, and not while the branch's subscription is paused (then the button
/// says why).
class StaffStudentMoreButton extends ConsumerWidget {
  const StaffStudentMoreButton({super.key, required this.student});

  final StudentProfileDetail student;

  /// Whether the signed-in person gets the button at all.
  static bool visibleFor(WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);
    return can(role, AppAction.settingsSmsLogsView) ||
        canManageGroups(role) ||
        canWriteOffDebts(
          role,
          pickedCenterId: ref.watch(centerIdFilterProvider),
        ) ||
        can(role, AppAction.studentsEdit) ||
        can(role, AppAction.studentsDelete);
  }

  /// Students being deleted: the menu stays shut until the server answers.
  static final _deleting = <int>{};

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    if (_deleting.contains(student.id)) return;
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
    final debts =
        canWriteOffDebts(role, pickedCenterId: ref.read(centerIdFilterProvider))
        ? writableOffDebts(
            ref.read(studentPaymentSummaryProvider(student.id)).value,
          )
        : const <StudentPaymentItem>[];
    final action = await showAppMenu<_StudentAction>(
      context,
      items: [
        // Without a picked branch the campaign form has nowhere to send from.
        if (!readOnly &&
            can(role, AppAction.settingsSmsLogsView) &&
            ref.read(effectiveCenterIdProvider) != null)
          AppMenuItem(
            value: _StudentAction.message,
            label: l10n.studentWriteSms,
            icon: LucideIcons.messageSquare,
          ),
        if (!readOnly && canManageGroups(role))
          AppMenuItem(
            value: _StudentAction.addToGroup,
            label: l10n.studentAddToGroup,
            icon: LucideIcons.userPlus,
          ),
        if (!readOnly && debts.isNotEmpty)
          AppMenuItem(
            value: _StudentAction.writeOff,
            label: l10n.writeOffTitle,
            icon: LucideIcons.badgeMinus,
          ),
        if (!readOnly && can(role, AppAction.studentsEdit)) ...[
          AppMenuItem(
            value: _StudentAction.edit,
            label: l10n.studentEditAction,
            icon: LucideIcons.pencil,
          ),
          AppMenuItem(
            value: _StudentAction.photo,
            label: l10n.studentPhotoAction,
            icon: LucideIcons.camera,
          ),
          AppMenuItem(
            value: _StudentAction.document,
            label: l10n.mentorDocumentUpload,
            icon: LucideIcons.fileUp,
          ),
        ],
        if (history) auditHistoryMenuItem(l10n, _StudentAction.history),
        if (!readOnly && can(role, AppAction.studentsDelete))
          AppMenuItem(
            value: _StudentAction.delete,
            label: l10n.studentDeleteAction,
            icon: LucideIcons.trash2,
            danger: true,
          ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _StudentAction.message:
        await context.push(
          AppRoutes.smsNew,
          extra: smsToStudent(id: student.id, name: student.fullName),
        );
      case _StudentAction.history:
        await AuditHistorySheet.show(
          context,
          entityType: 'Student',
          entityId: student.id,
          title: student.fullName,
        );
      case _StudentAction.addToGroup:
        await StudentGroupSheet.add(
          context,
          studentId: student.id,
          studentName: student.fullName,
        );
      case _StudentAction.writeOff:
        await DebtWriteOffSheet.show(
          context,
          studentId: student.id,
          studentName: student.fullName,
          debts: debts,
        );
      case _StudentAction.edit:
        await StudentFormSheet.edit(context, student);
      case _StudentAction.photo:
        await _changePhoto(context, ref);
      case _StudentAction.document:
        await StaffStudentDocumentRow.upload(context, ref, student.id);
      case _StudentAction.delete:
        await _delete(context, ref);
    }
  }

  Future<void> _changePhoto(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.l10n.studentPhotoSaved;
    final actions = ref.read(studentActionsProvider);
    final updated = await UpdateProfilePictureSheet.show(
      context,
      currentImageUrl: student.imageUrl,
      userName: student.fullName,
      upload: (bytes, fileName) =>
          actions.updatePhoto(student.id, bytes, fileName),
    );
    if (updated) messenger.showSuccess(saved);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.studentDeleteConfirm,
      message: l10n.studentDeleteMessage(student.fullName),
      confirmLabel: l10n.studentDeleteAction,
      danger: true,
    );
    if (!confirmed || !_deleting.add(student.id)) return;
    try {
      await ref.read(studentActionsProvider).delete(student.id);
      messenger.showSuccess(l10n.studentDeleted, event: ToastEvent.removed);
      if (navigator.canPop()) navigator.pop();
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.studentDeleteError),
      );
    } finally {
      _deleting.remove(student.id);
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
          tooltip: context.l10n.studentMoreActions,
          onPressed: () => _open(buttonContext, ref),
        ),
      ),
    );
  }
}

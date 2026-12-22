import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_form.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_member_actions.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_discount_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_leave_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/restore_student_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/student_group_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

enum _StudentStep { transfer, discount, leave, remove }

enum _LeftStep { bringBack, remove }

/// Whether the signed-in person changes who is in a group: the branch's admin and manager.
bool canChangeGroupMembers(WidgetRef ref) =>
    canManageGroups(ref.watch(currentRoleProvider));

/// `false` and a toast while the branch's subscription is paused.
bool _writable(BuildContext context, WidgetRef ref) {
  if (!ref.read(isReadOnlyProvider)) return true;
  ScaffoldMessenger.of(context)
      .showWarning(context.l10n.subscriptionReadOnlyBanner);
  return false;
}

/// The steps for a student of the group, hanging from [anchor] (a row held down, or the "⋯" on the
/// student's card): move to another group, the discount, "left the group", remove. With
/// [popAfter] the card closes once the student is no longer in the group.
Future<void> openGroupStudentMenu(
  BuildContext anchor,
  WidgetRef ref, {
  required int groupId,
  required GroupStudent student,
  bool popAfter = false,
}) async {
  if (!_writable(anchor, ref)) return;
  final l10n = anchor.l10n;
  final navigator = Navigator.of(anchor);
  final step = await showAppMenu<_StudentStep>(
    anchor,
    items: [
      AppMenuItem(
        value: _StudentStep.transfer,
        label: l10n.groupStudentTransfer,
        icon: LucideIcons.arrowRightLeft,
      ),
      AppMenuItem(
        value: _StudentStep.discount,
        label: l10n.groupStudentDiscount,
        icon: LucideIcons.badgePercent,
      ),
      AppMenuItem(
        value: _StudentStep.leave,
        label: l10n.groupStudentLeave,
        icon: LucideIcons.logOut,
      ),
      AppMenuItem(
        value: _StudentStep.remove,
        label: l10n.groupStudentRemove,
        icon: LucideIcons.trash2,
        danger: true,
      ),
    ],
  );
  if (step == null || !anchor.mounted) return;
  final bool gone;
  switch (step) {
    case _StudentStep.transfer:
      gone =
          await StudentGroupSheet.transfer(
            anchor,
            groupId: groupId,
            studentId: student.studentId,
            studentName: student.fullName,
          ) ??
          false;
    case _StudentStep.discount:
      await GroupDiscountSheet.show(anchor, groupId: groupId, student: student);
      gone = false;
    case _StudentStep.leave:
      gone =
          await GroupLeaveSheet.show(
            anchor,
            groupId: groupId,
            studentId: student.studentId,
            studentName: student.fullName,
          ) ??
          false;
    case _StudentStep.remove:
      gone = await _remove(
        anchor,
        ref,
        groupId: groupId,
        studentId: student.studentId,
        name: student.fullName,
      );
  }
  if (gone && popAfter && navigator.canPop()) navigator.pop();
}

/// The steps for a student who left the group: bring back, or remove for good.
Future<void> openLeftStudentMenu(
  BuildContext anchor,
  WidgetRef ref, {
  required int groupId,
  required LeftGroupStudent student,
}) async {
  if (!_writable(anchor, ref)) return;
  final l10n = anchor.l10n;
  final step = await showAppMenu<_LeftStep>(
    anchor,
    items: [
      AppMenuItem(
        value: _LeftStep.bringBack,
        label: l10n.groupLeftBringBack,
        icon: LucideIcons.undo2,
      ),
      AppMenuItem(
        value: _LeftStep.remove,
        label: l10n.groupStudentRemove,
        icon: LucideIcons.trash2,
        danger: true,
      ),
    ],
  );
  if (step == null || !anchor.mounted) return;
  switch (step) {
    case _LeftStep.bringBack:
      await _bringBack(anchor, ref, groupId: groupId, student: student);
    case _LeftStep.remove:
      await _remove(
        anchor,
        ref,
        groupId: groupId,
        studentId: student.studentId,
        name: student.fullName,
      );
  }
}

Future<void> _bringBack(
  BuildContext context,
  WidgetRef ref, {
  required int groupId,
  required LeftGroupStudent student,
}) {
  final l10n = context.l10n;
  final actions = ref.read(groupMemberActionsProvider);
  return RestoreStudentSheet.show(
    context,
    target: (
      kind: TransferKind.group,
      targetId: groupId,
      studentId: student.studentId,
    ),
    studentName: student.fullName,
    send: (firstPeriod) =>
        actions.bringBack(groupId, student.studentId, firstPeriod: firstPeriod),
    success: l10n.groupLeftBroughtBack,
    errorFallback: l10n.groupLeftBringBackError,
  );
}

/// Memberships (`groupId:studentId`) with a change on its way, so a second one cannot follow.
final _inFlight = <String>{};

/// Removes the membership after a confirmation; `true` once it is gone.
Future<bool> _remove(
  BuildContext context,
  WidgetRef ref, {
  required int groupId,
  required int studentId,
  required String name,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await showConfirmDialog(
    context,
    title: l10n.groupStudentRemoveConfirm,
    message: l10n.groupStudentRemoveMessage(name),
    confirmLabel: l10n.groupStudentRemove,
    danger: true,
  );
  final key = '$groupId:$studentId';
  if (!confirmed || !_inFlight.add(key)) return false;
  try {
    await ref.read(groupMemberActionsProvider).remove(groupId, studentId);
    messenger.showSuccess(l10n.groupStudentRemoved, event: ToastEvent.removed);
    return true;
  } on Object catch (error) {
    messenger.showError(
      formReasonMessage(l10n, error, fallback: l10n.groupStudentRemoveError),
    );
    return false;
  } finally {
    _inFlight.remove(key);
  }
}

/// "⋯" on the student's card in the group, for those who change the group's members.
class GroupStudentMoreButton extends ConsumerWidget {
  const GroupStudentMoreButton({
    super.key,
    required this.groupId,
    required this.student,
  });

  final int groupId;
  final GroupStudent student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Builder(
      // The menu hangs from the button itself, so it needs the button's own context.
      builder: (buttonContext) => AppIconButton(
        icon: LucideIcons.ellipsis,
        tooltip: context.l10n.groupStudentActions,
        onPressed: () => openGroupStudentMenu(
          buttonContext,
          ref,
          groupId: groupId,
          student: student,
          popAfter: true,
        ),
      ),
    );
  }
}

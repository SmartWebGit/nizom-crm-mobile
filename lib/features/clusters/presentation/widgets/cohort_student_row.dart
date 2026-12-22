import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_discount_sheet.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_transfer_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_leave_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/restore_student_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/roster_payment_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

enum _StudentAction { open, transfer, discount, leave, restore }

/// One student of a cluster group for the staff: the phone (or, for one who left, the day and the
/// reason). A tap opens the menu: the card, a move to another group, the discount, "left the
/// group"; one who left comes back from here.
class CohortStudentRow extends ConsumerWidget {
  const CohortStudentRow({
    super.key,
    required this.cohortId,
    required this.student,
    this.ticked,
    this.onToggle,
  });

  final int cohortId;
  final CohortStudent student;

  /// In selection mode: is this student ticked; `null` = the list is not in selection mode.
  final bool? ticked;

  /// A tap in selection mode ticks or unticks the student.
  final VoidCallback? onToggle;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final readOnly = ref.read(isReadOnlyProvider);
    final action = await showAppMenu<_StudentAction>(
      context,
      items: [
        AppMenuItem(
          value: _StudentAction.open,
          label: l10n.clustersStudentOpen,
          icon: LucideIcons.idCard,
        ),
        if (!readOnly && !student.isLeft) ...[
          AppMenuItem(
            value: _StudentAction.transfer,
            label: l10n.clustersStudentTransfer,
            icon: LucideIcons.arrowRightLeft,
          ),
          AppMenuItem(
            value: _StudentAction.discount,
            label: l10n.groupStudentDiscount,
            icon: LucideIcons.badgePercent,
          ),
          AppMenuItem(
            value: _StudentAction.leave,
            label: l10n.groupStudentLeave,
            icon: LucideIcons.logOut,
            danger: true,
          ),
        ],
        if (!readOnly && student.isLeft)
          AppMenuItem(
            value: _StudentAction.restore,
            label: l10n.clustersStudentRestore,
            icon: LucideIcons.undo2,
          ),
      ],
    );
    if (action == null || !context.mounted) return;
    final actions = ref.read(cohortActionsProvider);
    switch (action) {
      case _StudentAction.open:
        await context.push(AppRoutes.studentCard(student.studentId));
      case _StudentAction.transfer:
        await CohortTransferSheet.show(
          context,
          cohortId: cohortId,
          student: student,
        );
      case _StudentAction.discount:
        await CohortDiscountSheet.show(
          context,
          cohortId: cohortId,
          student: student,
        );
      case _StudentAction.leave:
        await GroupLeaveSheet.show(
          context,
          groupId: cohortId,
          studentId: student.studentId,
          studentName: student.studentName,
          send: (reason) => actions.leave(cohortId, student.studentId, reason),
        );
      case _StudentAction.restore:
        await _restore(context, ref);
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final actions = ref.read(cohortActionsProvider);
    return RestoreStudentSheet.show(
      context,
      target: (
        kind: TransferKind.cohort,
        targetId: cohortId,
        studentId: student.studentId,
      ),
      studentName: student.studentName,
      send: (firstPeriod) => actions.addStudents(cohortId, [
        student.studentId,
      ], firstPeriod: firstPeriod),
      success: l10n.clustersStudentRestored,
      errorFallback: l10n.clustersStudentRestoreError,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final left = student.leaveDate;
    final subtitle = student.isLeft
        ? [
            if (left != null) formatDayMonthShort(l10n, left),
            ?student.leftReason,
          ].join(' · ')
        : student.phoneNumber;

    final avatar = UserAvatar(
      name: student.studentName,
      imageUrl: student.imageUrl,
      id: student.studentId,
    );
    final mark = ticked;
    final payment = student.paymentState;
    return Builder(
      // The menu hangs from the row itself, so it needs the row's own context.
      builder: (rowContext) => AppTile(
        title: student.studentName,
        subtitle: subtitle == null || subtitle.isEmpty ? null : subtitle,
        state: mark ?? false ? TileState.selected : TileState.normal,
        leading: mark == null
            ? avatar
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(mark ? LucideIcons.circleCheck : LucideIcons.circle),
                  const SizedBox(width: AppSpacing.s2),
                  avatar,
                ],
              ),
        trailing: mark == null
            ? const Icon(LucideIcons.ellipsisVertical)
            : null,
        showChevron: false,
        bottom: payment == null
            ? null
            : RosterPaymentBadge(
                state: payment,
                dueDate: student.upcomingDueDate,
                amount: student.upcomingAmount,
              ),
        onTap: mark == null ? () => _open(rowContext, ref) : onToggle,
      ),
    );
  }
}

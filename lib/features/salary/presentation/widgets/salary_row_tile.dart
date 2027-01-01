import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/rounded_payout_note.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// A person's month: who, the sum to pay, the status, and what is wrong (red or yellow). What a tap
/// and a long press do is up to the row (`SalaryPersonRow`); while it is [busy] the sum is a grey
/// block, because it is about to change.
class SalaryRowTile extends StatelessWidget {
  const SalaryRowTile({
    super.key,
    required this.row,
    this.onTap,
    this.onLongPress,
    this.busy = false,
    this.isPastMonth = true,
  });

  final PayrollCloseRow row;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool busy;

  /// False for the current or future month: "not calculated yet" is normal, not alarming red.
  final bool isPastMonth;

  static const double _sumWidth = 72;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final issues = row.issues.map((issue) => issue.label(l10n)).toList();
    return AppTile(
      title: row.fullName,
      subtitle: row.isMentor ? l10n.salaryRoleMentor : l10n.salaryRoleEmployee,
      leading: UserAvatar(
        name: row.fullName,
        imageUrl: row.imageUrl,
        id: row.mentorId ?? row.employeeUserId,
      ),
      trailing: busy
          ? const SkeletonBox(width: _sumWidth)
          : row.recordId == null
          ? null
          : Text(formatTjs(row.netAmount), style: theme.textTheme.titleSmall),
      state: switch (row.level) {
        PayrollCloseLevel.blocked when !isPastMonth && row.isNotCalculated =>
          TileState.normal,
        PayrollCloseLevel.blocked => TileState.problem,
        PayrollCloseLevel.attention => TileState.attention,
        PayrollCloseLevel.ready => TileState.normal,
      },
      onTap: onTap,
      onLongPress: onLongPress,
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusBadge(
            label: salaryStatusLabel(l10n, row.status),
            tone: row.status == null ? StatusTone.neutral : row.status!.tone,
          ),
          if (row.recordId != null &&
              RoundedPayoutNote.differs(
                row.netAmount,
                row.roundedNetAmount,
              )) ...[
            const SizedBox(height: AppSpacing.s1),
            RoundedPayoutNote(
              netAmount: row.netAmount,
              roundedNetAmount: row.roundedNetAmount,
            ),
          ],
          for (final text in issues) ...[
            const SizedBox(height: AppSpacing.s1),
            Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

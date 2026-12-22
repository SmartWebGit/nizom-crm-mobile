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
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// A person's month: who, the sum to pay, the status, and what is wrong (red or yellow). A tap opens
/// the card, or counts the month when there is no record yet.
class SalaryRowTile extends StatelessWidget {
  const SalaryRowTile({super.key, required this.row, required this.onTap});

  final PayrollCloseRow row;
  final VoidCallback onTap;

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
      trailing: row.recordId == null
          ? null
          : Text(formatTjs(row.netAmount), style: theme.textTheme.titleSmall),
      state: switch (row.level) {
        PayrollCloseLevel.blocked => TileState.problem,
        PayrollCloseLevel.attention => TileState.attention,
        PayrollCloseLevel.ready => TileState.normal,
      },
      onTap: onTap,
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

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_group.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_group_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_share_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// A teacher's group in the month: how much of the money due its students have paid, as a share, a
/// bar and two sums. A tap opens the students.
class SalaryGroupTile extends StatelessWidget {
  const SalaryGroupTile({super.key, required this.group});

  final PayrollGroup group;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final share = group.collectionPercentage;
    final tone = group.collectionTone;
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final about = group.about(l10n);
    return AppTile(
      title: group.name,
      titleMaxLines: 2,
      subtitle: about.isEmpty ? null : about,
      trailing: Text(
        '${share.round()}%',
        style: theme.textTheme.titleSmall?.copyWith(
          color: context.appColors.soft(tone).foreground,
        ),
      ),
      onTap: () => SalaryGroupSheet.show(context, group),
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppShareBar(fraction: share / 100, tone: tone),
          const SizedBox(height: AppSpacing.s1h),
          Text(
            l10n.salaryGroupCollected(
              formatTjs(group.actualCollected),
              formatTjs(group.expectedAmount),
            ),
            style: small,
          ),
          if (group.students.isNotEmpty)
            Text(
              l10n.salaryGroupPaid(
                group.paidStudentCount,
                group.students.length,
              ),
              style: small,
            ),
        ],
      ),
    );
  }
}

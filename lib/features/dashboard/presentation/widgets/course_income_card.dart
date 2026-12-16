import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/course_income.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One course of the month: its groups and students, expected and paid, and — for those who see
/// salaries — the teachers' pay and what is left.
class CourseIncomeCard extends StatelessWidget {
  const CourseIncomeCard({super.key, required this.course});

  final CourseIncome course;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final salary = course.salary;
    final net = course.net;

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(course.name, style: theme.textTheme.titleSmall),
              ),
              if (course.isCluster) ...[
                const SizedBox(width: AppSpacing.s2),
                StatusBadge(label: l10n.dashboardCluster, tone: AppTone.info),
              ],
            ],
          ),
          Text(
            l10n.dashboardGroupsStudents(course.groups, course.students),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          FinanceLine(
            label: l10n.dashboardExpected,
            value: formatTjs(course.expected),
          ),
          FinanceLine(
            label: l10n.dashboardPaid,
            value: formatTjs(course.paid),
            color: colors.successText,
          ),
          if (salary != null)
            FinanceLine(
              label: l10n.dashboardMentorSalary,
              value: formatTjs(salary),
            ),
          if (net != null)
            FinanceLine(
              label: l10n.dashboardNetIncome,
              value: formatTjs(net),
              strong: true,
              color: net < 0 ? colors.errorText : null,
            ),
        ],
      ),
    );
  }
}

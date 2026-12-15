import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_income.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/metric_card.dart';

/// The course this month so far: groups that ran, their students, what they had to pay by today
/// and what was paid (`course-income-stats.md`). A course with nothing this month shows zeros.
class CourseIncomeBlock extends StatelessWidget {
  const CourseIncomeBlock({super.key, required this.income});

  /// `null`: the course had no group this month.
  final CourseIncome? income;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final income = this.income;
    return KpiGrid(
      children: [
        MetricCard(
          label: l10n.coursesIncomeGroups,
          value: '${income?.activeGroups ?? 0}',
          icon: LucideIcons.usersRound,
        ),
        MetricCard(
          label: l10n.coursesIncomeStudents,
          value: '${income?.students ?? 0}',
          icon: LucideIcons.graduationCap,
        ),
        MetricCard(
          label: l10n.coursesIncomeExpected,
          value: formatTjs(income?.expected ?? 0),
          icon: LucideIcons.calendarClock,
        ),
        MetricCard(
          label: l10n.coursesIncomeActual,
          value: formatTjs(income?.actual ?? 0),
          icon: LucideIcons.wallet,
        ),
      ],
    );
  }
}

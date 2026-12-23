import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/salary_row_filter.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_month_actions.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_month_sums.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_payslip_button.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_people_filters.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_person_row.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_totals_card.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_without_contract.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_notice.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// The loaded month: what is counted and paid, the steps for everybody, who has no contract, and
/// the people with the search and the chips above them.
class SalaryMonthBody extends ConsumerWidget {
  const SalaryMonthBody({super.key, required this.month});

  final PayrollMonthClose month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final shown = ref.watch(reportMonthProvider);
    final totals = month.totals;
    final rows = filterSalaryRows(
      month.rows,
      search: ref.watch(salarySearchProvider) ?? '',
      level: ref.watch(salaryLevelFilterProvider),
      status: ref.watch(salaryStatusFilterProvider),
      person: ref.watch(salaryPersonFilterProvider),
    );
    const sectionGap = SizedBox(height: AppSpacing.s4);
    const gap = SizedBox(height: AppSpacing.s2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (month.isClosed) ...[
          AppNotice(
            message: l10n.salaryMonthClosed,
            icon: LucideIcons.circleCheck,
            tone: AppTone.success,
          ),
          gap,
        ],
        SalaryTotalsCard(totals: totals),
        gap,
        const SalaryMonthSums(),
        sectionGap,
        SalaryMonthActions(month: month),
        if (totals.calculatedCount + totals.approvedCount + totals.paidCount >
            0) ...[
          gap,
          SalaryPayslipButton(
            label: l10n.salaryPayslipAll,
            fileName:
                'payslips-${shown.month.toString().padLeft(2, '0')}.${shown.year}.pdf',
          ),
        ],
        if (month.mentorsWithoutContract.isNotEmpty) ...[
          sectionGap,
          SalaryWithoutContract(mentors: month.mentorsWithoutContract),
        ],
        sectionGap,
        SectionDivider(label: l10n.salaryPeopleTitle),
        gap,
        if (month.rows.isEmpty)
          EmptyState(message: l10n.salaryNoPeople)
        else ...[
          SalaryPeopleFilters(rows: month.rows),
          gap,
          if (rows.isEmpty) EmptyState(message: l10n.salaryNoPeopleFound),
        ],
        for (final row in rows) ...[
          SalaryPersonRow(
            key: ValueKey((row.mentorId, row.employeeUserId)),
            row: row,
          ),
          gap,
        ],
      ],
    );
  }
}

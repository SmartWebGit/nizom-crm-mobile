import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_preview_list.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_section.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_overview_block.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/widgets/payroll_contracts_section.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/salary_month_row.dart';

/// "Зарплата" of a teacher's card, for those who may see pay: the contract with its versions, then
/// what was paid in all and month by month. A month opens its salary record.
class MentorSalaryTab extends ConsumerWidget {
  const MentorSalaryTab({
    super.key,
    required this.mentorId,
    required this.onOpen,
  });

  final int mentorId;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (PayrollContractsSection.visibleFor(ref))
          PayrollContractsSection(subject: PayrollSubject.mentor(mentorId)),
        DeskSection(
          title: l10n.mentorSalaryHistory,
          child: MentorOverviewBlock(
            mentorId: mentorId,
            builder: (overview) {
              final months = overview.salaryHistory;
              if (months.isEmpty) {
                return Text(
                  l10n.mentorNoSalary,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FinanceLine(
                    label: l10n.mentorTotalPaid,
                    value: formatTjs(overview.totalPaid),
                    strong: true,
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  DeskPreviewList(
                    showAllLabel: l10n.deskShowAll,
                    rows: [
                      for (final month in months)
                        SalaryMonthRow(
                          item: month,
                          showCenter: false,
                          label: month.status.label(l10n),
                          tone: month.status.tone,
                          onTap: month.payrollRecordId > 0
                              ? () => onOpen(
                                  AppRoutes.salaryRecord(month.payrollRecordId),
                                )
                              : null,
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

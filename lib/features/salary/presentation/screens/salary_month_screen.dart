import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/salary_row_filter.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_month_actions.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_payslip_button.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_people_filters.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_row_tile.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_totals_card.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_without_contract.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_period_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Salary" of a month for the manager: the totals, three buttons (count, approve, pay) and every
/// person with the status and what is wrong. ‹ › step the months.
class SalaryMonthScreen extends ConsumerStatefulWidget {
  const SalaryMonthScreen({super.key});

  @override
  ConsumerState<SalaryMonthScreen> createState() => _SalaryMonthScreenState();
}

class _SalaryMonthScreenState extends ConsumerState<SalaryMonthScreen> {
  /// People being counted: a second tap on the same one waits.
  final _counting = <PayrollCloseRow>{};

  Future<void> _open(PayrollCloseRow row) async {
    final l10n = context.l10n;
    final id = row.recordId;
    if (id != null) {
      await context.push(AppRoutes.salaryRecord(id));
      return;
    }
    if (ref.read(isReadOnlyProvider)) {
      ScaffoldMessenger.of(context)
          .showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    if (!_counting.add(row)) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(salaryActionsProvider).calculateRow(row);
      messenger.showSuccess(l10n.salaryCalculated);
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.salaryActionError),
      );
    } finally {
      _counting.remove(row);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const sectionGap = SizedBox(height: AppSpacing.s4);
    const gap = SizedBox(height: AppSpacing.s2);
    final month = ref.watch(reportMonthProvider);
    final controller = ref.read(reportMonthProvider.notifier);
    final needsBranch = ref.watch(salaryNeedsBranchProvider);
    final search = ref.watch(salarySearchProvider) ?? '';
    final level = ref.watch(salaryLevelFilterProvider);
    final status = ref.watch(salaryStatusFilterProvider);
    List<PayrollCloseRow> rowsOf(PayrollMonthClose close) => filterSalaryRows(
      close.rows,
      search: search,
      level: level,
      status: status,
    );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.salaryTitle),
        actions: [
          if (!needsBranch &&
              can(
                ref.watch(currentRoleProvider),
                AppAction.financeSalaryExport,
              ))
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: ExcelShareButton(load: ref.read(exportSalaryProvider)),
            ),
        ],
      ),
      body: needsBranch
          ? EmptyState(message: l10n.salaryPickBranch)
          : AppRefresh(
              onRefresh: () async {
                ref.invalidate(salaryCloseProvider);
                try {
                  await ref.read(salaryCloseProvider.future);
                } on Object {
                  // The block shows its own error.
                }
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: context.screenPadding,
                children: [
                  AppPeriodStepper.month(
                    value: month,
                    onChanged: controller.pick,
                  ),
                  sectionGap,
                  AsyncValueView<PayrollMonthClose>(
                    value: ref.watch(salaryCloseProvider),
                    onRetry: () => ref.invalidate(salaryCloseProvider),
                    loading: const SkeletonTileList(itemCount: 4),
                    data: (close) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SalaryTotalsCard(totals: close.totals),
                        sectionGap,
                        SalaryMonthActions(month: close),
                        if (close.totals.calculatedCount +
                                close.totals.approvedCount +
                                close.totals.paidCount >
                            0) ...[
                          gap,
                          SalaryPayslipButton(
                            label: l10n.salaryPayslipAll,
                            fileName:
                                'payslips-${month.month.toString().padLeft(2, '0')}.${month.year}.pdf',
                          ),
                        ],
                        if (close.mentorsWithoutContract.isNotEmpty) ...[
                          sectionGap,
                          SalaryWithoutContract(
                            mentors: close.mentorsWithoutContract,
                          ),
                        ],
                        sectionGap,
                        SectionDivider(label: l10n.salaryPeopleTitle),
                        gap,
                        if (close.rows.isEmpty)
                          EmptyState(message: l10n.salaryNoPeople)
                        else ...[
                          const SalaryPeopleFilters(),
                          gap,
                        ],
                        if (close.rows.isNotEmpty && rowsOf(close).isEmpty)
                          EmptyState(message: l10n.salaryNoPeopleFound),
                        for (final row in rowsOf(close)) ...[
                          SalaryRowTile(row: row, onTap: () => _open(row)),
                          gap,
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

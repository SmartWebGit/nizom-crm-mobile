import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_report.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/daily_cash_block.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/written_off_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_period_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// "Till of the day": what came in and went out on one day, by method and by kind, and the debts
/// forgiven that day (not money, apart). For the evening check of the cash desk; ‹ › step days.
class DailyCashScreen extends ConsumerWidget {
  const DailyCashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final day = ref.watch(cashDayProvider);
    final controller = ref.read(cashDayProvider.notifier);
    final income = ref.watch(dailyCashProvider(CashFlowType.income));
    final expense = ref.watch(dailyCashProvider(CashFlowType.expense));
    final incomeTotals = income.value?.totals;
    final expenseTotals = expense.value?.totals;
    final writtenOff = incomeTotals?.writtenOffAmount ?? 0;
    final net =
        incomeTotals != null &&
            expenseTotals != null &&
            !expenseTotals.salaryExcluded
        ? incomeTotals.totalAmount - expenseTotals.totalAmount
        : null;
    final role = ref.watch(currentRoleProvider);
    final canOpenOps =
        role != null && canAccessPath(role, AppRoutes.financeIncome);

    Widget block(CashFlowType type, AsyncValue<DailyCashReport> value) =>
        AsyncBlock<DailyCashReport>(
          value: value,
          onRetry: () => ref.invalidate(dailyCashProvider(type)),
          loading: const SkeletonBox(height: 160),
          data: (report) => AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s3,
              vertical: AppSpacing.s2,
            ),
            child: DailyCashBlock(type: type, totals: report.totals),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.financeDayTitle),
      ),
      body: AppRefresh(
        onRefresh: () async {
          ref
            ..invalidate(dailyCashProvider(CashFlowType.income))
            ..invalidate(dailyCashProvider(CashFlowType.expense));
          await Future.wait([
            ref.read(dailyCashProvider(CashFlowType.income).future),
            ref.read(dailyCashProvider(CashFlowType.expense).future),
          ]);
        },
        child: ListView(
          padding: context.screenPadding,
          children: [
            AppPeriodStepper.day(value: day, onChanged: controller.pick),
            if (net != null) ...[
              const SizedBox(height: AppSpacing.s3),
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s3,
                  vertical: AppSpacing.s2,
                ),
                child: FinanceLine(
                  label: l10n.deskCashNet,
                  value: formatTjs(net),
                  strong: true,
                  color: net == 0
                      ? null
                      : (net > 0 ? colors.successText : colors.errorText),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s4),
            SectionDivider(label: l10n.financeIncomeTitle),
            const SizedBox(height: AppSpacing.s2),
            block(CashFlowType.income, income),
            const SizedBox(height: AppSpacing.s4),
            SectionDivider(label: l10n.financeExpensesTitle),
            const SizedBox(height: AppSpacing.s2),
            block(CashFlowType.expense, expense),
            if (writtenOff > 0) ...[
              const SizedBox(height: AppSpacing.s4),
              WrittenOffTile(from: day, to: day, amount: writtenOff),
            ],
            if (canOpenOps) ...[
              const SizedBox(height: AppSpacing.s4),
              AppButton(
                label: l10n.dailyCashOpenOperations,
                icon: LucideIcons.list,
                variant: AppButtonVariant.outline,
                onPressed: () =>
                    context.push(AppRoutes.financeIncomeOf(from: day, to: day)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

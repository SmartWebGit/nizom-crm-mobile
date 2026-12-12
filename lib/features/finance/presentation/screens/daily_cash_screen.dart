import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_report.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/daily_cash_block.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_stepper_header.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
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
    final day = ref.watch(cashDayProvider);
    final controller = ref.read(cashDayProvider.notifier);
    final today = isDushanbeToday(day);
    final income = ref.watch(dailyCashProvider(CashFlowType.income));
    final expense = ref.watch(dailyCashProvider(CashFlowType.expense));
    final writtenOff = income.value?.totals.writtenOffAmount ?? 0;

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
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(dailyCashProvider(CashFlowType.income))
            ..invalidate(dailyCashProvider(CashFlowType.expense));
          await ref.read(dailyCashProvider(CashFlowType.income).future);
        },
        child: ListView(
          padding: context.screenPadding,
          children: [
            FinanceStepperHeader(
              label: today ? l10n.periodToday : formatDate(day),
              onBack: () => controller.shift(-1),
              onForward: () => controller.shift(1),
              canGoForward: !today,
            ),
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
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s3,
                  vertical: AppSpacing.s2,
                ),
                child: FinanceLine(
                  label: l10n.writeOffsOfDay,
                  value: formatTjs(writtenOff),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

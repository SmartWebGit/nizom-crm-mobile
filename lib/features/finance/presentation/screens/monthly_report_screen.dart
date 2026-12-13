import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/domain/monthly_report.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_stepper_header.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/monthly_report_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// "Month report": the branch's month in money, part by part; ‹ › step months, never past this one.
class MonthlyReportScreen extends ConsumerWidget {
  const MonthlyReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final month = ref.watch(reportMonthProvider);
    final controller = ref.read(reportMonthProvider.notifier);
    final now = dushanbeNow();
    final current = month.year == now.year && month.month == now.month;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.financeMonthTitle),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(monthlyReportProvider.future),
        child: ListView(
          padding: context.screenPadding,
          children: [
            FinanceStepperHeader(
              label: formatMonthYear(l10n, month.month, month.year),
              onBack: () => controller.shift(-1),
              onForward: () => controller.shift(1),
              canGoForward: !current,
            ),
            const SizedBox(height: AppSpacing.s2),
            AsyncBlock<MonthlyReport>(
              value: ref.watch(monthlyReportProvider),
              onRetry: () => ref.invalidate(monthlyReportProvider),
              loading: const Padding(
                padding: EdgeInsets.only(top: AppSpacing.s4),
                child: SkeletonBox(height: 240),
              ),
              data: (report) => MonthlyReportView(report: report),
            ),
          ],
        ),
      ),
    );
  }
}

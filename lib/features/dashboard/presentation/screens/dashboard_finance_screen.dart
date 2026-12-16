import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/course_income.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/money_day.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/payment_status.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/widgets/course_income_card.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/widgets/money_days_block.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/widgets/payment_status_card.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_stepper_header.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Money and courses" (web `/dashboard/finance`): money by day over a period, then a month —
/// payments due and paid, and each course's expected and paid money (with teachers' pay for those
/// who see salaries). Each part has its Excel file, as on the web.
class DashboardFinanceScreen extends ConsumerWidget {
  const DashboardFinanceScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    try {
      await Future.wait<Object?>([
        ref.refresh(moneyDaysProvider.future),
        ref.refresh(paymentStatusProvider.future),
        ref.refresh(courseIncomeProvider.future),
      ]);
    } on Object {
      // Each block shows its own error with "Retry".
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final canExport = can(role, AppAction.financeExport);
    final withSalary = can(role, AppAction.salaryView);
    final month = ref.watch(dashboardMonthProvider);
    final monthController = ref.read(dashboardMonthProvider.notifier);
    final now = dushanbeNow();
    final actions = ref.read(dashboardActionsProvider);
    const gap = SizedBox(height: AppSpacing.s2);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.dashboardFinanceTitle),
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            SectionDivider(label: l10n.dashboardMoneyByDay),
            gap,
            Wrap(
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FinancePeriodChip(
                  value: ref.watch(moneyPeriodProvider),
                  onChanged: (period) {
                    if (period != null) {
                      ref.read(moneyPeriodProvider.notifier).set(period);
                    }
                  },
                ),
                if (canExport) ExcelShareButton(load: actions.exportMoneyDays),
              ],
            ),
            gap,
            AsyncBlock<MoneyDays>(
              value: ref.watch(moneyDaysProvider),
              onRetry: () => ref.invalidate(moneyDaysProvider),
              loading: const SkeletonBox(height: 200),
              data: (money) =>
                  MoneyDaysBlock(money: money, withSalary: withSalary),
            ),
            const SizedBox(height: AppSpacing.s4),
            SectionDivider(label: l10n.dashboardMonthSection),
            gap,
            FinanceStepperHeader(
              label: formatMonthYear(l10n, month.month, month.year),
              onBack: () => monthController.shift(-1),
              onForward: () => monthController.shift(1),
              canGoForward: month.year != now.year || month.month != now.month,
            ),
            if (canExport) ...[
              gap,
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ExcelShareButton(load: actions.exportPaymentStatus),
              ),
            ],
            gap,
            AsyncBlock<PaymentStatus>(
              value: ref.watch(paymentStatusProvider),
              onRetry: () => ref.invalidate(paymentStatusProvider),
              loading: const SkeletonBox(height: 180),
              data: (status) => PaymentStatusCard(status: status),
            ),
            const SizedBox(height: AppSpacing.s4),
            SectionDivider(label: l10n.dashboardCoursesSection),
            gap,
            AsyncBlock<List<CourseIncome>>(
              value: ref.watch(courseIncomeProvider),
              onRetry: () => ref.invalidate(courseIncomeProvider),
              isEmpty: (courses) => courses.isEmpty,
              emptyMessage: l10n.dashboardNoCourses,
              emptyIcon: LucideIcons.bookOpen,
              loading: const SkeletonTileList(avatar: false),
              data: (courses) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, course) in courses.indexed) ...[
                    if (index > 0) gap,
                    CourseIncomeCard(course: course),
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_month_body.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_period_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/read_only_banner.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Salary" of a month for the manager: the totals, three buttons (count, approve, pay) and every
/// person with the status and what is wrong. ‹ › step the months.
class SalaryMonthScreen extends ConsumerWidget {
  const SalaryMonthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final needsBranch = ref.watch(salaryNeedsBranchProvider);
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
                ref
                  ..invalidate(salaryCloseProvider)
                  ..invalidate(salaryMonthSumsProvider);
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
                  if (ref.watch(isReadOnlyProvider)) ...[
                    const ReadOnlyBanner(),
                    const SizedBox(height: AppSpacing.s3),
                  ],
                  AppPeriodStepper.month(
                    value: ref.watch(reportMonthProvider),
                    onChanged: ref.read(reportMonthProvider.notifier).pick,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  AsyncValueView<PayrollMonthClose>(
                    value: ref.watch(salaryCloseProvider),
                    onRetry: () => ref.invalidate(salaryCloseProvider),
                    loading: const SkeletonTileList(itemCount: 4),
                    data: (close) => SalaryMonthBody(month: close),
                  ),
                ],
              ),
            ),
    );
  }
}

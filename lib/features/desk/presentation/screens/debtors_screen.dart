import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/domain/debt_row.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/debt_person_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_stepper_header.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonRow = DebtRow.fromJson(const {
  'studentName': 'Student Full Name',
  'groupName': 'English Intermediate B1',
  'balance': 450,
});

/// "Debtors" (from the staff home, web `/dashboard/payments`): every unpaid month of the chosen
/// month, overdue first, then the bigger debt, page by page. Above the list a month stepper and the
/// Excel file; under them how many people owe and how much in all.
class DebtorsScreen extends ConsumerWidget {
  const DebtorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final summary = ref.watch(debtorsSummaryProvider);
    final month = ref.watch(debtorsMonthProvider);
    final months = ref.read(debtorsMonthProvider.notifier);
    final now = dushanbeNow();
    final role = ref.watch(currentRoleProvider);
    // A SuperAdmin's file is of one branch (`centerId` is required): no button on "all branches".
    final canExport =
        can(role, AppAction.debtsExport) &&
        !(role == Role.superAdmin && ref.watch(centerIdFilterProvider) == null);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.deskDebtsSection),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: FinanceStepperHeader(
              label: formatMonthYear(l10n, month.month, month.year),
              onBack: () => months.shift(-1),
              onForward: () => months.shift(1),
              canGoForward: month.year != now.year || month.month != now.month,
            ),
          ),
          if (canExport)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s2,
                AppSpacing.screenH,
                0,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ExcelShareButton(load: ref.read(exportDebtorsProvider)),
              ),
            ),
          if (summary != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s2,
                AppSpacing.screenH,
                0,
              ),
              child: Text(
                l10n.deskDebtsSummary(
                  summary.uniqueDebtors,
                  formatTjs(summary.totalBalance),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          Expanded(
            child: PagedListView<DebtRow>(
              value: ref.watch(debtorsProvider),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s3,
                AppSpacing.screenH,
                AppSpacing.s5,
              ),
              separatorHeight: AppSpacing.s1h,
              emptyMessage: l10n.deskNoDebts,
              placeholder: _skeletonRow,
              onRefresh: () => ref.refresh(debtorsProvider.future),
              onLoadMore: () => ref.read(debtorsProvider.notifier).loadMore(),
              itemBuilder: (context, row) => DebtPersonRow(row: row),
            ),
          ),
        ],
      ),
    );
  }
}

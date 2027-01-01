import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_issues_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_expense_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_expense_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

const _skeletonExpense = CashExpense(
  transactionId: 0,
  description: 'Markers for the office',
  amount: 300,
  createdByName: 'Cashier Name',
);

/// The "Expenses" tab of the cash control: what was paid out of the cash desk, by employee.
class CashExpensesList extends ConsumerWidget {
  const CashExpensesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return PagedListView<CashExpense>(
      value: ref.watch(cashExpensesProvider),
      padding: const EdgeInsets.all(AppSpacing.s2),
      separatorHeight: AppSpacing.s1h,
      framedEmpty: false,
      emptyMessage: l10n.cashExpensesEmpty,
      placeholder: _skeletonExpense,
      onRefresh: () {
        ref.invalidate(cashControlSummaryProvider);
        return ref.refresh(cashExpensesProvider.future);
      },
      onLoadMore: () => ref.read(cashExpensesProvider.notifier).loadMore(),
      itemBuilder: (context, expense) => CashExpenseRow(
        expense: expense,
        onTap: () => CashExpenseSheet.show(context, expense),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_operation_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

const _skeletonOperation = CashOperation(
  accountLogId: 0,
  type: 'TopUp',
  amount: 500,
  studentName: 'Student Full Name',
  cashierName: 'Cashier Name',
);

/// The "Operations" tab of the cash control: every top-up and refund of the period.
class CashOperationsList extends ConsumerWidget {
  const CashOperationsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PagedListView<CashOperation>(
      value: ref.watch(cashOperationsProvider),
      padding: const EdgeInsets.all(AppSpacing.s2),
      separatorHeight: AppSpacing.s1h,
      framedEmpty: false,
      emptyMessage: context.l10n.cashEmpty,
      placeholder: _skeletonOperation,
      onRefresh: () => ref.refresh(cashOperationsProvider.future),
      onLoadMore: () => ref.read(cashOperationsProvider.notifier).loadMore(),
      itemBuilder: (context, operation) {
        final studentId = operation.studentId;
        return CashOperationRow(
          operation: operation,
          onTap: studentId == null
              ? null
              : () => context.push(AppRoutes.studentCard(studentId)),
        );
      },
    );
  }
}

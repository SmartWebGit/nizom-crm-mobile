import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_flow_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/debt_write_offs_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_actions.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_flow_filters_bar.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_flow_row_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_flow_row_tile.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_flow_summary.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/transaction_create_sheet.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up line for the first-load skeleton.
const _skeletonRow = CashFlowRow(
  id: 0,
  fullName: 'Student Full Name',
  amount: 1200,
  typeKey: 'TopUp',
  hasTime: true,
  isReversed: false,
);

/// "Income" or "Expenses" of the branch: the period's totals, then every line, newest first; a
/// line opens its details (and the cancel of a student's operation). "+" books a manual one. The
/// switch on top turns to the other side of the same period, as the web's tabs do.
class CashFlowScreen extends ConsumerStatefulWidget {
  const CashFlowScreen({super.key, required this.type, this.initialPeriod});

  /// The side the screen opens on.
  final CashFlowType type;

  /// Optional starting period passed via query parameters (e.g. a day from [DailyCashScreen]).
  final FinancePeriod? initialPeriod;

  @override
  ConsumerState<CashFlowScreen> createState() => _CashFlowScreenState();
}

class _CashFlowScreenState extends ConsumerState<CashFlowScreen> {
  late CashFlowType _type = widget.type;

  /// Off for the first frame when opened with [CashFlowScreen.initialPeriod] so the default month
  /// is not requested in vain before the provider receives the linked period.
  late bool _periodSet = widget.initialPeriod == null;

  @override
  void initState() {
    super.initState();
    // Both sides keep their filters while the screen is open.
    for (final type in CashFlowType.values) {
      ref.listenManual(cashFlowFilterProvider(type), (_, _) {});
    }
    final period = widget.initialPeriod;
    if (period == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final type in CashFlowType.values) {
        ref.read(cashFlowFilterProvider(type).notifier).setPeriod(period);
      }
      setState(() => _periodSet = true);
    });
  }

  void _turnTo(CashFlowType next) {
    if (next == _type) return;
    final period = ref.read(cashFlowFilterProvider(_type)).period;
    if (ref.read(cashFlowFilterProvider(next)).period != period) {
      ref.read(cashFlowFilterProvider(next).notifier).setPeriod(period);
    }
    setState(() => _type = next);
  }

  @override
  Widget build(BuildContext context) {
    if (!_periodSet) return const Scaffold();
    final l10n = context.l10n;
    final type = _type;
    final income = type == CashFlowType.income;
    final mayBook = canBookTransactions(
      ref.watch(currentRoleProvider),
      pickedCenterId: ref.watch(centerIdFilterProvider),
    );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.moreSectionMoney),
        actions: [
          if (can(ref.watch(currentRoleProvider), AppAction.financeExport))
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.s2),
              child: ExcelShareButton(
                load: ref.read(exportCashFlowProvider(type)),
              ),
            ),
          if (mayBook)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: AppIconButton(
                icon: LucideIcons.plus,
                tooltip: income ? l10n.txCreateIncome : l10n.txCreateExpense,
                onPressed: () => TransactionCreateSheet.show(context, type),
              ),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              AppSpacing.s2,
              AppSpacing.screenH,
              AppSpacing.s2,
            ),
            child: AppSegmented<CashFlowType>(
              segments: [
                AppSegment(
                  value: CashFlowType.income,
                  label: l10n.financeIncomeTitle,
                ),
                AppSegment(
                  value: CashFlowType.expense,
                  label: l10n.financeExpensesTitle,
                ),
              ],
              selected: type,
              onChanged: _turnTo,
            ),
          ),
          CashFlowFiltersBar(key: ValueKey(type), type: type),
          Expanded(
            child: PagedListView<CashFlowRow>(
              key: ValueKey(type),
              value: ref.watch(cashFlowProvider(type)),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s3,
                AppSpacing.screenH,
                AppSpacing.s5,
              ),
              separatorHeight: AppSpacing.s1h,
              emptyMessage: l10n.cashEmpty,
              placeholder: _skeletonRow,
              header: CashFlowSummary(type: type),
              onRefresh: () {
                ref.invalidate(periodWriteOffsProvider);
                return ref.refresh(cashFlowProvider(type).future);
              },
              onLoadMore: () =>
                  ref.read(cashFlowProvider(type).notifier).loadMore(),
              itemBuilder: (context, row) => CashFlowRowTile(
                row: row,
                onTap: () => showCashFlowRowSheet(context, row),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

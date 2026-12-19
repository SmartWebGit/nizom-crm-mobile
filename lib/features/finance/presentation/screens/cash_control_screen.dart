import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_control_summary_view.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_correction_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_operation_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

enum _CashTab { summary, operations, corrections }

const _skeletonOperation = CashOperation(
  accountLogId: 0,
  type: 'TopUp',
  amount: 500,
  studentName: 'Student Full Name',
  cashierName: 'Cashier Name',
);

const _skeletonCorrection = CashCorrection(
  accountLogId: 0,
  kind: CashCorrectionKind.reversal,
  amount: -500,
  studentName: 'Student Full Name',
  reason: 'Cashier mistake',
);

/// "Cash control" for the manager: who took and gave back what in the period, what needs a look,
/// every top-up and refund (those without a paper receipt apart), and every cancellation with
/// why. A row opens the student.
class CashControlScreen extends ConsumerStatefulWidget {
  const CashControlScreen({super.key});

  @override
  ConsumerState<CashControlScreen> createState() => _CashControlScreenState();
}

class _CashControlScreenState extends ConsumerState<CashControlScreen> {
  _CashTab _tab = _CashTab.summary;

  VoidCallback? _openStudent(int? id) =>
      id == null ? null : () => context.push(AppRoutes.studentCard(id));

  Widget _list() {
    final l10n = context.l10n;
    const padding = EdgeInsets.all(AppSpacing.s2);
    return switch (_tab) {
      _CashTab.summary => const CashControlSummaryView(),
      _CashTab.operations => PagedListView<CashOperation>(
        value: ref.watch(cashOperationsProvider),
        padding: padding,
        separatorHeight: AppSpacing.s1h,
        framedEmpty: false,
        emptyMessage: l10n.cashEmpty,
        placeholder: _skeletonOperation,
        onRefresh: () => ref.refresh(cashOperationsProvider.future),
        onLoadMore: () => ref.read(cashOperationsProvider.notifier).loadMore(),
        itemBuilder: (context, operation) => CashOperationRow(
          operation: operation,
          onTap: _openStudent(operation.studentId),
        ),
      ),
      _CashTab.corrections => PagedListView<CashCorrection>(
        value: ref.watch(cashCorrectionsProvider),
        padding: padding,
        separatorHeight: AppSpacing.s1h,
        framedEmpty: false,
        emptyMessage: l10n.cashCorrectionsEmpty,
        placeholder: _skeletonCorrection,
        onRefresh: () => ref.refresh(cashCorrectionsProvider.future),
        onLoadMore: () => ref.read(cashCorrectionsProvider.notifier).loadMore(),
        itemBuilder: (context, correction) => CashCorrectionRow(
          correction: correction,
          onTap: _openStudent(correction.studentId),
        ),
      ),
    };
  }

  Widget _filters() {
    final l10n = context.l10n;
    final listTab = _tab != _CashTab.summary;
    final cashier = ref.watch(cashControlCashierProvider);
    final withoutReceipt = ref.watch(cashWithoutReceiptProvider);
    final method = ref.watch(cashMethodProvider);
    final kind = ref.watch(cashKindProvider);
    final cashiers =
        ref.watch(cashControlSummaryProvider).value?.cashiers ??
        const <CashierTotals>[];
    // Only the chips of the open tab count: "Reset" does not light up for a hidden one.
    final isSet =
        cashier != null ||
        (_tab == _CashTab.operations && (withoutReceipt || method != null)) ||
        (_tab == _CashTab.corrections && kind != null);
    return AppFilterBar(
      onReset: listTab && isSet
          ? () {
              ref.read(cashControlCashierProvider.notifier).set(null);
              ref.read(cashWithoutReceiptProvider.notifier).set(false);
              ref.read(cashMethodProvider.notifier).set(null);
              ref.read(cashKindProvider.notifier).set(null);
            }
          : null,
      chips: [
        FinancePeriodChip(
          value: ref.watch(cashControlPeriodProvider),
          onChanged: (period) {
            if (period != null) {
              ref.read(cashControlPeriodProvider.notifier).set(period);
            }
          },
        ),
        if (listTab)
          FilterOptionChip<int>(
            title: l10n.cashCashierFilter,
            value: cashier,
            options: [
              for (final row in cashiers)
                if (row.userId != null && row.name != null)
                  FilterOption(value: row.userId!, label: row.name!),
            ],
            onChanged: ref.read(cashControlCashierProvider.notifier).set,
          ),
        if (_tab == _CashTab.operations)
          FilterOptionChip<CashMethodFilter>(
            title: l10n.cashMethodTitle,
            value: method,
            options: [
              for (final value in CashMethodFilter.values)
                FilterOption(value: value, label: value.label(l10n)),
            ],
            onChanged: ref.read(cashMethodProvider.notifier).set,
          ),
        if (_tab == _CashTab.corrections)
          FilterOptionChip<CashCorrectionKind>(
            title: l10n.cashKindFilter,
            value: kind,
            options: [
              for (final value in CashCorrectionKind.values)
                FilterOption(value: value, label: value.label(l10n)),
            ],
            onChanged: ref.read(cashKindProvider.notifier).set,
          ),
        if (_tab == _CashTab.operations)
          FilterOptionChip<bool>(
            title: l10n.cashFilterReceipt,
            value: withoutReceipt ? true : null,
            options: [FilterOption(value: true, label: l10n.cashNoReceipt)],
            onChanged: (value) => ref
                .read(cashWithoutReceiptProvider.notifier)
                .set(value ?? false),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.cashControlTitle),
        actions: [
          // The summary has no rows of its own; the two lists export what they show.
          if (_tab != _CashTab.summary)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: ExcelShareButton(
                load: ref.read(
                  _tab == _CashTab.operations
                      ? exportCashOperationsProvider
                      : exportCashCorrectionsProvider,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.s2),
          _filters(),
          const SizedBox(height: AppSpacing.s3),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenH,
              ),
              child: FolderTabs<_CashTab>(
                expand: true,
                selected: _tab,
                onChanged: (tab) => setState(() => _tab = tab),
                tabs: [
                  FolderTab(
                    value: _CashTab.summary,
                    label: l10n.cashTabSummary,
                  ),
                  FolderTab(
                    value: _CashTab.operations,
                    label: l10n.cashTabOperations,
                  ),
                  FolderTab(
                    value: _CashTab.corrections,
                    label: l10n.cashTabCorrections,
                  ),
                ],
                child: _list(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
        ],
      ),
    );
  }
}

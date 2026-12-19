import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/cash_tab.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_issues_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_control_filters.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_control_tab_body.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';

/// "Cash control" for the manager: who took and gave back what in the period, what needs a look
/// (each counter of the summary opens its list), every top-up and refund (those without a paper
/// receipt apart), every cancellation with why, and the cash expenses. A row opens the student.
class CashControlScreen extends ConsumerStatefulWidget {
  const CashControlScreen({super.key});

  @override
  ConsumerState<CashControlScreen> createState() => _CashControlScreenState();
}

class _CashControlScreenState extends ConsumerState<CashControlScreen> {
  CashTab _tab = CashTab.summary;

  /// A cashier's button in the summary: only their top-ups and refunds without a receipt.
  void _openWithoutReceipt(int cashierId) {
    ref.read(cashControlCashierProvider.notifier).set(cashierId);
    ref.read(cashWithoutReceiptProvider.notifier).set(true);
    ref.read(cashMethodProvider.notifier).set(null);
    setState(() => _tab = CashTab.operations);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = ref.watch(cashControlSummaryProvider).value;
    final exports = {
      CashTab.operations: exportCashOperationsProvider,
      CashTab.corrections: exportCashCorrectionsProvider,
      CashTab.sms: exportCashSmsProblemsProvider,
      CashTab.attending: exportCashAttendingProvider,
      CashTab.anomalies: exportCashAnomaliesProvider,
      CashTab.expenses: exportCashExpensesProvider,
    };
    final export = exports[_tab];
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.cashControlTitle),
        actions: [
          // Each list exports what it shows; the summary and the phones have no file.
          if (export != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: ExcelShareButton(load: ref.read(export)),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.s2),
          CashControlFilters(tab: _tab),
          const SizedBox(height: AppSpacing.s3),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenH,
              ),
              child: FolderTabs<CashTab>(
                expand: true,
                selected: _tab,
                onChanged: (tab) => setState(() => _tab = tab),
                tabs: [
                  FolderTab(value: CashTab.summary, label: l10n.cashTabSummary),
                  FolderTab(
                    value: CashTab.operations,
                    label: l10n.cashTabOperations,
                  ),
                  FolderTab(
                    value: CashTab.corrections,
                    label: l10n.cashTabCorrections,
                  ),
                  FolderTab(
                    value: CashTab.sms,
                    label: l10n.cashTabSms,
                    count: summary?.smsProblems ?? 0,
                  ),
                  FolderTab(
                    value: CashTab.phones,
                    label: l10n.cashTabPhones,
                    count: summary?.suspiciousPhones ?? 0,
                  ),
                  FolderTab(
                    value: CashTab.attending,
                    label: l10n.cashTabAttending,
                    count: summary?.attendingNotPaying ?? 0,
                  ),
                  FolderTab(
                    value: CashTab.anomalies,
                    label: l10n.cashTabAnomalies,
                    count: summary?.chargeAnomalies ?? 0,
                  ),
                  FolderTab(
                    value: CashTab.expenses,
                    label: l10n.cashTabExpenses,
                  ),
                ],
                child: CashControlTabBody(
                  tab: _tab,
                  onOpenTab: (tab) => setState(() => _tab = tab),
                  onOpenWithoutReceipt: _openWithoutReceipt,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
        ],
      ),
    );
  }
}

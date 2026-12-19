import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/cash_tab.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_anomalies_list.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_attending_list.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_control_summary_view.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_corrections_list.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_expenses_list.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_operations_list.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_sms_problems_list.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_suspicious_phones_list.dart';

/// The content of the open tab of the cash control.
class CashControlTabBody extends StatelessWidget {
  const CashControlTabBody({
    super.key,
    required this.tab,
    required this.onOpenTab,
    required this.onOpenWithoutReceipt,
  });

  final CashTab tab;
  final ValueChanged<CashTab> onOpenTab;
  final ValueChanged<int> onOpenWithoutReceipt;

  @override
  Widget build(BuildContext context) => switch (tab) {
    CashTab.summary => CashControlSummaryView(
      onOpenTab: onOpenTab,
      onOpenWithoutReceipt: onOpenWithoutReceipt,
    ),
    CashTab.operations => const CashOperationsList(),
    CashTab.corrections => const CashCorrectionsList(),
    CashTab.sms => const CashSmsProblemsList(),
    CashTab.phones => const CashSuspiciousPhonesList(),
    CashTab.attending => const CashAttendingList(),
    CashTab.anomalies => const CashAnomaliesList(),
    CashTab.expenses => const CashExpensesList(),
  };
}

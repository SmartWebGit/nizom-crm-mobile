import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_flow_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';

/// Money of the branch moved (a top-up, a refund, a cancellation, a manual line): every report of
/// the till reloads, wherever the move was made. The one list of them.
void reloadCashReports(Ref ref) {
  reloadRosters(ref);
  ref
    ..invalidate(cashFlowProvider)
    ..invalidate(dailyCashProvider)
    ..invalidate(monthlyReportProvider)
    ..invalidate(cashControlSummaryProvider)
    ..invalidate(cashOperationsProvider)
    ..invalidate(cashCorrectionsProvider)
    ..invalidate(deskCashProvider);
}

/// The students' lists that mark who has paid (`paymentState`): money or a write-off changes them.
void reloadRosters(Ref ref) => ref
  ..invalidate(cohortStudentsProvider)
  ..invalidate(cohortLeftStudentsProvider)
  ..invalidate(groupStudentsProvider);

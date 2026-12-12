import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/data/finance_repository.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_report.dart';
import 'package:nizom_crm_mobile/features/finance/domain/monthly_report.dart';

/// The day the "Till of the day" shows; today by Dushanbe at first.
class CashDayController extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = dushanbeNow();
    return DateTime(now.year, now.month, now.day);
  }

  /// A day before or after; never past today.
  void shift(int days) {
    final next = DateTime(state.year, state.month, state.day + days);
    if (!next.isAfter(build())) state = next;
  }
}

final cashDayProvider =
    NotifierProvider.autoDispose<CashDayController, DateTime>(
      CashDayController.new,
    );

/// The chosen day's till in one direction (`GET /api/Transaction/daily-report`).
final dailyCashProvider = FutureProvider.autoDispose
    .family<DailyCashReport, CashFlowType>(
      (ref, type) => ref
          .watch(financeRepositoryProvider)
          .dailyReport(
            date: ref.watch(cashDayProvider),
            type: type,
            centerId: ref.watch(centerIdFilterProvider),
          ),
    );

/// The month the monthly report shows, as its first day; this month by Dushanbe at first.
class ReportMonthController extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = dushanbeNow();
    return DateTime(now.year, now.month);
  }

  /// A month before or after; never past this one.
  void shift(int months) {
    final next = DateTime(state.year, state.month + months);
    if (!next.isAfter(build())) state = next;
  }
}

final reportMonthProvider =
    NotifierProvider.autoDispose<ReportMonthController, DateTime>(
      ReportMonthController.new,
    );

/// The chosen month's report (`GET /api/Finance/monthly-report`).
final monthlyReportProvider = FutureProvider.autoDispose<MonthlyReport>((ref) {
  final month = ref.watch(reportMonthProvider);
  return ref
      .watch(financeRepositoryProvider)
      .monthlyReport(
        year: month.year,
        month: month.month,
        centerId: ref.watch(centerIdFilterProvider),
      );
});

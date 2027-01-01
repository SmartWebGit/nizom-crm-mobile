import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cluster_groups_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/expiring_subgroup.dart';
import 'package:nizom_crm_mobile/features/desk/data/desk_repository.dart';
import 'package:nizom_crm_mobile/features/desk/domain/cash_day.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_attendance.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_lessons.dart';
import 'package:nizom_crm_mobile/features/desk/domain/debt_row.dart';
import 'package:nizom_crm_mobile/features/desk/domain/staff_birthday.dart';
import 'package:nizom_crm_mobile/features/desk/domain/upcoming_payment.dart';
import 'package:nizom_crm_mobile/features/finance/data/cash_control_repository.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/home/data/mentor_today_repository.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// How many rows a block of the staff home lists before "All".
const int deskPreviewRows = 3;

/// Today's and yesterday's money of the branch.
final deskCashProvider = FutureProvider.autoDispose<CashToday>(
  (ref) => ref.watch(deskRepositoryProvider).cashToday(),
);

/// Who came to today's lessons, and who did not.
final deskAttendanceProvider = FutureProvider.autoDispose<DayAttendance>(
  (ref) => ref.watch(deskRepositoryProvider).attendanceToday(),
);

/// The branch's lessons today with their topic and homework state.
final deskLessonsProvider = FutureProvider.autoDispose<DayLessons>(
  (ref) => ref.watch(deskRepositoryProvider).lessonsToday(),
);

/// Past lessons of the branch nobody marked held: unpaid for the teacher until someone does. For
/// staff the server gives the whole branch; lessons older than a week only staff may mark.
final deskUnmarkedProvider = FutureProvider.autoDispose<UnmarkedLessons>(
  (ref) => ref.watch(mentorTodayRepositoryProvider).unmarkedLessons(),
);

/// The month's debt totals and its first rows, for the home.
final deskDebtsProvider =
    FutureProvider.autoDispose<
      ({DebtSummary summary, PaginatedResponse<DebtRow> page})
    >(
      (ref) => ref
          .watch(deskRepositoryProvider)
          .debts(pageNumber: 1, pageSize: deskPreviewRows),
    );

/// Payments due in the next days: their sum and first rows, for the home.
final deskUpcomingProvider =
    FutureProvider.autoDispose<
      ({num totalAmount, PaginatedResponse<UpcomingPayment> page})
    >(
      (ref) => ref
          .watch(deskRepositoryProvider)
          .upcomingPayments(pageNumber: 1, pageSize: deskPreviewRows),
    );

/// What the cash control has to look at this month (the manager's home).
final deskCashAlertsProvider = FutureProvider.autoDispose<CashControlSummary>((
  ref,
) {
  final range = FinancePeriod.thisMonth.range();
  return ref
      .watch(cashControlRepositoryProvider)
      .summary(
        from: range.from,
        to: range.to,
        centerId: ref.watch(centerIdFilterProvider),
      );
});

/// Subgroups whose dates ran out or end within a week.
final deskExpiringSubgroupsProvider =
    FutureProvider.autoDispose<List<ExpiringSubgroup>>(
      (ref) => ref
          .watch(clusterGroupsRepositoryProvider)
          .expiringSubgroups(centerId: ref.watch(centerIdFilterProvider)),
    );

/// Colleagues' birthdays of the coming week.
final deskBirthdaysProvider = FutureProvider.autoDispose<List<StaffBirthday>>(
  (ref) => ref.watch(deskRepositoryProvider).birthdays(),
);

/// The month "Debtors" shows: this month by Dushanbe at first, never past it (the stepper of the
/// month report, a state of its own).
final debtorsMonthProvider =
    NotifierProvider.autoDispose<ReportMonthController, DateTime>(
      ReportMonthController.new,
    );

/// The totals of the list's first page and the month and branch they were asked for.
typedef _DebtSummaryOf = ({DateTime month, int? centerId, DebtSummary summary});

/// Filled by [DebtorsNotifier] from its first page, so the totals and the rows come from one
/// answer (one request, never out of step). Read it through [debtorsSummaryProvider].
class _DebtSummaryStore extends Notifier<_DebtSummaryOf?> {
  @override
  _DebtSummaryOf? build() => null;

  void set(DateTime month, int? centerId, DebtSummary summary) =>
      state = (month: month, centerId: centerId, summary: summary);
}

final _debtSummaryStore =
    NotifierProvider.autoDispose<_DebtSummaryStore, _DebtSummaryOf?>(
      _DebtSummaryStore.new,
    );

/// The chosen month's totals (how many owe and how much), for the title of "Debtors"; `null`
/// while the month or branch shown is not the one they were counted for.
final debtorsSummaryProvider = Provider.autoDispose<DebtSummary?>((ref) {
  final saved = ref.watch(_debtSummaryStore);
  final current =
      saved != null &&
      saved.month == ref.watch(debtorsMonthProvider) &&
      saved.centerId == ref.watch(centerIdFilterProvider);
  return current ? saved.summary : null;
});

/// Every debt row of the chosen month, page by page ("All debtors").
class DebtorsNotifier extends PagedNotifier<DebtRow> {
  @override
  Future<PagedState<DebtRow>> build() {
    ref.watch(debtorsMonthProvider); // another month reloads from page 1
    ref.watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<DebtRow>> fetchPage(
    int pageNumber,
    int pageSize,
  ) async {
    final month = ref.read(debtorsMonthProvider);
    final centerId = ref.read(centerIdFilterProvider);
    final result = await ref
        .read(deskRepositoryProvider)
        .debts(
          pageNumber: pageNumber,
          pageSize: pageSize,
          month: month,
          centerId: centerId,
        );
    if (pageNumber == 1 && ref.mounted) {
      ref.read(_debtSummaryStore.notifier).set(month, centerId, result.summary);
    }
    return result.page;
  }
}

final debtorsProvider =
    AsyncNotifierProvider.autoDispose<DebtorsNotifier, PagedState<DebtRow>>(
      DebtorsNotifier.new,
    );

typedef _UpcomingSummaryOf = ({
  int? centerId,
  int totalRecords,
  num totalAmount,
});

class _UpcomingSummaryStore extends Notifier<_UpcomingSummaryOf?> {
  @override
  _UpcomingSummaryOf? build() => null;

  void set(int? centerId, int totalRecords, num totalAmount) => state = (
    centerId: centerId,
    totalRecords: totalRecords,
    totalAmount: totalAmount,
  );
}

final _upcomingSummaryStore =
    NotifierProvider.autoDispose<_UpcomingSummaryStore, _UpcomingSummaryOf?>(
      _UpcomingSummaryStore.new,
    );

/// Summary of the first page of "Due this week" for the active branch filter, avoiding a duplicate
/// request on [UpcomingPaymentsScreen].
final upcomingSummaryProvider =
    Provider.autoDispose<({int totalRecords, num totalAmount})?>((ref) {
      final saved = ref.watch(_upcomingSummaryStore);
      if (saved == null ||
          saved.centerId != ref.watch(centerIdFilterProvider)) {
        return null;
      }
      return (totalRecords: saved.totalRecords, totalAmount: saved.totalAmount);
    });

/// Every payment due in the next days, page by page ("All coming payments").
class UpcomingPaymentsNotifier extends PagedNotifier<UpcomingPayment> {
  @override
  Future<PagedState<UpcomingPayment>> build() {
    ref.watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<UpcomingPayment>> fetchPage(
    int pageNumber,
    int pageSize,
  ) async {
    final centerId = ref.read(centerIdFilterProvider);
    final result = await ref
        .read(deskRepositoryProvider)
        .upcomingPayments(
          pageNumber: pageNumber,
          pageSize: pageSize,
          centerId: centerId,
        );
    if (pageNumber == 1 && ref.mounted) {
      ref
          .read(_upcomingSummaryStore.notifier)
          .set(centerId, result.page.totalRecords, result.totalAmount);
    }
    return result.page;
  }
}

final upcomingPaymentsProvider =
    AsyncNotifierProvider.autoDispose<
      UpcomingPaymentsNotifier,
      PagedState<UpcomingPayment>
    >(UpcomingPaymentsNotifier.new);

/// The Excel file of the debtors on screen: the chosen month's every debtor.
final exportDebtorsProvider = Provider<Future<ExcelFile> Function()>(
  (ref) =>
      () => ref
          .read(deskRepositoryProvider)
          .exportDebts(
            month: ref.read(debtorsMonthProvider),
            centerId: ref.read(centerIdFilterProvider),
          ),
);

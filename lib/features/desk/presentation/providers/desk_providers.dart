import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/desk/data/desk_repository.dart';
import 'package:nizom_crm_mobile/features/desk/domain/cash_day.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_attendance.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_lessons.dart';
import 'package:nizom_crm_mobile/features/desk/domain/debt_row.dart';
import 'package:nizom_crm_mobile/features/desk/domain/upcoming_payment.dart';
import 'package:nizom_crm_mobile/features/home/data/mentor_today_repository.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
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

/// Every debt row of the month, page by page ("All debtors").
class DebtorsNotifier extends PagedNotifier<DebtRow> {
  @override
  Future<PagedState<DebtRow>> build() => loadFirstPage();

  @override
  Future<PaginatedResponse<DebtRow>> fetchPage(
    int pageNumber,
    int pageSize,
  ) async {
    final result = await ref
        .read(deskRepositoryProvider)
        .debts(pageNumber: pageNumber, pageSize: pageSize);
    return result.page;
  }
}

final debtorsProvider =
    AsyncNotifierProvider.autoDispose<DebtorsNotifier, PagedState<DebtRow>>(
      DebtorsNotifier.new,
    );

/// Every payment due in the next days, page by page ("All coming payments").
class UpcomingPaymentsNotifier extends PagedNotifier<UpcomingPayment> {
  @override
  Future<PagedState<UpcomingPayment>> build() => loadFirstPage();

  @override
  Future<PaginatedResponse<UpcomingPayment>> fetchPage(
    int pageNumber,
    int pageSize,
  ) async {
    final result = await ref
        .read(deskRepositoryProvider)
        .upcomingPayments(pageNumber: pageNumber, pageSize: pageSize);
    return result.page;
  }
}

final upcomingPaymentsProvider =
    AsyncNotifierProvider.autoDispose<
      UpcomingPaymentsNotifier,
      PagedState<UpcomingPayment>
    >(UpcomingPaymentsNotifier.new);

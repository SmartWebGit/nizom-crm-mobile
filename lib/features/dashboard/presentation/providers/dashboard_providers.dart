import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/dashboard/data/dashboard_repository.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/classroom_timeline.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/course_income.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/group_attendance.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/money_day.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/monthly_trend.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/payment_status.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_lessons.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';

/// The day a dashboard screen shows; today by Dushanbe at first. Without [allowFuture] there is no
/// step past today (attendance of a coming day is empty).
class DashboardDayController extends Notifier<DateTime> {
  DashboardDayController({this.allowFuture = true});

  final bool allowFuture;

  DateTime get _today {
    final now = dushanbeNow();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  DateTime build() => _today;

  bool get canGoForward => allowFuture || state.isBefore(_today);

  void shift(int days) =>
      pick(DateTime(state.year, state.month, state.day + days));

  /// Any day; past today only with [allowFuture].
  void pick(DateTime day) {
    final next = DateTime(day.year, day.month, day.day);
    if (allowFuture || !next.isAfter(_today)) state = next;
  }
}

/// The day of "Attendance of the day".
final journalDayProvider =
    NotifierProvider.autoDispose<DashboardDayController, DateTime>(
      () => DashboardDayController(allowFuture: false),
    );

/// The day of "Topics and homework".
final lessonsDayProvider =
    NotifierProvider.autoDispose<DashboardDayController, DateTime>(
      DashboardDayController.new,
    );

/// The day of "Rooms of the day".
final scheduleDayProvider =
    NotifierProvider.autoDispose<DashboardDayController, DateTime>(
      DashboardDayController.new,
    );

/// The period of "Money by day": this month at first.
class MoneyPeriodController extends Notifier<FinancePeriod> {
  @override
  FinancePeriod build() => FinancePeriod.thisMonth;

  void set(FinancePeriod period) => state = period;
}

final moneyPeriodProvider =
    NotifierProvider.autoDispose<MoneyPeriodController, FinancePeriod>(
      MoneyPeriodController.new,
    );

/// The chosen period's days with money.
final moneyDaysProvider = FutureProvider.autoDispose<List<MoneyDay>>((ref) {
  final range = ref.watch(moneyPeriodProvider).range();
  return ref
      .watch(dashboardRepositoryProvider)
      .moneyDays(
        from: range.from,
        to: range.to,
        centerId: ref.watch(centerIdFilterProvider),
      );
});

/// The month of the payments and courses blocks: this month at first, never past it (the same
/// stepper as the month report, a state of its own).
final dashboardMonthProvider =
    NotifierProvider.autoDispose<ReportMonthController, DateTime>(
      ReportMonthController.new,
    );

/// Payment status of the chosen month.
final paymentStatusProvider = FutureProvider.autoDispose<PaymentStatus>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .paymentStatus(
        month: ref.watch(dashboardMonthProvider),
        centerId: ref.watch(centerIdFilterProvider),
      ),
);

/// Courses of the chosen month, the biggest expected income first.
final courseIncomeProvider = FutureProvider.autoDispose<List<CourseIncome>>((
  ref,
) async {
  final courses = await ref
      .watch(dashboardRepositoryProvider)
      .courseIncome(
        month: ref.watch(dashboardMonthProvider),
        centerId: ref.watch(centerIdFilterProvider),
      );
  return [...courses]..sort((a, b) => b.expected.compareTo(a.expected));
});

/// How many months "How we grow" shows: 6, 12 or 24.
class TrendRangeController extends Notifier<int> {
  @override
  int build() => 12;

  void set(int months) => state = months;
}

final trendRangeProvider =
    NotifierProvider.autoDispose<TrendRangeController, int>(
      TrendRangeController.new,
    );

/// The last 24 months, loaded once; the range is cut on the phone.
final monthlyTrendsProvider = FutureProvider.autoDispose<List<MonthlyTrend>>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .monthlyTrends(centerId: ref.watch(centerIdFilterProvider)),
);

/// The course "Attendance of the day" is narrowed to; `null` is every course.
class AttendanceCourseController extends Notifier<int?> {
  @override
  int? build() => null;

  void set(int? courseId) => state = courseId;
}

final attendanceCourseProvider =
    NotifierProvider.autoDispose<AttendanceCourseController, int?>(
      AttendanceCourseController.new,
    );

/// The chosen day's attendance by group.
final groupAttendanceProvider = FutureProvider.autoDispose<DayGroupAttendance>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .groupAttendance(
        date: ref.watch(journalDayProvider),
        courseId: ref.watch(attendanceCourseProvider),
        centerId: ref.watch(centerIdFilterProvider),
      ),
);

/// The chosen day's lessons with their topic and homework state.
final dashboardLessonsProvider = FutureProvider.autoDispose<DayLessons>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .dayLessons(
        date: ref.watch(lessonsDayProvider),
        centerId: ref.watch(centerIdFilterProvider),
      ),
);

/// The chosen day's rooms and lessons.
final classroomTimelineProvider = FutureProvider.autoDispose<ClassroomTimeline>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .timeline(
        date: ref.watch(scheduleDayProvider),
        centerId: ref.watch(centerIdFilterProvider),
      ),
);

/// The Excel files of the dashboard screens, for what is on screen now.
class DashboardActions {
  DashboardActions(this._ref);

  final Ref _ref;

  int? get _centerId => _ref.read(centerIdFilterProvider);

  Future<ExcelFile> exportMoneyDays() {
    final range = _ref.read(moneyPeriodProvider).range();
    return _ref
        .read(dashboardRepositoryProvider)
        .exportMoneyDays(from: range.from, to: range.to, centerId: _centerId);
  }

  Future<ExcelFile> exportPaymentStatus() => _ref
      .read(dashboardRepositoryProvider)
      .exportPaymentStatus(
        month: _ref.read(dashboardMonthProvider),
        centerId: _centerId,
      );

  Future<ExcelFile> exportAttendance() => _ref
      .read(dashboardRepositoryProvider)
      .exportAttendance(
        date: _ref.read(journalDayProvider),
        courseId: _ref.read(attendanceCourseProvider),
        centerId: _centerId,
      );
}

final dashboardActionsProvider = Provider<DashboardActions>(
  DashboardActions.new,
);

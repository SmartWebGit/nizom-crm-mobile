import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/platform/app_returns_provider.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidates_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_groups_list_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/my_group_ids_provider.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/providers/employees_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_card_stats_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_list_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/my_groups_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentors_providers.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/parent/presentation/providers/parent_providers.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/my_students_provider.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/providers/subscription_status_provider.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/providers/timesheet_providers.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/providers/unmarked_providers.dart';

/// Short window blocking duplicate Home invalidation bursts when flicking rapidly between tabs,
/// while still refreshing after real work in another section (e.g. marking a journal).
const _homeRefreshThrottle = Duration(seconds: 4);

/// Tracks the last Home refresh per signed-in session (resets on account switch and across tests).
final _homeRefreshWatchProvider = Provider<Stopwatch>((ref) {
  ref.watch(currentUserProvider.select((user) => user?.id));
  return Stopwatch();
});

/// A section stays alive while the person is elsewhere, so its numbers would go stale (a journal
/// filled in "Groups" is still "not filled" on "Today"). The bar calls this when it opens a
/// section: the old data stays on screen while the new one loads, scroll and filters stay (a long
/// list reads the pages on screen again, `PagedNotifier`).
void refreshSection(WidgetRef ref, String path, {bool force = false}) {
  switch (path) {
    case AppRoutes.home:
      final watch = ref.read(_homeRefreshWatchProvider);
      if (!force && watch.isRunning && watch.elapsed < _homeRefreshThrottle) {
        return;
      }
      watch
        ..reset()
        ..start();
      ref
        ..invalidate(mentorDashboardProvider)
        ..invalidate(studentUpcomingLessonsProvider)
        ..invalidate(studentRecentLessonsProvider)
        ..invalidate(studentWalletAccountProvider)
        ..invalidate(studentPaymentSummaryProvider)
        ..invalidate(studentStudySummaryProvider)
        ..invalidate(studentCommentsProvider)
        ..invalidate(deskCashProvider)
        ..invalidate(deskAttendanceProvider)
        ..invalidate(deskLessonsProvider)
        ..invalidate(deskUnmarkedProvider)
        ..invalidate(deskDebtsProvider)
        ..invalidate(deskUpcomingProvider)
        ..invalidate(deskNewCandidatesProvider)
        ..invalidate(deskCashAlertsProvider)
        ..invalidate(deskExpiringSubgroupsProvider)
        ..invalidate(deskBirthdaysProvider)
        ..invalidate(attentionProvider)
        ..invalidate(parentChildrenProvider)
        ..invalidate(notificationsProvider)
        ..invalidate(unreadNotificationsCountProvider)
        ..invalidate(subscriptionStatusProvider)
        ..invalidate(unmarkedCountProvider);
    case AppRoutes.more:
      ref.invalidate(unmarkedCountProvider);
    case AppRoutes.studentSchedule:
      ref.invalidate(studentUpcomingLessonsProvider);
    case AppRoutes.groups:
      // A student's list is one short request: it reloads (a new group appears).
      ref
        ..invalidate(groupsListProvider)
        ..invalidate(journalGridProvider)
        ..invalidate(groupCardStatsProvider)
        ..invalidate(myGroupsProvider);
    case AppRoutes.students:
      ref.invalidate(myStudentsProvider);
    case AppRoutes.clusterGroups:
      ref
        ..invalidate(clusterGroupsListProvider)
        ..invalidate(clusterGroupDetailProvider)
        ..invalidate(myGroupIdsProvider)
        ..invalidate(journalGridProvider);
    case AppRoutes.mySalary:
      ref.invalidate(mentorPayrollProvider);
    case AppRoutes.profile:
      ref.invalidate(userProfileProvider);
  }
}

/// The app is back after a while: the section on screen asks again, and so do the open cards, the
/// day's lessons and the money. Every long list hears of it by itself (`PagedNotifier`).
void refreshOnReturn(WidgetRef ref, String? path) {
  if (path != null) refreshSection(ref, path, force: true);
  ref.read(appReturnsProvider.notifier).add();
  ref
    ..invalidate(groupDetailProvider)
    ..invalidate(groupStudentsProvider)
    ..invalidate(cohortStudentsProvider)
    ..invalidate(cohortLeftStudentsProvider)
    ..invalidate(studentDetailProvider)
    ..invalidate(studentGroupsOverviewProvider)
    ..invalidate(studentPaymentSummaryProvider)
    ..invalidate(studentWalletAccountProvider)
    ..invalidate(mentorDetailProvider)
    ..invalidate(mentorOverviewProvider)
    ..invalidate(employeeDetailProvider)
    ..invalidate(taskDetailProvider)
    ..invalidate(taskCommentsProvider)
    ..invalidate(dashboardLessonsProvider)
    ..invalidate(timesheetProvider)
    ..invalidate(salaryCloseProvider)
    ..invalidate(payrollRecordProvider)
    ..invalidate(cashControlSummaryProvider)
    ..invalidate(dailyCashProvider)
    ..invalidate(monthlyReportProvider);
}

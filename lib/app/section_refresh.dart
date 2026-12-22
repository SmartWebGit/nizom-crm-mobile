import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidates_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/my_group_ids_provider.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_card_stats_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/my_groups_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/providers/subscription_status_provider.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/providers/unmarked_providers.dart';

/// A section stays alive while the person is elsewhere, so its numbers would go stale (a journal
/// filled in "Groups" is still "not filled" on "Today"). The bar calls this when it opens a
/// section: the old data stays on screen while the new one loads, scroll and filters stay.
///
/// The lists of groups and of clusters are not reloaded: that would drop the loaded pages and the
/// scroll position. Pull to refresh does it.
void refreshSection(WidgetRef ref, String path) {
  switch (path) {
    case AppRoutes.home:
      ref
        ..invalidate(mentorDashboardProvider)
        ..invalidate(studentUpcomingLessonsProvider)
        ..invalidate(studentRecentLessonsProvider)
        ..invalidate(studentWalletAccountProvider)
        ..invalidate(studentPaymentSummaryProvider)
        ..invalidate(deskCashProvider)
        ..invalidate(deskAttendanceProvider)
        ..invalidate(deskLessonsProvider)
        ..invalidate(deskUnmarkedProvider)
        ..invalidate(deskDebtsProvider)
        ..invalidate(deskUpcomingProvider)
        ..invalidate(deskNewCandidatesProvider)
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
        ..invalidate(journalGridProvider)
        ..invalidate(groupCardStatsProvider)
        ..invalidate(myGroupsProvider);
    case AppRoutes.clusterGroups:
      ref
        ..invalidate(clusterGroupDetailProvider)
        ..invalidate(myGroupIdsProvider)
        ..invalidate(journalGridProvider);
    case AppRoutes.mySalary:
      ref.invalidate(mentorPayrollProvider);
    case AppRoutes.profile:
      ref.invalidate(userProfileProvider);
  }
}

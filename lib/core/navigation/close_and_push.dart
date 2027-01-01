import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';

const _shellRoots = {
  AppRoutes.home,
  AppRoutes.groups,
  AppRoutes.students,
  AppRoutes.clusterGroups,
  AppRoutes.mySalary,
  AppRoutes.studentSchedule,
  AppRoutes.more,
  AppRoutes.profile,
};

/// Opens [location], a screen with the bottom bar, from a screen that covers the bar
/// (notifications, the week's schedule): the covering screen closes first.
///
/// Shell root tabs switch directly via `router.go` so they are never pushed as duplicate stacks.
void closeAndPush(GoRouter router, String location) {
  final path = Uri.tryParse(location)?.path ?? location;
  if (_shellRoots.contains(path)) return router.go(location);
  if (router.canPop()) router.pop();
  router.push(location);
}

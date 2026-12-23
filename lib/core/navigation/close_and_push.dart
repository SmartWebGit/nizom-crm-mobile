import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';

/// Opens [location], a screen with the bottom bar, from a screen that covers the bar
/// (notifications, the week's schedule): the covering screen closes first.
///
/// A plain `push` from there would open [location] over the covering screen, without the bar
/// (`overBarPath`); this one is for a list that has done its work. "Back" from [location] returns
/// to the section the covering screen was opened from. The home is not put over anything: it opens
/// as it is.
void closeAndPush(GoRouter router, String location) {
  if (location == AppRoutes.home) return router.go(location);
  if (router.canPop()) router.pop();
  router.push(location);
}

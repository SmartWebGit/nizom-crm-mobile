import 'package:go_router/go_router.dart';

/// Opens [location], a screen with the bottom bar, from a screen that covers the bar
/// (notifications, the week's schedule): the covering screen closes first.
///
/// A plain `push` from there would put a second copy of the bar's shell on top of the first one,
/// and Flutter refuses that (`!keyReservation.contains(key)`). "Back" from [location] returns to
/// the section the covering screen was opened from.
void closeAndPush(GoRouter router, String location) {
  if (router.canPop()) router.pop();
  router.push(location);
}

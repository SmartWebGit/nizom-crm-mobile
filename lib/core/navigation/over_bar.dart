import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';

/// Where an inner screen of a section (a group, its journal, a mentor's cluster group) opens when
/// it is asked for from a screen that covers the bottom bar (a course, the unmarked lessons, an
/// SMS), or `null` when [location] opens as it is. [navigation]: what the router is doing now
/// (`routeInformationProvider.value.state`).
///
/// These screens live in the frame with the bar, and the frame can be on the phone's screen only
/// once: pushed over a covering screen it would come a second time, which the navigator refuses
/// (`!keyReservation.contains(key)`). So each of them has a twin without the bar under
/// [AppRoutes.overBar], and "back" returns to the covering screen.
String? overBarPath(Uri location, Object? navigation) {
  final segments = location.pathSegments;
  if (segments.length < 2 || int.tryParse(segments[1]) == null) return null;
  final section = '/${segments.first}';
  if (section != AppRoutes.groups && section != AppRoutes.clusterGroups) {
    return null;
  }
  if (!_barIsCovered(navigation)) return null;
  return location
      .replace(path: '${AppRoutes.overBar}${location.path}')
      .toString();
}

/// The path whose rules a twin follows: `/over/groups/5` is `/groups/5` for the roles.
String withoutOverBar(String path) => path.startsWith('${AppRoutes.overBar}/')
    ? path.substring(AppRoutes.overBar.length)
    : path;

/// Whether a screen is being pushed on top of one that covers the bar.
bool _barIsCovered(Object? navigation) {
  if (navigation is! RouteInformationState ||
      navigation.type != NavigatingType.push) {
    return false;
  }
  final below = navigation.baseRouteMatchList?.matches ?? const [];
  return below.isNotEmpty &&
      below.last is! ShellRouteMatch &&
      below.any((match) => match is ShellRouteMatch);
}

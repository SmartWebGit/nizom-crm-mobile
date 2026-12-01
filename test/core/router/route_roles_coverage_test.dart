import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/permissions/route_roles.dart';
import 'package:nizom_crm_mobile/core/router/app_router.dart';

/// Every full path the app registers in the router, nested routes and shell branches included.
Set<String> _registeredPaths(List<RouteBase> routes, [String parent = '']) {
  final paths = <String>{};
  for (final route in routes) {
    if (route is GoRoute) {
      final full = route.path.startsWith('/')
          ? route.path
          : '$parent/${route.path}';
      paths.add(full);
      paths.addAll(_registeredPaths(route.routes, full));
    } else if (route is StatefulShellRoute) {
      for (final branch in route.branches) {
        paths.addAll(_registeredPaths(branch.routes, parent));
      }
    } else if (route is ShellRoute) {
      paths.addAll(_registeredPaths(route.routes, parent));
    }
  }
  return paths;
}

/// Routes that are open to every signed-in role on purpose, with the reason. The list is checked too:
/// a route that gets a rule in routeRoles, or that is gone from the router, must leave this list.
const openOnPurpose = <String, String>{
  '/': 'home: the start screen of every role',
  '/splash': 'the start-up screen, before sign-in',
  '/login': 'anonymous: the redirect sends a signed-in user away',
  '/forgot-password': 'anonymous: password reset',
  '/profile': 'the own profile of every role',
  '/groups/:id/students/:studentId': 'the screen checks the role itself (app_router.dart, "the screen checks the role")',
  '/ui-kit': 'registered in debug builds only',
};

/// Known gaps: open to every signed-in role, but they should not be. The screen does not check the role
/// and the rule is not in routeRoles yet (routeRoles is generated from the web, so the rule has to be added
/// to the web first). This list may only shrink: a fixed route must leave it.
const knownUngated = <String, String>{
  '/profile/cabinet':
      'the student cabinet: no role check in StudentCabinetScreen',
  '/profile/schedule':
      'the mentor schedule: no role check in MentorScheduleScreen',
};

void main() {
  test('every registered route is gated in routeRoles or open on purpose; the known gaps only shrink', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final paths = _registeredPaths(
      container.read(routerProvider).configuration.routes,
    );
    expect(
      paths,
      isNotEmpty,
      reason: 'the walk found no routes: the test itself is broken',
    );

    final decided = {...openOnPurpose.keys, ...knownUngated.keys};
    final undecided =
        paths
            .where(
              (path) =>
                  !routeRoles.containsKey(path) && !decided.contains(path),
            )
            .toList()
          ..sort();
    expect(
      undecided,
      isEmpty,
      reason: 'a new route: add it to routeRoles (sync_permissions.py from the web) or to openOnPurpose here',
    );

    final stale = [
      for (final path in decided)
        if (routeRoles.containsKey(path) || !paths.contains(path)) path,
    ]..sort();
    expect(
      stale,
      isEmpty,
      reason: 'these are gated now or no longer registered: remove them from openOnPurpose / knownUngated',
    );
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/navigation/over_bar.dart';
import 'package:nizom_crm_mobile/core/permissions/mobile_route_roles.dart';
import 'package:nizom_crm_mobile/core/permissions/route_roles.dart';
import 'package:nizom_crm_mobile/core/router/app_router.dart';

/// Every full path the app registers in the router, nested routes and shell branches included. A twin
/// of a section's screen (`/over/groups/:id`) counts as that screen: the redirect checks its rule.
Set<String> _registeredPaths(List<RouteBase> routes, [String parent = '']) {
  final paths = <String>{};
  for (final route in routes) {
    if (route is GoRoute) {
      final full = route.path.startsWith('/')
          ? route.path
          : '$parent/${route.path}';
      paths.add(withoutOverBar(full));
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
  '/language': 'before sign-in: the language choice on a new phone',
  '/login': 'anonymous: the redirect sends a signed-in user away',
  '/parent-login': 'anonymous: parent SMS-code sign-in',
  '/forgot-password': 'anonymous: password reset',
  '/profile': 'the own profile of every role',
  '/groups/:id/students/:studentId': 'the screen checks the role itself (app_router.dart, "the screen checks the role")',
  '/ui-kit': 'registered in debug builds only',
};

void main() {
  final container = ProviderContainer();
  tearDownAll(container.dispose);
  final paths = _registeredPaths(
    container.read(routerProvider).configuration.routes,
  );

  // A web rule ending in `/*` (`/dashboard/*`) gates every path under it.
  bool underWildcard(String path) => routeRoles.keys.any(
    (rule) =>
        rule.endsWith('/*') &&
        path.startsWith(rule.substring(0, rule.length - 1)),
  );

  bool gated(String path) =>
      routeRoles.containsKey(path) ||
      mobileRouteRoles.containsKey(path) ||
      underWildcard(path);

  test('the walk finds the routes', () {
    expect(
      paths,
      isNotEmpty,
      reason: 'the walk found no routes: the test itself is broken',
    );
  });

  test('every registered route is gated or open on purpose', () {
    final undecided =
        paths
            .where((path) => !gated(path) && !openOnPurpose.containsKey(path))
            .toList()
          ..sort();
    expect(
      undecided,
      isEmpty,
      reason:
          'a new route: add it to routeRoles (from the web), mobileRouteRoles (mobile only) '
          'or openOnPurpose here',
    );
  });

  test('the open list holds only open, registered routes', () {
    final stale = [
      for (final path in openOnPurpose.keys)
        if (gated(path) || !paths.contains(path)) path,
    ]..sort();
    expect(
      stale,
      isEmpty,
      reason: 'gated now or gone from the router: remove from openOnPurpose',
    );
  });

  test(
    'a mobile-only rule is for a registered route the web has no rule for',
    () {
      final wrong = [
        for (final path in mobileRouteRoles.keys)
          if (routeRoles.containsKey(path) || !paths.contains(path)) path,
      ]..sort();
      expect(
        wrong,
        isEmpty,
        reason: 'the web has a rule now, or the route is gone: remove it from mobileRouteRoles',
      );
    },
  );
}

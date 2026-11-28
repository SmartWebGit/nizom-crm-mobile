import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/navigation/tab_direction.dart';
import 'package:nizom_crm_mobile/core/router/tab_page.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

Widget _app({bool disableAnimations = false}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (_, state) => tabPage(state, const Text('home')),
      ),
      GoRoute(
        path: '/profile',
        pageBuilder: (_, state) => tabPage(state, const Text('profile')),
      ),
    ],
  );
  return MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: MaterialApp.router(routerConfig: router),
  );
}

/// Switches to "profile" and stops halfway through the motion.
Future<void> _switchHalfway(WidgetTester tester) async {
  GoRouter.of(tester.element(find.text('home'))).go('/profile');
  await tester.pump();
  await tester.pump(AppMotion.tab ~/ 2);
}

double _left(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dx;

void main() {
  tearDown(() => TabDirection.value = 1);

  testWidgets('a section further along the bar comes in from the right', (
    tester,
  ) async {
    TabDirection.between(0, 2);
    await tester.pumpWidget(_app());
    await _switchHalfway(tester);

    expect(find.byType(TabSlideTransition), findsWidgets);
    expect(_left(tester, 'profile'), greaterThan(0));

    await tester.pumpAndSettle();
    expect(find.text('profile'), findsOneWidget);
    expect(find.text('home'), findsNothing);
    expect(_left(tester, 'profile'), 0);
  });

  testWidgets('a section behind comes in from the left', (tester) async {
    TabDirection.between(2, 0);
    await tester.pumpWidget(_app());
    await _switchHalfway(tester);

    expect(_left(tester, 'profile'), lessThan(0));
    await tester.pumpAndSettle();
  });

  testWidgets('with "remove animations" the tab switches without sliding', (
    tester,
  ) async {
    await tester.pumpWidget(_app(disableAnimations: true));
    await _switchHalfway(tester);

    expect(find.byType(TabSlideTransition), findsNothing);
    expect(_left(tester, 'profile'), 0);
    await tester.pumpAndSettle();
  });
}

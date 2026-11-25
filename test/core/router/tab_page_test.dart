import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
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

void main() {
  testWidgets('switching tabs fades through', (tester) async {
    await tester.pumpWidget(_app());
    GoRouter.of(tester.element(find.text('home'))).go('/profile');
    await tester.pump();
    await tester.pump(AppMotion.tab ~/ 2);

    expect(find.byType(FadeThroughTransition), findsWidgets);

    await tester.pumpAndSettle();
    expect(find.text('profile'), findsOneWidget);
    expect(find.text('home'), findsNothing);
  });

  testWidgets('with "remove animations" the tab switches without a fade', (
    tester,
  ) async {
    await tester.pumpWidget(_app(disableAnimations: true));
    GoRouter.of(tester.element(find.text('home'))).go('/profile');
    await tester.pump();

    expect(find.byType(FadeThroughTransition), findsNothing);
  });
}

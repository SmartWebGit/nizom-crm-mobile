import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

void main() {
  testWidgets(
    'opens on the root navigator, above a nested one (the tab shell)',
    (tester) async {
      final rootKey = GlobalKey<NavigatorState>();
      late BuildContext innerContext;
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: rootKey,
          home: Scaffold(
            body: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (context) {
                  innerContext = context;
                  return const SizedBox.expand();
                },
              ),
            ),
            bottomNavigationBar: const SizedBox(
              height: 80,
              child: Text('tabs'),
            ),
          ),
        ),
      );

      unawaited(
        showAppSheet<void>(innerContext, builder: (_) => const Text('sheet')),
      );
      await tester.pumpAndSettle();

      // The sheet lives in the root navigator, so the tab bar is never drawn over it.
      final sheetRoute = ModalRoute.of(tester.element(find.text('sheet')))!;
      expect(sheetRoute.navigator, rootKey.currentState);
    },
  );
}

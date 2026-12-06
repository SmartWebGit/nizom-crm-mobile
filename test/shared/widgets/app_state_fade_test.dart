import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_state_fade.dart';

Widget _host(String state, String text, {bool disableAnimations = false}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(
        body: AppStateFade(state: state, child: Text(text)),
      ),
    ),
  );
}

void main() {
  testWidgets('a new state cross-fades: both are on screen mid-way', (
    tester,
  ) async {
    await tester.pumpWidget(_host('loading', 'skeleton'));
    await tester.pumpWidget(_host('data', 'content'));
    await tester.pump(AppMotion.base ~/ 2);

    expect(find.text('skeleton'), findsOneWidget);
    expect(find.text('content'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('skeleton'), findsNothing);
    expect(find.text('content'), findsOneWidget);
  });

  testWidgets('the same state with new content does not fade', (tester) async {
    await tester.pumpWidget(_host('data', 'old'));
    await tester.pumpWidget(_host('data', 'new'));

    expect(find.text('old'), findsNothing);
    expect(find.text('new'), findsOneWidget);
  });

  testWidgets('system "remove animations" switches at once', (tester) async {
    await tester.pumpWidget(
      _host('loading', 'skeleton', disableAnimations: true),
    );
    await tester.pumpWidget(_host('data', 'content', disableAnimations: true));
    await tester.pump();

    expect(find.text('skeleton'), findsNothing);
    expect(find.text('content'), findsOneWidget);
  });
}

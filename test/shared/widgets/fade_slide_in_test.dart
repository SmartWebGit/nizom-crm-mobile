import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/shared/widgets/fade_slide_in.dart';

Widget _host({required int index, bool disableAnimations = false}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(
        body: FadeSlideIn(index: index, child: const Text('row')),
      ),
    ),
  );
}

double _opacity(WidgetTester tester) =>
    tester.widget<Opacity>(find.byType(Opacity)).opacity;

void main() {
  testWidgets('a first row starts transparent and ends fully visible', (
    tester,
  ) async {
    await tester.pumpWidget(_host(index: 0));
    expect(_opacity(tester), lessThan(1));

    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
    expect(find.text('row'), findsOneWidget);
  });

  testWidgets('rows past the cascade are shown at once', (tester) async {
    await tester.pumpWidget(_host(index: AppMotion.staggerCount));
    expect(find.byType(Opacity), findsNothing);
    expect(find.text('row'), findsOneWidget);
  });

  testWidgets('system "remove animations" shows the row at once', (
    tester,
  ) async {
    await tester.pumpWidget(_host(index: 0, disableAnimations: true));
    expect(find.byType(Opacity), findsNothing);
    expect(find.text('row'), findsOneWidget);
  });
}

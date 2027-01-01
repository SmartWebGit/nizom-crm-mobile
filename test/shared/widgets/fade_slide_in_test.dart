import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/shared/widgets/fade_slide_in.dart';
import 'package:nizom_crm_mobile/shared/widgets/list_entrance.dart';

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

Finder _rowFade() => find.descendant(
  of: find.byType(FadeSlideIn),
  matching: find.byType(FadeTransition),
);

double _opacity(WidgetTester tester) =>
    tester.widget<FadeTransition>(_rowFade()).opacity.value;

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
    expect(_rowFade(), findsNothing);
    expect(find.text('row'), findsOneWidget);
  });

  testWidgets('system "remove animations" shows the row at once', (
    tester,
  ) async {
    await tester.pumpWidget(_host(index: 0, disableAnimations: true));
    expect(_rowFade(), findsNothing);
    expect(find.text('row'), findsOneWidget);
  });

  testWidgets('inside a list, a row built after the entrance appears at once', (
    tester,
  ) async {
    var showRow = false;
    late StateSetter setState;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListEntrance(
            child: StatefulBuilder(
              builder: (context, set) {
                setState = set;
                return showRow
                    ? const FadeSlideIn(index: 0, child: Text('row'))
                    : const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );

    // The row comes back (as if scrolled into view again) after the list's entrance is over.
    await tester.pump(AppMotion.listEntrance + const Duration(milliseconds: 1));
    setState(() => showRow = true);
    await tester.pump();

    expect(_rowFade(), findsNothing);
    expect(find.text('row'), findsOneWidget);
  });

  testWidgets('inside a list, a row built during the entrance still fades in', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ListEntrance(child: FadeSlideIn(index: 0, child: Text('row'))),
        ),
      ),
    );
    expect(_opacity(tester), lessThan(1));
    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
  });
}

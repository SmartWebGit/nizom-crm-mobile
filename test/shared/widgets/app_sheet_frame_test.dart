import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

import '../../support/test_app.dart';

/// The frame at the bottom of the screen, on a Material surface, as a sheet sits.
Widget _sheet(Widget frame, {double keyboard = 0}) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(viewInsets: EdgeInsets.only(bottom: keyboard)),
    // A real sheet is a Material surface; fields need one above them.
    child: Material(
      child: Align(alignment: Alignment.bottomCenter, child: frame),
    ),
  ),
);

void main() {
  testWidgets('standard header, the body and the footer', (tester) async {
    await pumpApp(
      tester,
      _sheet(
        const AppSheetFrame(
          title: 'Unplanned lesson',
          subtitle: 'Outside the schedule',
          footer: Text('Save'),
          child: Text('Body'),
        ),
      ),
      scaffold: false,
    );
    expect(find.byType(AppSheetHeader), findsOneWidget);
    expect(find.text('Unplanned lesson'), findsOneWidget);
    expect(find.text('Outside the schedule'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('a custom header replaces the standard one', (tester) async {
    await pumpApp(
      tester,
      _sheet(
        const AppSheetFrame(header: Text('‹ Nigina ›'), child: Text('Body')),
      ),
      scaffold: false,
    );
    expect(find.byType(AppSheetHeader), findsNothing);
    expect(find.text('‹ Nigina ›'), findsOneWidget);
  });

  testWidgets('a long body scrolls, the header and the footer stay on screen', (
    tester,
  ) async {
    await pumpApp(
      tester,
      _sheet(
        const AppSheetFrame(
          title: 'Long',
          footer: Text('Save'),
          child: SizedBox(height: 3000, child: Text('Body')),
        ),
      ),
      scaffold: false,
    );
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(tester.getRect(find.text('Long')).top, greaterThanOrEqualTo(0));
    expect(
      tester.getRect(find.text('Save')).bottom,
      lessThanOrEqualTo(screen.height),
    );
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('the footer rises above the keyboard', (tester) async {
    const keyboard = 300.0;
    await pumpApp(
      tester,
      _sheet(
        const AppSheetFrame(
          title: 'Comment',
          footer: Text('Save'),
          child: TextField(),
        ),
        keyboard: keyboard,
      ),
      scaffold: false,
    );
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(
      tester.getRect(find.text('Save')).bottom,
      lessThanOrEqualTo(screen.height - keyboard),
    );
  });
}

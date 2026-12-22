import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

import '../../support/test_app.dart';

void main() {
  Future<void> open(
    WidgetTester tester, {
    required bool dirty,
    bool busy = false,
    Widget body = const SizedBox.shrink(),
  }) async {
    var reads = 0;
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showAppSheet<void>(
            context,
            guarded: true,
            builder: (_) => UnsavedSheetGuard(
              // Each reading differs from the first one when the form is "dirty".
              values: () => [if (dirty) reads++],
              isBusy: busy,
              child: AppSheetFrame(title: 'Форма', child: body),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('a clean form closes at once', (tester) async {
    await open(tester, dirty: false);
    await tester.tap(find.byTooltip('Закрыть'));
    await tester.pumpAndSettle();
    expect(find.text('Форма'), findsNothing);
  });

  testWidgets('typed data: asks, "Cancel" keeps the sheet', (tester) async {
    await open(tester, dirty: true);
    await tester.tap(find.byTooltip('Закрыть'));
    await tester.pumpAndSettle();
    expect(find.text('Закрыть без сохранения?'), findsOneWidget);

    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(find.text('Форма'), findsOneWidget);
  });

  testWidgets('typed data: a tap outside asks, "Discard" closes', (
    tester,
  ) async {
    await open(tester, dirty: true);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Не сохранять'));
    await tester.pumpAndSettle();
    expect(find.text('Форма'), findsNothing);
  });

  testWidgets('while sending, nothing closes it', (tester) async {
    await open(tester, dirty: true, busy: true);
    await tester.tap(find.byTooltip('Закрыть'));
    await tester.pumpAndSettle();
    expect(find.text('Форма'), findsOneWidget);
    expect(find.text('Закрыть без сохранения?'), findsNothing);
  });

  testWidgets('a tall form keeps "×" below the status bar', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800)
      ..padding = const FakeViewPadding(top: 50)
      ..viewPadding = const FakeViewPadding(top: 50);
    addTearDown(tester.view.reset);
    await open(tester, dirty: false, body: const SizedBox(height: 2000));

    expect(
      tester.getTopLeft(find.byTooltip('Закрыть')).dy,
      greaterThanOrEqualTo(50),
    );
  });

  testWidgets('a drag down does not close a guarded sheet', (tester) async {
    await open(tester, dirty: true);
    await tester.drag(find.text('Форма'), const Offset(0, 500));
    await tester.pumpAndSettle();
    expect(find.text('Форма'), findsOneWidget);
  });
}

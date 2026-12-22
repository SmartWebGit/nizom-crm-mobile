import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

import '../../support/test_app.dart';

void main() {
  Future<void> open(WidgetTester tester, {required bool dirty}) async {
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showAppSheet<void>(
            context,
            guarded: true,
            builder: (_) => UnsavedSheetGuard(
              isDirty: () => dirty,
              child: const AppSheetHeader(title: 'Форма'),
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

  testWidgets('a drag down does not close a guarded sheet', (tester) async {
    await open(tester, dirty: true);
    await tester.drag(find.text('Форма'), const Offset(0, 500));
    await tester.pumpAndSettle();
    expect(find.text('Форма'), findsOneWidget);
  });
}

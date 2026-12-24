import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/past_edit_reason_sheet.dart';

Widget _host(void Function(String?) onResult) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: AppLocales.ru,
    supportedLocales: AppLocales.supported,
    localizationsDelegates: AppLocales.delegates,
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () async {
              final reason = await showPastEditReasonSheet(
                context,
                title: 'Отменить прошедший урок',
                confirmLabel: 'Отменить урок',
                danger: true,
              );
              onResult(reason);
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('returns the reason, trimmed, when confirmed', (tester) async {
    final results = <String?>[];
    await tester.pumpWidget(_host(results.add));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '  Урок был  ');
    await tester.tap(find.text('Отменить урок'));
    await tester.pumpAndSettle();

    expect(results, ['Урок был']);
  });

  testWidgets('stays open and explains a reason that is too short', (
    tester,
  ) async {
    final results = <String?>[];
    await tester.pumpWidget(_host(results.add));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'ab');
    await tester.tap(find.text('Отменить урок'));
    await tester.pumpAndSettle();

    expect(find.text('Минимум 5 символов'), findsOneWidget);
    expect(find.text('Отменить прошедший урок'), findsOneWidget);
    expect(results, isEmpty);
  });

  testWidgets('returns null when closed without confirming', (tester) async {
    final results = <String?>[];
    await tester.pumpWidget(_host(results.add));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Закрыть'));
    await tester.pumpAndSettle();

    expect(results, [null]);
  });

  testWidgets('a typed reason is not lost without a question', (tester) async {
    final results = <String?>[];
    await tester.pumpWidget(_host(results.add));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Урок был');
    await tester.tap(find.byTooltip('Закрыть'));
    await tester.pumpAndSettle();

    expect(find.text('Закрыть без сохранения?'), findsOneWidget);
    expect(results, isEmpty);
  });
}

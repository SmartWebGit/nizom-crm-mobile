import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_text_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_topic_card.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import 'support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

Future<void> _pump(
  WidgetTester tester, {
  required bool editable,
  String? topic = 'Виджеты',
  String? homework,
  ValueChanged<String>? onTopic,
  ValueChanged<String>? onHomework,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 800);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: AppLocales.ru,
      supportedLocales: AppLocales.supported,
      localizationsDelegates: AppLocales.delegates,
      home: Scaffold(
        body: JournalTopicCard(
          day: JournalDay.fromJson(sampleDayJson()),
          topic: topic,
          homework: homework,
          editable: editable,
          onTopicChanged: onTopic ?? (_) {},
          onHomeworkChanged: onHomework ?? (_) {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('no text field is open on the card, only the two rows', (
    tester,
  ) async {
    await _pump(tester, editable: true);

    expect(find.byType(TextFormField), findsNothing);
    expect(find.text(_l10n.journalTopic), findsOneWidget);
    expect(find.text('Виджеты'), findsOneWidget);
    expect(find.text(_l10n.journalHomework), findsOneWidget);
    // The homework is empty: "Not specified".
    expect(find.text(_l10n.notSpecified), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsNWidgets(2));
  });

  testWidgets('a tap on the topic opens the sheet, "Done" returns the text', (
    tester,
  ) async {
    final topics = <String>[];
    await _pump(tester, editable: true, onTopic: topics.add);

    await tester.tap(find.text('Виджеты'));
    await tester.pumpAndSettle();

    expect(find.byType(JournalTextSheet), findsOneWidget);
    final field = find.descendant(
      of: find.byType(JournalTextSheet),
      matching: find.byType(TextFormField),
    );
    expect(field, findsOneWidget);

    await tester.enterText(field, '  Новая тема  ');
    await tester.tap(find.text(_l10n.journalEntryDone));
    await tester.pumpAndSettle();

    expect(find.byType(JournalTextSheet), findsNothing);
    expect(topics, ['Новая тема']);
  });

  testWidgets('a tap on the homework opens its own sheet', (tester) async {
    final homeworks = <String>[];
    await _pump(tester, editable: true, onHomework: homeworks.add);

    await tester.tap(find.text(_l10n.notSpecified));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Параграф 5');
    await tester.tap(find.text(_l10n.journalEntryDone));
    await tester.pumpAndSettle();

    expect(homeworks, ['Параграф 5']);
  });

  testWidgets('"Cancel" and an unchanged text change nothing', (tester) async {
    final topics = <String>[];
    await _pump(tester, editable: true, onTopic: topics.add);

    await tester.tap(find.text('Виджеты'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Другое');
    await tester.tap(find.text(_l10n.cancel));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Виджеты'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.journalEntryDone));
    await tester.pumpAndSettle();

    expect(topics, isEmpty);
  });

  testWidgets('without the right to edit the rows are plain text', (
    tester,
  ) async {
    await _pump(tester, editable: false);

    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    await tester.tap(find.text('Виджеты'));
    await tester.pumpAndSettle();

    expect(find.byType(JournalTextSheet), findsNothing);
  });
}

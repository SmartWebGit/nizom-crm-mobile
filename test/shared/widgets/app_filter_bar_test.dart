import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_list_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_picked_chip.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('the bar searches, picks a chip and resets it', (tester) async {
    String? search;
    String? level;
    await tester.binding.setSurfaceSize(const Size(360, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) => AppFilterBar(
          searchHint: 'Поиск',
          onSearch: (value) => search = value,
          onReset: level == null ? null : () => setState(() => level = null),
          chips: [
            FilterOptionChip<String>(
              title: 'Уровень',
              value: level,
              options: const [
                FilterOption(value: 'a', label: 'Начальный'),
                FilterOption(value: 'b', label: 'Средний'),
              ],
              onChanged: (value) => setState(() => level = value),
            ),
          ],
        ),
      ),
    );

    expect(find.text('Сбросить'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Али');
    await tester.pump(const Duration(milliseconds: 450));
    expect(search, 'Али');

    await tester.tap(find.text('Уровень'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Средний'));
    await tester.pumpAndSettle();
    expect(level, 'b');
    // The chip shows the picked value; "Reset" appears.
    expect(find.text('Средний'), findsOneWidget);
    expect(find.text('Сбросить'), findsOneWidget);

    await tester.tap(find.text('Сбросить'));
    await tester.pumpAndSettle();
    expect(level, isNull);
    expect(find.text('Уровень'), findsOneWidget);
  });

  testWidgets('a filter picked from a row: its name, and a tap takes it off', (
    tester,
  ) async {
    var cleared = 0;
    await pumpApp(
      tester,
      Center(
        child: FilterPickedChip(
          label: 'Фаридун Эшонов',
          onClear: () => cleared++,
        ),
      ),
    );
    expect(find.bySemanticsLabel('Сбросить: Фаридун Эшонов'), findsOneWidget);
    await tester.tap(find.text('Фаридун Эшонов'));
    expect(cleared, 1);
  });

  testWidgets('many chips stay in one row that scrolls sideways', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      AppFilterBar(
        chips: [
          for (var i = 0; i < 6; i++)
            FilterOptionChip<int>(
              title: 'Фильтр номер $i',
              value: null,
              options: const [],
              onChanged: (_) {},
            ),
        ],
      ),
    );

    final first = tester.getTopLeft(find.text('Фильтр номер 0')).dy;
    final last = tester.getTopLeft(find.text('Фильтр номер 5')).dy;
    expect(last, first);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the list template shows the count and "+" only with a handler', (
    tester,
  ) async {
    var added = 0;
    await pumpApp(
      tester,
      AppListScreen(
        title: 'Менторы',
        subtitle: '12 менторов',
        addTooltip: 'Новый ментор',
        onAdd: () => added++,
        list: const Text('строки'),
      ),
      scaffold: false,
    );

    expect(find.text('Менторы'), findsOneWidget);
    expect(find.text('12 менторов'), findsOneWidget);
    expect(find.text('строки'), findsOneWidget);
    await tester.tap(find.byTooltip('Новый ментор'));
    await tester.pump();
    expect(added, 1);

    await pumpApp(
      tester,
      const AppListScreen(title: 'Менторы', list: SizedBox()),
      scaffold: false,
    );
    expect(find.byTooltip('Новый ментор'), findsNothing);
  });
}

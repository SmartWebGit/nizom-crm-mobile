import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_nav_bar.dart';

const _items = [
  AppNavItem(
    icon: Icons.today_outlined,
    selectedIcon: Icons.today,
    label: 'Сегодня',
  ),
  AppNavItem(
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups,
    label: 'Группы',
    badge: 2,
  ),
  AppNavItem(
    icon: Icons.person_outline,
    selectedIcon: Icons.person,
    label: 'Профиль',
  ),
];

Widget _host({
  required int selected,
  required ValueChanged<int> onSelected,
  ValueListenable<double>? dragProgress,
}) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('ru'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: const Center(child: Text('Body')),
      bottomNavigationBar: AppNavBar(
        selectedIndex: selected,
        onSelected: onSelected,
        dragProgress: dragProgress,
        items: _items,
      ),
    ),
  );
}

void main() {
  testWidgets('is a compact strip, labels only the active section', (
    tester,
  ) async {
    await tester.pumpWidget(_host(selected: 0, onSelected: (_) {}));
    await tester.pumpAndSettle();

    final size = tester.getSize(find.byType(AppNavBar));
    expect(size.height, lessThan(120));
    expect(size.height, greaterThan(AppNavBar.height));

    expect(find.text('Сегодня'), findsOneWidget);
    expect(find.text('Группы'), findsNothing);
    // The inactive section with unread items shows its counter.
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('a tap on a section selects it', (tester) async {
    var selected = 0;
    await tester.pumpWidget(
      _host(selected: 0, onSelected: (i) => selected = i),
    );
    await tester.tap(find.bySemanticsLabel('Профиль'));
    await tester.pump();
    expect(selected, 2);
  });

  testWidgets('a swipe on the bar moves to the next section', (tester) async {
    var selected = 0;
    await tester.pumpWidget(
      _host(selected: 0, onSelected: (i) => selected = i),
    );
    await tester.fling(find.byType(AppNavBar), const Offset(-200, 0), 800);
    await tester.pumpAndSettle();
    expect(selected, 1);
  });

  testWidgets('the plate follows a swipe on the screen', (tester) async {
    final drag = ValueNotifier<double>(0);
    addTearDown(drag.dispose);
    await tester.pumpWidget(
      _host(selected: 0, onSelected: (_) {}, dragProgress: drag),
    );
    await tester.pumpAndSettle();
    expect(find.text('Группы'), findsNothing);

    // Halfway to "Groups": its label is already showing, the current one too.
    drag.value = 0.5;
    await tester.pump();
    expect(find.text('Группы'), findsOneWidget);
    expect(find.text('Сегодня'), findsOneWidget);

    drag.value = 0;
    await tester.pump();
    expect(find.text('Группы'), findsNothing);
  });

  testWidgets('a new selection glides there instead of jumping', (
    tester,
  ) async {
    await tester.pumpWidget(_host(selected: 0, onSelected: (_) {}));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_host(selected: 2, onSelected: (_) {}));
    await tester.pump(const Duration(milliseconds: 100));
    // On its way the plate passes "Groups" in the middle.
    expect(find.text('Группы'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Профиль'), findsOneWidget);
    expect(find.text('Группы'), findsNothing);
  });
}

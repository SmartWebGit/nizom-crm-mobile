import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_nav_bar.dart';

const _items = [
  AppNavItem(
    icon: LucideIcons.calendarDays,
    selectedIcon: LucideIcons.calendarDays,
    label: 'Сегодня',
  ),
  AppNavItem(
    icon: LucideIcons.users,
    selectedIcon: LucideIcons.users,
    label: 'Группы',
    badge: 2,
  ),
  AppNavItem(
    icon: LucideIcons.user,
    selectedIcon: LucideIcons.user,
    label: 'Профиль',
  ),
];

Widget _host({
  required int selected,
  required ValueChanged<int> onSelected,
  Animation<double>? position,
}) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('ru'),
    localizationsDelegates: AppLocales.delegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: const Center(child: Text('Body')),
      bottomNavigationBar: AppNavBar(
        selectedIndex: selected,
        onSelected: onSelected,
        position: position,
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

  testWidgets('the plate stands where the screens are', (tester) async {
    final position = AnimationController.unbounded(vsync: tester);
    addTearDown(position.dispose);
    await tester.pumpWidget(
      _host(selected: 0, onSelected: (_) {}, position: position),
    );
    await tester.pumpAndSettle();
    expect(find.text('Группы'), findsNothing);

    // Halfway to "Groups": its label is already showing, the current one too.
    position.value = 0.5;
    await tester.pump();
    expect(find.text('Группы'), findsOneWidget);
    expect(find.text('Сегодня'), findsOneWidget);

    position.value = 0;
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

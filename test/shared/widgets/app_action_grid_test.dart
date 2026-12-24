import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_action_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_action_key.dart';

import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

AppActionKey _key(String label, {VoidCallback? onTap, bool locked = false}) =>
    AppActionKey(
      icon: LucideIcons.wallet,
      label: label,
      locked: locked,
      onTap: onTap ?? () {},
    );

void main() {
  Future<void> pump(
    WidgetTester tester,
    List<AppActionKey> keys, {
    double textScale = 1,
  }) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: AppActionGrid(children: keys),
        ),
      ),
    );
  }

  testWidgets('three in a row, equally wide and tall; the last row keeps the '
      'width', (tester) async {
    await pump(tester, [
      _key('Должники'),
      _key('Доходы и расходы за месяц'),
      _key('SMS'),
      _key('Отчёты'),
    ]);

    final sizes = [
      for (final key in find.byType(AppActionKey).evaluate())
        tester.getSize(find.byWidget(key.widget)),
    ];
    expect(sizes[0], sizes[1]);
    expect(sizes[1], sizes[2]);
    expect(sizes[3].width, moreOrLessEquals(sizes[0].width, epsilon: 0.01));
    expect(
      tester.getTopLeft(find.text('Отчёты')).dy,
      greaterThan(tester.getBottomLeft(find.text('Должники')).dy),
    );
  });

  testWidgets('a large text of the phone gives two in a row', (tester) async {
    await pump(tester, [
      _key('Должники'),
      _key('Доходы'),
      _key('SMS'),
    ], textScale: 1.3);

    double top(String label) =>
        tester.getTopLeft(find.widgetWithText(AppActionKey, label)).dy;
    expect(top('Доходы'), top('Должники'));
    expect(top('SMS'), greaterThan(top('Должники')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tap runs the action; a locked key says why instead', (
    tester,
  ) async {
    final taps = <String>[];
    await pump(tester, [
      _key('Должники', onTap: () => taps.add('open')),
      _key('Новый ученик', onTap: () => taps.add('locked'), locked: true),
    ]);

    await tester.tap(find.text('Должники'));
    await tester.tap(find.text('Новый ученик'));
    await tester.pumpAndSettle();

    expect(taps, ['open']);
    expect(find.byIcon(LucideIcons.lock), findsOneWidget);
    expect(find.text(_l10n.subscriptionReadOnlyBanner), findsOneWidget);
  });

  testWidgets('no actions: nothing is drawn', (tester) async {
    await pump(tester, const []);
    expect(tester.getSize(find.byType(AppActionGrid)).height, 0);
  });
}

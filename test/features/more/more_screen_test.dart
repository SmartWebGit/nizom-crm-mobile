import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/more/domain/more_entry.dart';
import 'package:nizom_crm_mobile/features/more/presentation/more_lines.dart';
import 'package:nizom_crm_mobile/features/more/presentation/screens/more_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

/// "More" of an Admin whose phone remembers [pinned].
Future<SharedPreferences> _pump(
  WidgetTester tester, {
  List<String> pinned = const [],
}) async {
  SharedPreferences.setMockInitialValues({
    if (pinned.isNotEmpty) 'more_pinned': pinned,
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.binding.setSurfaceSize(const Size(400, 2800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    const MoreScreen(),
    overrides: [
      currentRoleProvider.overrideWithValue(Role.admin),
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
  );
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  test('the staff see money, people, study, reports and settings; a mentor sees nothing', () {
    expect(visibleMoreEntries(Role.manager).keys, [
      MoreSection.money,
      MoreSection.people,
      MoreSection.study,
      MoreSection.reports,
      MoreSection.settings,
    ]);
    expect(visibleMoreEntries(Role.mentor), isEmpty);
    expect(visibleMoreEntries(Role.user), isEmpty);
    expect(visibleMoreEntries(Role.student), isEmpty);
  });

  test('the cash control is the manager\'s, not the admin\'s', () {
    List<String> money(Role role) => [
      for (final entry in visibleMoreEntries(role)[MoreSection.money]!)
        entry.path,
    ];
    expect(money(Role.manager), contains(AppRoutes.cashControl));
    expect(money(Role.admin), isNot(contains(AppRoutes.cashControl)));
    expect(money(Role.admin), contains(AppRoutes.financeDay));
    expect(money(Role.admin), contains(AppRoutes.debtWriteOffs));
  });

  test('mentors and employees are in "People" for Admin and Manager', () {
    for (final role in [Role.admin, Role.manager]) {
      final paths = [
        for (final entry in visibleMoreEntries(role)[MoreSection.people]!)
          entry.path,
      ];
      expect(paths, containsAll([AppRoutes.mentors, AppRoutes.employees]));
    }
  });

  test('courses, subjects, classrooms and unmarked lessons are in "Study" '
      'for Admin and Manager', () {
    for (final role in [Role.admin, Role.manager]) {
      final paths = [
        for (final entry in visibleMoreEntries(role)[MoreSection.study]!)
          entry.path,
      ];
      expect(
        paths,
        containsAll([
          AppRoutes.courses,
          AppRoutes.subjects,
          AppRoutes.classrooms,
          AppRoutes.unmarkedLessons,
        ]),
      );
    }
  });

  test('a pinned line leaves its section; one the role may not open is '
      'skipped', () {
    final lines = moreLines(
      Role.admin,
      pins: const [
        AppRoutes.mentors,
        AppRoutes.cashControl,
        AppRoutes.debtors,
        '/gone',
      ],
    );

    expect(
      [for (final entry in lines.pinned) entry.path],
      [AppRoutes.mentors, AppRoutes.debtors],
    );
    final rest = [
      for (final entries in lines.sections.values)
        for (final entry in entries) entry.path,
    ];
    expect(rest, isNot(contains(AppRoutes.mentors)));
    expect(rest, isNot(contains(AppRoutes.debtors)));
    expect(rest, contains(AppRoutes.employees));
  });

  testWidgets('groups the screens under their sections', (tester) async {
    await _pump(tester);

    expect(find.text('Ещё'), findsOneWidget);
    expect(find.text('Деньги'), findsOneWidget);
    expect(find.text('Должники месяца'), findsOneWidget);
    expect(find.text('Люди'), findsOneWidget);
    expect(find.text('Менторы'), findsOneWidget);
    expect(find.text('Сотрудники'), findsOneWidget);
    expect(find.text('Заявки'), findsOneWidget);
    expect(find.text('Настройки'), findsOneWidget);
    expect(find.text('SMS-шаблоны'), findsOneWidget);
    expect(find.text(_l10n.morePinHint), findsOneWidget);
    expect(find.text(_l10n.morePinned), findsNothing);
  });

  testWidgets('a long press pins a line on top, the phone remembers it; the '
      'same press lets it go', (tester) async {
    final prefs = await _pump(tester);

    await tester.longPress(find.text('Менторы'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.morePin));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.morePinned), findsOneWidget);
    expect(find.text('Менторы'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Менторы')).dy,
      lessThan(tester.getTopLeft(find.text('Деньги')).dy),
    );
    // The hint has done its job.
    expect(find.text(_l10n.morePinHint), findsNothing);
    expect(prefs.getStringList('more_pinned'), [AppRoutes.mentors]);

    await tester.longPress(find.text('Менторы'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.moreUnpin));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.morePinned), findsNothing);
    expect(prefs.getStringList('more_pinned'), isEmpty);
  });

  testWidgets('opens with what was pinned before', (tester) async {
    await _pump(tester, pinned: [AppRoutes.employees]);
    expect(find.text(_l10n.morePinned), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Сотрудники')).dy,
      lessThan(tester.getTopLeft(find.text('Деньги')).dy),
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/more/domain/more_entry.dart';
import 'package:nizom_crm_mobile/features/more/presentation/more_entries.dart';
import 'package:nizom_crm_mobile/features/more/presentation/screens/more_screen.dart';

import '../../support/test_app.dart';

void main() {
  test('the staff see money, people and reports; a mentor sees nothing', () {
    expect(visibleMoreEntries(Role.manager).keys, [
      MoreSection.money,
      MoreSection.people,
      MoreSection.reports,
    ]);
    expect(visibleMoreEntries(Role.mentor), isEmpty);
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

  testWidgets('groups the screens under their sections', (tester) async {
    await pumpApp(
      tester,
      const MoreScreen(),
      overrides: [currentRoleProvider.overrideWithValue(Role.admin)],
    );
    await tester.pumpAndSettle();

    expect(find.text('Ещё'), findsOneWidget);
    expect(find.text('Деньги'), findsOneWidget);
    expect(find.text('Должники месяца'), findsOneWidget);
    expect(find.text('Люди'), findsOneWidget);
    expect(find.text('Заявки'), findsOneWidget);
    expect(find.text('Настройки'), findsNothing);
  });
}

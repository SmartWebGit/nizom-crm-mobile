import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/desk/domain/quick_action.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_quick_actions.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_action_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/routed_app.dart';

final _l10n = AppLocalizationsRu();

Set<QuickAction> _allowed(Role role) => {
  for (final action in QuickAction.values)
    if (action.allowed(role)) action,
};

void main() {
  test('each role gets only what it may do', () {
    // The cash control watches the front desk, so it is the manager's.
    expect(QuickAction.values.toSet().difference(_allowed(Role.admin)), {
      QuickAction.cashControl,
    });
    expect(_allowed(Role.manager), QuickAction.values.toSet());
    for (final role in [Role.mentor, Role.student, Role.user]) {
      final allowed = _allowed(role);
      expect(allowed.where((action) => action.path == null), isEmpty);
      expect(allowed, isNot(contains(QuickAction.debtors)));
      expect(allowed, isNot(contains(QuickAction.cashFlow)));
      expect(allowed, isNot(contains(QuickAction.sms)));
    }
  });

  testWidgets('the front desk: the payment is the big button, a key opens its '
      'screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final opened = await pumpRoutedApp(
      tester,
      const DeskQuickActions(role: Role.admin),
      overrides: [isReadOnlyProvider.overrideWithValue(false)],
    );

    expect(find.widgetWithText(AppButton, _l10n.topUpTitle), findsOneWidget);
    expect(find.byType(AppActionKey), findsNWidgets(6));
    await tester.tap(find.text(_l10n.quickDebtors));
    await tester.pumpAndSettle();

    expect(opened.single.location, AppRoutes.debtors);
  });

  testWidgets('the manager: people, groups, money and reports, without the big '
      'button', (tester) async {
    await pumpRoutedApp(
      tester,
      const DeskQuickActions(role: Role.manager),
      overrides: [isReadOnlyProvider.overrideWithValue(false)],
    );

    expect(find.byType(AppButton), findsNothing);
    expect(find.text(_l10n.cashControlTitle), findsOneWidget);
    expect(find.text(_l10n.reportsTitle), findsOneWidget);
  });

  testWidgets('a paused subscription locks what writes and leaves the rest', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final opened = await pumpRoutedApp(
      tester,
      const DeskQuickActions(role: Role.admin),
      overrides: [isReadOnlyProvider.overrideWithValue(true)],
    );

    await tester.tap(find.text(_l10n.studentCreateTitle));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.subscriptionReadOnlyBanner), findsOneWidget);
    expect(opened, isEmpty);

    await tester.tap(find.text(_l10n.dashboardScheduleTitle));
    await tester.pumpAndSettle();
    expect(opened.single.location, AppRoutes.dashboardSchedule);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/screens/debtors_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

Future<FakeHttpAdapter> _pump(
  WidgetTester tester, {
  Role role = Role.admin,
  int debtors = 21,
}) async {
  final adapter = FakeHttpAdapter((options) async {
    if (options.path == '/Dashboard/debts') {
      return jsonBody({
        'statusCode': 200,
        'data': {
          'summary': {'uniqueDebtors': debtors, 'totalBalance': 8450},
          'items': [
            {
              'studentId': 501,
              'studentName': 'Фотима Каримова',
              'groupName': 'English A1',
              'balance': 350,
              'exactBalance': 350.4,
              'isOverdue': true,
            },
          ],
        },
        'pageNumber': 1,
        'pageSize': 12,
        'totalPages': 1,
        'totalRecords': 1,
      });
    }
    return jsonBody({'statusCode': 404}, statusCode: 404);
  });
  await tester.binding.setSurfaceSize(const Size(400, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    const DebtorsScreen(),
    scaffold: false,
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      currentRoleProvider.overrideWithValue(role),
      centerIdFilterProvider.overrideWithValue(null),
      effectiveCenterIdProvider.overrideWithValue(3),
      isReadOnlyProvider.overrideWithValue(false),
    ],
  );
  return adapter;
}

void main() {
  testWidgets(
    'debtors: this month, the Excel button, one step back loads another month',
    (tester) async {
      final adapter = await _pump(tester);
      final now = dushanbeNow();

      expect(find.text('Фотима Каримова'), findsOneWidget);
      expect(
        find.textContaining(_l10n.moneyExactAmount(formatTjs(350.4))),
        findsOneWidget,
        reason: 'the debt was rounded on a transfer',
      );
      expect(find.text(_l10n.reportsExcel), findsOneWidget);
      expect(
        find.text(formatMonthYear(_l10n, now.month, now.year)),
        findsOneWidget,
      );
      // The forward arrow is off in this month.
      expect(
        tester
            .widget<AppIconButton>(
              find.ancestor(
                of: find.byIcon(LucideIcons.chevronRight),
                matching: find.byType(AppIconButton),
              ),
            )
            .onPressed,
        isNull,
      );

      final before = adapter.requests.length;
      await tester.tap(find.byIcon(LucideIcons.chevronLeft));
      await tester.pumpAndSettle();

      final previous = DateTime(now.year, now.month - 1);
      expect(adapter.requests.length, greaterThan(before));
      final last = adapter.requests.last.queryParameters;
      expect(last['year'], previous.year);
      expect(last['month'], previous.month);
      expect(
        find.text(formatMonthYear(_l10n, previous.month, previous.year)),
        findsOneWidget,
      );
    },
  );

  testWidgets('an SMS to all debtors is offered for this month only: the '
      'server picks this month\'s', (tester) async {
    await _pump(tester);
    expect(find.text(_l10n.debtorsWriteSms), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.debtorsWriteSms), findsNothing);
    expect(find.text(_l10n.reportsExcel), findsOneWidget);
  });

  testWidgets('nobody owes: nobody to write to', (tester) async {
    await _pump(tester, debtors: 0);
    expect(find.text(_l10n.debtorsWriteSms), findsNothing);
  });
}

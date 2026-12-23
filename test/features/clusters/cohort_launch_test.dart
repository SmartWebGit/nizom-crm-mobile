import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_more_button.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/activation_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';
import 'support/cluster_samples.dart';

final _l10n = AppLocalizationsRu();

ClusterGroup _cohort({bool started = false}) => ClusterGroup.fromJson({
  ...clusterJson(),
  'started': started,
  'durationMonth': 9,
  'billingStartDate': '2026-08-20T00:00:00Z',
});

Future<FakeHttpAdapter> _openMenu(
  WidgetTester tester, {
  required ClusterGroup cohort,
  required Map<String, dynamic> preview,
  Object? activated = const {'statusCode': 200},
  Future<void>? until,
  Role role = Role.manager,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 1000);
  addTearDown(tester.view.reset);
  final adapter = FakeHttpAdapter((request) async {
    if (request.path.endsWith('/activation-preview')) {
      return jsonBody({'data': preview});
    }
    await until;
    return jsonBody(activated);
  });
  await pumpApp(
    tester,
    CohortMoreButton(cohort: cohort),
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(false),
      currentRoleProvider.overrideWithValue(role),
    ],
  );
  await tester.tap(find.byTooltip(_l10n.clustersCohortMore));
  await tester.pumpAndSettle();
  return adapter;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the launch asks about the first period and tells the result', (
    tester,
  ) async {
    const account = 'Запущено подгрупп: 2. Списано у 20 учеников.';
    final adapter = await _openMenu(
      tester,
      cohort: _cohort(),
      preview: {
        'choiceRequired': true,
        'studentCount': 24,
        'billingStartDate': '2026-08-20T00:00:00Z',
        'fullPrice': 1200,
        'lessonsLeft': 6,
        'lessonsTotal': 12,
        'lessonsAmount': 600,
      },
      activated: {'statusCode': 200, 'message': account},
    );
    await _tap(tester, find.text(_l10n.clustersCohortActivate));
    expect(find.text(_l10n.clustersCohortActivateMessage), findsOneWidget);

    await _tap(
      tester,
      find.widgetWithText(AppButton, _l10n.groupActivateSubmit),
    );
    expect(find.text(_l10n.groupFirstPeriodMissing), findsOneWidget);
    expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);

    await _tap(tester, find.text(_l10n.groupFirstPeriodFull));
    await _tap(
      tester,
      find.widgetWithText(AppButton, _l10n.groupActivateSubmit),
    );
    final post = adapter.requests.singleWhere((r) => r.method == 'POST');
    expect(post.path, '/ClusterGroup/4/activate');
    expect(post.queryParameters, {'firstPeriod': 'Full'});
    expect(find.text(account), findsOneWidget);
    await _tap(tester, find.text(_l10n.done));
    expect(find.text(account), findsNothing);
  });

  testWidgets('the sheet waits for the answer: nothing closes it before', (
    tester,
  ) async {
    const account = 'Запущено подгрупп: 2.';
    final answer = Completer<void>();
    await _openMenu(
      tester,
      cohort: _cohort(),
      preview: {'choiceRequired': false, 'studentCount': 24},
      activated: {'statusCode': 200, 'message': account},
      until: answer.future,
    );
    await _tap(tester, find.text(_l10n.clustersCohortActivate));
    await tester.tap(find.widgetWithText(AppButton, _l10n.groupActivateSubmit));
    await tester.pump();

    // "×", the system's back, a tap outside.
    await tester.tap(find.byTooltip(_l10n.actionClose));
    await tester.binding.handlePopRoute();
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ActivationSheet), findsOneWidget);

    answer.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ActivationSheet), findsNothing);
    expect(find.text(account), findsOneWidget);
  });

  group('a payment start the server refuses', () {
    const reason = 'Дата начала оплаты слишком старая.';

    testWidgets('a manager corrects it right there', (tester) async {
      final adapter = await _openMenu(
        tester,
        cohort: _cohort(),
        preview: {'choiceRequired': false, 'activationError': reason},
      );
      await _tap(tester, find.text(_l10n.clustersCohortActivate));
      expect(find.text(reason), findsOneWidget);
      expect(find.text(_l10n.groupActivateSubmit), findsNothing);

      await _tap(
        tester,
        find.widgetWithText(AppButton, _l10n.groupBillingStartAction),
      );
      expect(find.text(_l10n.groupBillingStartDate), findsOneWidget);
      await _tap(tester, find.text(_l10n.studentSaveSubmit));
      final put = adapter.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.path, '/ClusterGroup/4/billing-start');
      expect(put.data, {'billingStartDate': '2026-08-20'});
    });

    testWidgets('an admin only sees why the group cannot start', (
      tester,
    ) async {
      await _openMenu(
        tester,
        cohort: _cohort(),
        preview: {'choiceRequired': false, 'activationError': reason},
        role: Role.admin,
      );
      expect(find.text(_l10n.groupBillingStartAction), findsNothing);
      await _tap(tester, find.text(_l10n.clustersCohortActivate));
      expect(find.text(reason), findsOneWidget);
      final button = tester.widget<AppButton>(
        find.widgetWithText(AppButton, _l10n.groupActivateSubmit),
      );
      expect(button.onPressed, isNull);
    });
  });

  testWidgets('a launched group has the date but no launch', (tester) async {
    await _openMenu(tester, cohort: _cohort(started: true), preview: const {});
    expect(find.text(_l10n.clustersCohortActivate), findsNothing);
    expect(find.text(_l10n.groupBillingStartAction), findsOneWidget);
  });
}

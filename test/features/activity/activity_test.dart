import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/activity/domain/activity_item.dart';
import 'package:nizom_crm_mobile/features/activity/presentation/screens/activity_screen.dart';
import 'package:nizom_crm_mobile/features/activity/presentation/widgets/activity_row.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

void main() {
  test('an event is read with its main object and the time in Dushanbe', () {
    final item = ActivityItem.fromJson(const {
      'id': 9,
      'type': 'wallet_topup',
      'title': 'Пополнение баланса',
      'actorFullName': 'Система',
      'subjectType': 'Student',
      'subjectId': 501,
      'createdAt': '2026-11-07T09:41:12.512+00:00',
    });

    expect(item.subjectId, 501);
    expect(item.createdAt, DateTime(2026, 11, 7, 14, 41, 12, 512));
  });

  test('the card of the main object, if it has a screen', () {
    expect(ActivityRow.cardPath('Student', 501), '/students/501');
    expect(ActivityRow.cardPath('Group', 7), '/groups/7');
    expect(ActivityRow.cardPath('ClusterGroup', 3), '/cohorts/3');
    expect(ActivityRow.cardPath('Lesson', 3), isNull);
    expect(ActivityRow.cardPath('Student', null), isNull);
  });

  test('only the branch staff reach the feed', () {
    for (final role in [Role.superAdmin, Role.admin, Role.manager]) {
      expect(canAccessPath(role, '/activity'), isTrue, reason: '$role');
    }
    for (final role in [Role.mentor, Role.student, Role.user]) {
      expect(canAccessPath(role, '/activity'), isFalse, reason: '$role');
    }
  });

  Map<String, dynamic> page(int number, int pages, List<int> ids) => {
    'statusCode': 200,
    'pageNumber': number,
    'pageSize': 12,
    'totalPages': pages,
    'totalRecords': 20,
    'data': [
      for (final id in ids)
        {
          'id': id,
          'type': 'group_created',
          'title': 'Событие $id',
          'actorUserId': 5,
          'actorFullName': 'Мадина',
          'createdAt': '2026-11-07T09:41:12+00:00',
        },
    ],
  };

  Future<FakeHttpAdapter> open(
    WidgetTester tester, {
    required Map<String, dynamic> Function(RequestOptions request) answer,
    Role role = Role.manager,
    int? centerId,
  }) async {
    final adapter = FakeHttpAdapter(
      (request) async => jsonBody(answer(request)),
    );
    await tester.binding.setSurfaceSize(const Size(400, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      const ActivityScreen(),
      scaffold: false,
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        currentRoleProvider.overrideWithValue(role),
        if (centerId != null)
          centerIdFilterProvider.overrideWithValue(centerId),
      ],
    );
    return adapter;
  }

  testWidgets('the screen lists the events of the first page', (tester) async {
    final adapter = await open(tester, answer: (_) => page(1, 1, [1, 2]));

    expect(find.text('Событие 1'), findsOneWidget);
    expect(find.text('Событие 2'), findsOneWidget);
    expect(adapter.requests.single.path, '/Activities/recent');
    expect(adapter.requests.single.queryParameters['pageNumber'], 1);
    expect(
      adapter.requests.single.queryParameters.containsKey('centerId'),
      isFalse,
    );
  });

  testWidgets('the next page is asked for when the list reaches its end', (
    tester,
  ) async {
    final adapter = await open(
      tester,
      answer: (request) => request.queryParameters['pageNumber'] == 2
          ? page(2, 2, [13])
          : page(1, 2, [for (var i = 1; i <= 12; i++) i]),
    );

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -4000));
    await tester.pumpAndSettle();

    expect(adapter.requests.last.queryParameters['pageNumber'], 2);
    expect(find.text('Событие 13'), findsOneWidget);
  });

  testWidgets('an empty feed says so', (tester) async {
    await open(tester, answer: (_) => page(1, 1, const []));

    expect(find.text(AppLocalizationsRu().activityEmpty), findsOneWidget);
  });

  testWidgets('a SuperAdmin sends the branch he picked', (tester) async {
    final adapter = await open(
      tester,
      role: Role.superAdmin,
      centerId: 5,
      answer: (_) => page(1, 1, [1]),
    );

    expect(adapter.requests.single.queryParameters['centerId'], 5);
  });

  testWidgets('a kind from the chip is sent as `type`, "All" drops it', (
    tester,
  ) async {
    final adapter = await open(tester, answer: (_) => page(1, 1, [1]));
    final l10n = AppLocalizationsRu();
    expect(
      adapter.requests.single.queryParameters.containsKey('type'),
      isFalse,
    );

    await tester.tap(find.text(l10n.activityFilterType));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.activityTypeWalletTopUp));
    await tester.pumpAndSettle();
    expect(adapter.requests.last.queryParameters['type'], 'wallet_topup');
    expect(adapter.requests.last.queryParameters['pageNumber'], 1);

    // The chosen kind again clears the filter.
    await tester.tap(find.text(l10n.activityTypeWalletTopUp));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.activityTypeWalletTopUp).last);
    await tester.pumpAndSettle();
    expect(adapter.requests.last.queryParameters.containsKey('type'), isFalse);
  });
}

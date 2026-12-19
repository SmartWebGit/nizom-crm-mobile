import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

void main() {
  testWidgets('the views ask the server for their own slice of tasks', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter(
      (request) async => jsonBody({
        'statusCode': 200,
        'pageNumber': 1,
        'pageSize': 12,
        'totalPages': 1,
        'totalRecords': 1,
        'data': [
          {
            'id': 57,
            'title': 'Сверить кассу',
            'status': 2,
            'priority': 2,
            'category': 1,
            'approvalRequired': true,
            'isOverdue': false,
          },
        ],
      }),
    );
    await tester.binding.setSurfaceSize(const Size(400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      const TasksScreen(),
      scaffold: false,
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        currentRoleProvider.overrideWithValue(Role.manager),
      ],
    );

    expect(find.text('Сверить кассу'), findsOneWidget);
    expect(
      adapter.requests.last.queryParameters.containsKey('onlyMine'),
      isFalse,
    );

    await tester.tap(find.text(_l10n.tasksScopeMine));
    await tester.pumpAndSettle();
    expect(adapter.requests.last.queryParameters['onlyMine'], isTrue);

    await tester.tap(find.text(_l10n.tasksScopeReview));
    await tester.pumpAndSettle();
    expect(adapter.requests.last.queryParameters['onlyPendingReview'], isTrue);
    expect(
      adapter.requests.last.queryParameters.containsKey('onlyMine'),
      isFalse,
    );

    await tester.tap(find.text(_l10n.tasksScopeOverdue));
    await tester.pumpAndSettle();
    expect(adapter.requests.last.queryParameters['onlyOverdue'], isTrue);
  });

  testWidgets('a mentor sees "My tasks", no "+" and only "All" and "Overdue"', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter(
      (request) async => jsonBody({
        'statusCode': 200,
        'pageNumber': 1,
        'pageSize': 12,
        'totalPages': 1,
        'totalRecords': 0,
        'data': <Object>[],
      }),
    );
    await tester.binding.setSurfaceSize(const Size(400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      const TasksScreen(),
      scaffold: false,
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        currentRoleProvider.overrideWithValue(Role.mentor),
      ],
    );

    expect(find.text(_l10n.tasksMyTitle), findsOneWidget);
    expect(find.text(_l10n.tasksScopeAll), findsOneWidget);
    expect(find.text(_l10n.tasksScopeOverdue), findsOneWidget);
    expect(find.text(_l10n.tasksScopeMine), findsNothing);
    expect(find.text(_l10n.tasksScopeReview), findsNothing);
    expect(find.byTooltip(_l10n.tasksCreateTitle), findsNothing);
  });
}

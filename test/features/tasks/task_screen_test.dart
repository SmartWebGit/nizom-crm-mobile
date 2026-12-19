import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/screens/task_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

Map<String, dynamic> _task(int status) => {
  'statusCode': 200,
  'data': {
    'id': 57,
    'title': 'Сверить кассу',
    'status': status,
    'priority': 2,
    'category': 1,
    'approvalRequired': true,
    'isOverdue': false,
    'assignedToUserId': 21,
    'assignedToFullName': 'Мадина Юсупова',
  },
};

Future<FakeHttpAdapter> _open(
  WidgetTester tester, {
  required Role role,
  required int status,
  String userId = '21',
  bool readOnly = false,
}) async {
  final adapter = FakeHttpAdapter((request) async {
    if (request.method != 'GET') return jsonBody({'statusCode': 200});
    if (request.path == '/tasks/57') return jsonBody(_task(status));
    return jsonBody({'statusCode': 200, 'data': <Object>[]});
  });
  await tester.binding.setSurfaceSize(const Size(400, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final List<Override> overrides = [
    dioProvider.overrideWithValue(fakeDio(adapter)),
    isReadOnlyProvider.overrideWithValue(readOnly),
    currentRoleProvider.overrideWithValue(role),
    currentUserProvider.overrideWithValue(
      AuthUser(id: userId, fullName: 'Тест', role: role),
    ),
  ];
  await pumpApp(
    tester,
    const TaskScreen(taskId: 57),
    overrides: overrides,
    scaffold: false,
  );
  return adapter;
}

Finder _button(String label) => find.widgetWithText(AppButton, label);

void main() {
  testWidgets('the assignee takes a new task into work', (tester) async {
    final adapter = await _open(tester, role: Role.manager, status: 1);

    expect(_button(_l10n.tasksStart), findsOneWidget);
    await tester.ensureVisible(_button(_l10n.tasksStart));
    await tester.tap(_button(_l10n.tasksStart));
    await tester.pumpAndSettle();

    final post = adapter.requests.firstWhere((r) => r.method == 'POST');
    expect(post.path, '/tasks/57/start');
  });

  testWidgets('somebody else sees no "start" on another one\'s task', (
    tester,
  ) async {
    await _open(tester, role: Role.manager, status: 1, userId: '99');

    expect(_button(_l10n.tasksStart), findsNothing);
    expect(_button(_l10n.tasksSubmit), findsNothing);
  });

  testWidgets('a reviewer accepts or sends back a task that was handed in', (
    tester,
  ) async {
    final adapter = await _open(
      tester,
      role: Role.manager,
      status: 3,
      userId: '99',
    );

    expect(_button(_l10n.tasksReturn), findsOneWidget);
    await tester.ensureVisible(_button(_l10n.tasksApprove));
    await tester.tap(_button(_l10n.tasksApprove));
    await tester.pumpAndSettle();

    final post = adapter.requests.firstWhere((r) => r.method == 'POST');
    expect(post.path, '/tasks/57/approve');
  });

  testWidgets('with the subscription paused no action is sent', (tester) async {
    final adapter = await _open(
      tester,
      role: Role.manager,
      status: 1,
      readOnly: true,
    );

    await tester.ensureVisible(_button(_l10n.tasksStart));
    await tester.tap(_button(_l10n.tasksStart));
    await tester.pumpAndSettle();

    expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);
  });
}

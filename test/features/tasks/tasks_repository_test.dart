import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/task_category.dart';
import 'package:nizom_crm_mobile/core/enums/task_priority.dart';
import 'package:nizom_crm_mobile/features/tasks/data/tasks_repository.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_form.dart';

import '../../support/fake_http_adapter.dart';

void main() {
  final form = TaskForm(
    title: 'Check the cash desk',
    category: TaskCategory.finance,
    priority: TaskPriority.critical,
    dueDate: DateTime(2026, 11, 10, 18),
    approvalRequired: false,
    assigneeId: 21,
  );

  test('a new task goes as form-data, the deadline as a UTC instant', () async {
    final adapter = FakeHttpAdapter.json({'statusCode': 201});
    await TasksRepository(fakeDio(adapter)).create(form);

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/tasks');
    final data = request.data as FormData;
    final fields = {for (final f in data.fields) f.key: f.value};
    expect(fields['Title'], 'Check the cash desk');
    expect(fields['Category'], '1');
    expect(fields['Priority'], '4');
    expect(fields['AssignedToUserId'], '21');
    expect(fields['DueDate'], '2026-11-10T13:00:00.000Z');
    expect(fields['ApprovalRequired'], 'false');
    // An empty optional text is not sent at all.
    expect(fields.containsKey('Description'), isFalse);
  });

  test('an edit replaces the fields as JSON, without the assignee', () async {
    final adapter = FakeHttpAdapter.json({'statusCode': 200});
    await TasksRepository(fakeDio(adapter)).update(57, form);

    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/tasks/57');
    final body = request.data as Map<String, dynamic>;
    expect(body['dueDate'], '2026-11-10T13:00:00.000Z');
    expect(body.containsKey('assignedToUserId'), isFalse);
  });

  test('send back and cancel carry their text', () async {
    final adapter = FakeHttpAdapter.json({'statusCode': 200});
    final repository = TasksRepository(fakeDio(adapter));
    await repository.sendBack(57, 'fix the total');
    await repository.cancel(57, 'not needed');

    expect(adapter.requests[0].path, '/tasks/57/return');
    expect(adapter.requests[0].data, {'comment': 'fix the total'});
    expect(adapter.requests[1].path, '/tasks/57/cancel');
    expect(adapter.requests[1].data, {'reason': 'not needed'});
  });
}

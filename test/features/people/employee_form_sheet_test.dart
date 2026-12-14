import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/widgets/employee_form_sheet.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_form_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

Map<String, String> _fields(RequestOptions request) =>
    Map.fromEntries((request.data as FormData).fields);

Future<FakeHttpAdapter> _pump(
  WidgetTester tester,
  Future<void> Function(BuildContext) open, {
  Role role = Role.manager,
}) async {
  final adapter = FakeHttpAdapter.json({'statusCode': 200});
  await tester.binding.setSurfaceSize(const Size(400, 2200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    Builder(
      builder: (context) =>
          TextButton(onPressed: () => open(context), child: const Text('open')),
    ),
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(false),
      effectiveCenterIdProvider.overrideWithValue(3),
      currentRoleProvider.overrideWithValue(role),
    ],
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return adapter;
}

void main() {
  testWidgets('an empty employee form says what is missing and sends nothing', (
    tester,
  ) async {
    final adapter = await _pump(tester, EmployeeFormSheet.create);

    await tester.tap(find.widgetWithText(AppButton, 'Добавить сотрудника'));
    await tester.pumpAndSettle();

    expect(find.text('Выберите роль'), findsOneWidget);
    expect(find.text('Выберите пол'), findsOneWidget);
    expect(adapter.requests, isEmpty);
  });

  testWidgets('a manager is offered Admin and User, never Manager', (
    tester,
  ) async {
    await _pump(tester, EmployeeFormSheet.create);

    expect(find.text('Администратор'), findsOneWidget);
    expect(find.text('Пользователь'), findsOneWidget);
    expect(find.text('Менеджер'), findsNothing);
  });

  testWidgets('an admin is offered only User', (tester) async {
    await _pump(tester, EmployeeFormSheet.create, role: Role.admin);

    expect(find.text('Пользователь'), findsOneWidget);
    expect(find.text('Администратор'), findsNothing);
  });

  testWidgets('a new employee goes out as form fields with the role number', (
    tester,
  ) async {
    final adapter = await _pump(tester, EmployeeFormSheet.create);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Назаров Рустам');
    await tester.enterText(fields.at(1), '+992 90 012-34-56');
    await tester.tap(find.text('Администратор'));
    await tester.tap(find.text('Мужской'));
    await tester.enterText(fields.last, 'Душанбе');
    await tester.tap(find.widgetWithText(AppButton, 'Добавить сотрудника'));
    await tester.pumpAndSettle();

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/Employees');
    expect(_fields(request), {
      'FullName': 'Назаров Рустам',
      'PhoneNumber': '+992900123456',
      'Address': 'Душанбе',
      'Role': '0',
      'Gender': '0',
      'CenterId': '3',
    });
    expect(find.byType(EmployeeFormSheet), findsNothing);
  });

  testWidgets('an edit sends the employee id with the status', (tester) async {
    final employee = Employee.fromJson(const {
      'id': 9,
      'fullName': 'Назаров Рустам',
      'phoneNumber': '992900123456',
      'address': 'Душанбе',
      'role': 'Admin',
      'gender': 0,
      'activeStatus': 0,
    });
    final adapter = await _pump(
      tester,
      (context) => EmployeeFormSheet.edit(context, employee),
    );

    await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
    await tester.pumpAndSettle();

    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/Employees');
    final fields = _fields(request);
    expect(fields['Id'], '9');
    // The role did not change, so it stays out: the server would replace every role.
    expect(fields.containsKey('Role'), isFalse);
    expect(fields['ActiveStatus'], '0');
    expect(fields.containsKey('CenterId'), isFalse);
  });

  testWidgets('the mentor form needs no address and sends the branch', (
    tester,
  ) async {
    final adapter = await _pump(tester, MentorFormSheet.create);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Каримов Али');
    await tester.enterText(fields.at(1), '+992 90 012-34-56');
    await tester.tap(find.text('Мужской'));
    await tester.tap(find.widgetWithText(AppButton, 'Добавить ментора'));
    await tester.pumpAndSettle();

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/Mentor');
    final sent = _fields(request);
    expect(sent['FullName'], 'Каримов Али');
    expect(sent['CenterId'], '3');
    expect(sent.containsKey('Address'), isFalse);
  });
}

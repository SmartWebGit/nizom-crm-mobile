import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/employees/data/employees_repository.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/screens/employee_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_file_picker.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/routed_app.dart';

final _l10n = AppLocalizationsRu();

void main() {
  Future<({FakeHttpAdapter adapter, List<OpenedRoute> opened})> pump(
    WidgetTester tester,
    Role role, {
    List<Object> logins = const [],
    String? document = '/uploads/passport.jpg',
    String employeeRole = 'User',
    int centerId = 3,
    int? chosenCenter = 3,
    bool readOnly = false,
    FakeFilePicker? picker,
  }) async {
    final adapter = FakeHttpAdapter((options) async {
      return switch (options.path) {
        '/Employees/8' => jsonBody({
          'statusCode': 200,
          'data': {
            'id': 8,
            'fullName': 'Лола Саидова',
            'phoneNumber': '+992900101051',
            'address': 'Душанбе, Рудаки 12',
            'role': employeeRole,
            'centerId': centerId,
            'username': 'lola',
            'documentPath': document,
          },
        }),
        '/Audit/logins' => jsonBody({
          'statusCode': 200,
          'data': logins,
          'pageNumber': 1,
          'pageSize': 10,
          'totalPages': 1,
          'totalRecords': logins.length,
        }),
        _ => jsonBody({'statusCode': 200, 'data': <Object>[]}),
      };
    });
    await tester.binding.setSurfaceSize(const Size(420, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final opened = await pumpRoutedApp(
      tester,
      const EmployeeScreen(employeeId: 8),
      scaffold: false,
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        currentUserProvider.overrideWithValue(
          AuthUser(
            id: '4',
            principalId: '4',
            fullName: 'Нигина',
            role: role,
            centerId: '3',
          ),
        ),
        isReadOnlyProvider.overrideWithValue(readOnly),
        effectiveCenterIdProvider.overrideWithValue(chosenCenter),
        appFilePickerProvider.overrideWithValue(picker ?? FakeFilePicker()),
      ],
    );
    return (adapter: adapter, opened: opened);
  }

  Iterable<RequestOptions> logins(FakeHttpAdapter adapter) =>
      adapter.requests.where((options) => options.path == '/Audit/logins');

  testWidgets('a Manager sees the last sign-ins of this person', (
    tester,
  ) async {
    final screen = await pump(
      tester,
      Role.manager,
      logins: [
        {
          'id': 2,
          'occurredAt': '2026-12-24T08:12:00+05:00',
          'result': 'Success',
          'ipAddress': '10.0.0.1',
        },
        {
          'id': 1,
          'occurredAt': '2026-12-23T21:40:00+05:00',
          'result': 'InvalidPassword',
        },
      ],
    );
    final query = logins(screen.adapter).single.queryParameters;
    expect(query['userId'], 8);
    // The server refuses a period of 366 days and more.
    final from = parseDay(query['from'])!;
    final to = parseDay(query['to'])!;
    expect(to.difference(from).inDays, inInclusiveRange(300, 365));

    expect(find.text('24.12.2026 08:12'), findsOneWidget);
    expect(find.text('10.0.0.1'), findsOneWidget);
    expect(find.text('23.12.2026 21:40'), findsOneWidget);
  });

  testWidgets('nobody signed in yet', (tester) async {
    await pump(tester, Role.manager);
    expect(find.text(_l10n.employeeNoLogins), findsOneWidget);
  });

  testWidgets('an Admin sees neither the sign-ins nor the timesheet', (
    tester,
  ) async {
    final screen = await pump(tester, Role.admin);
    expect(find.text('Лола Саидова'), findsOneWidget);
    expect(find.text(_l10n.employeeRecentLogins), findsNothing);
    expect(logins(screen.adapter), isEmpty);
    expect(find.text(_l10n.timesheetTitle), findsNothing);
  });

  testWidgets('a Manager goes on to the person\'s timesheet', (tester) async {
    final screen = await pump(tester, Role.manager);
    await tester.tap(find.text(_l10n.timesheetTitle));
    await tester.pumpAndSettle();
    expect(
      screen.opened.single.location,
      AppRoutes.timesheetPerson(mentor: false, id: 8),
    );
  });

  testWidgets('the document: its kind, or an offer to upload one', (
    tester,
  ) async {
    await pump(tester, Role.manager);
    expect(find.text('JPG'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    await pump(tester, Role.manager, document: null);
    expect(find.text(_l10n.mentorDocumentNone), findsOneWidget);
    expect(find.text(_l10n.photoUpload), findsOneWidget);
  });

  testWidgets('an uploaded document keeps the address and reloads the card', (
    tester,
  ) async {
    final screen = await pump(
      tester,
      Role.manager,
      document: null,
      picker: FakeFilePicker(file: FakeFilePicker.pdf()),
    );
    int cards() => screen.adapter.requests
        .where((r) => r.method == 'GET' && r.path == '/Employees/8')
        .length;
    final before = cards();
    await tester.tap(find.text(_l10n.photoUpload));
    await tester.pumpAndSettle();

    final put = screen.adapter.requests.singleWhere((r) => r.method == 'PUT');
    expect(put.path, '/Employees');
    final form = put.data as FormData;
    // The server wipes an address the form does not name.
    expect(
      {for (final field in form.fields) field.key: field.value},
      {'Id': '8', 'Address': 'Душанбе, Рудаки 12'},
    );
    expect(form.files.single.key, 'Document');
    expect(form.files.single.value.filename, 'contract.pdf');
    expect(find.text(_l10n.mentorDocumentSaved), findsOneWidget);
    expect(cards(), before + 1);
  });

  testWidgets('a paused subscription locks the upload', (tester) async {
    final picker = FakeFilePicker(file: FakeFilePicker.pdf());
    final screen = await pump(
      tester,
      Role.manager,
      document: null,
      readOnly: true,
      picker: picker,
    );
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, _l10n.photoUpload))
          .locked,
      isTrue,
    );
    await tester.tap(find.text(_l10n.photoUpload));
    await tester.pump(const Duration(seconds: 1));
    expect(picker.asked, isEmpty);
    expect(screen.adapter.requests.where((r) => r.method == 'PUT'), isEmpty);
  });

  testWidgets('no way to a timesheet that has no row for this person', (
    tester,
  ) async {
    await pump(tester, Role.superAdmin);
    expect(find.text(_l10n.timesheetTitle), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    // Another branch is chosen.
    await pump(tester, Role.superAdmin, centerId: 4);
    expect(find.text(_l10n.timesheetTitle), findsNothing);
    await tester.pumpWidget(const SizedBox());

    await pump(tester, Role.superAdmin, employeeRole: 'SuperAdmin');
    expect(find.text(_l10n.timesheetTitle), findsNothing);
    await tester.pumpWidget(const SizedBox());

    // No branch is chosen yet.
    await pump(tester, Role.superAdmin, chosenCenter: null);
    expect(find.text(_l10n.timesheetTitle), findsNothing);
  });

  test('a new photo keeps the address too', () async {
    final adapter = FakeHttpAdapter.json({'statusCode': 200});
    final repository = EmployeesRepository(fakeDio(adapter));
    await repository.updatePhoto(8, [1, 2], 'face.jpg', address: 'Хуҷанд');
    await repository.updatePhoto(8, [1, 2], 'face.jpg', address: null);

    final forms = [
      for (final request in adapter.requests) request.data as FormData,
    ];
    expect(
      [for (final form in forms) form.files.single.key],
      ['Image', 'Image'],
    );
    expect(
      [
        for (final form in forms)
          form.fields.singleWhere((field) => field.key == 'Address').value,
      ],
      ['Хуҷанд', ''],
    );
  });
}

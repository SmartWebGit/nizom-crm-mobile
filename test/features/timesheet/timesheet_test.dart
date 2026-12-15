import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/timesheet_day_status.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/timesheet/data/timesheet_repository.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_forms.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/screens/timesheet_person_screen.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/screens/timesheet_screen.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_mark_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

Map<String, Object?> _day(
  String date, {
  bool planned = true,
  bool worked = true,
  int? reason,
  bool exception = false,
  String? comment,
}) => {
  'date': date,
  'isHoliday': false,
  'isPlanned': planned,
  'isWorked': worked,
  'hours': worked ? 8 : 0,
  'reason': reason,
  'isException': exception,
  'comment': comment,
};

Map<String, Object?> _sheet({bool confirmed = false, bool locked = false}) => {
  'year': 2026,
  'month': 10,
  'isConfirmed': confirmed,
  'confirmedByName': confirmed ? 'Менеджер Один' : null,
  'holidays': [
    {'id': 3, 'date': '2026-10-05', 'name': 'Наврӯз'},
  ],
  'people': [
    {
      'kind': 'Employee',
      'employeeUserId': 50,
      'fullName': 'Алиев Али',
      'role': 'Admin',
      'isReadOnly': false,
      'isPayrollLocked': locked,
      'hasSchedule': true,
      'workDays': '1,2,3,4,5',
      'hoursPerDay': 8,
      'plannedDays': 21,
      'workedDays': 20,
      'plannedHours': 168,
      'workedHours': 160,
      'days': [
        _day('2026-10-01'),
        _day(
          '2026-10-06',
          worked: false,
          reason: 0,
          exception: true,
          comment: 'справка',
        ),
      ],
    },
    {
      'kind': 'Mentor',
      'mentorId': 7,
      'fullName': 'Каримов Акбар',
      'isReadOnly': true,
      'isPayrollLocked': false,
      'hasSchedule': false,
      'plannedDays': 12,
      'workedDays': 10,
      'days': [_day('2026-10-05'), _day('2026-10-07', worked: false)],
    },
    {
      'kind': 'Employee',
      'employeeUserId': 51,
      'fullName': 'Без Графика',
      'hasSchedule': false,
      'plannedDays': 0,
      'workedDays': 0,
      'days': <Object>[],
    },
  ],
};

void main() {
  group('domain', () {
    test('a month reads people, holidays, schedule days and marks', () {
      final month = TimesheetMonth.fromJson(_sheet(confirmed: true));
      expect(month.isConfirmed, isTrue);
      expect(month.confirmedByName, 'Менеджер Один');
      expect(month.holidays.single.name, 'Наврӯз');
      final employee = month.person(mentor: false, id: 50)!;
      expect(employee.workDays, {
        Weekday.monday,
        Weekday.tuesday,
        Weekday.wednesday,
        Weekday.thursday,
        Weekday.friday,
      });
      expect(employee.notable.single.reason, TimesheetAbsenceReason.sick);
      expect(employee.notable.single.comment, 'справка');
      final mentor = month.person(mentor: true, id: 7)!;
      expect(mentor.isReadOnly, isTrue);
      expect(mentor.notable, hasLength(2));
      expect(month.person(mentor: true, id: 50), isNull);
    });

    test('the mark body leaves out what does not belong to the status', () {
      final dates = TimesheetRules.range(
        DateTime(2026, 10, 6),
        DateTime(2026, 10, 8),
      );
      expect(dates, hasLength(3));
      expect(
        TimesheetMarkForm(
          employeeUserId: 50,
          dates: dates,
          status: TimesheetDayStatus.absent,
          reason: TimesheetAbsenceReason.sick,
          hours: 5,
          comment: ' справка ',
        ).toJson(),
        {
          'employeeUserId': 50,
          'dates': ['2026-10-06', '2026-10-07', '2026-10-08'],
          'status': 1,
          'reason': 0,
          'comment': 'справка',
        },
      );
      final clear = TimesheetMarkForm(
        employeeUserId: 50,
        dates: dates,
        status: null,
      ).toJson();
      expect(clear['status'], isNull);
      expect(clear.containsKey('reason'), isFalse);
      expect(
        TimesheetMarkForm(
          employeeUserId: 50,
          dates: dates,
          status: TimesheetDayStatus.worked,
          hours: 6.5,
        ).toJson()['hours'],
        6.5,
      );
    });

    test('the schedule body names weekdays in order', () {
      expect(
        TimesheetScheduleForm(
          workDays: {Weekday.saturday, Weekday.monday, Weekday.wednesday},
          hoursPerDay: 8,
          effectiveFrom: DateTime(2026, 11),
        ).toJson(),
        {'workDays': '1,3,6', 'hoursPerDay': 8, 'effectiveFrom': '2026-11-01'},
      );
    });

    test('hours accept a comma and refuse nonsense', () {
      expect(TimesheetRules.parseHours('7,5'), 7.5);
      expect(TimesheetRules.validWorkedHours(''), isTrue);
      expect(TimesheetRules.validWorkedHours('25'), isFalse);
      expect(TimesheetRules.validScheduleHours('0'), isFalse);
      expect(TimesheetRules.validScheduleHours('8'), isTrue);
      expect(
        TimesheetRules.range(DateTime(2026, 10, 8), DateTime(2026, 10, 6)),
        isEmpty,
      );
    });
  });

  group('repository', () {
    test('every call goes to its path with its body or query', () async {
      final adapter = FakeHttpAdapter.json({'data': _sheet()});
      final repository = TimesheetRepository(fakeDio(adapter));
      await repository.month(year: 2026, month: 10, centerId: 3);
      await repository.markDays(
        TimesheetMarkForm(
          employeeUserId: 50,
          dates: [DateTime(2026, 10, 6)],
          status: null,
        ),
      );
      await repository.addHoliday(DateTime(2026, 10, 5), ' Наврӯз ');
      await repository.deleteHoliday(3);
      await repository.setConfirmed(confirmed: true, year: 2026, month: 10);
      await repository.setConfirmed(confirmed: false, year: 2026, month: 10);
      final calls = [for (final r in adapter.requests) '${r.method} ${r.path}'];
      expect(calls, [
        'GET /Timesheet',
        'PUT /Timesheet/days',
        'POST /Timesheet/holidays',
        'DELETE /Timesheet/holidays/3',
        'POST /Timesheet/confirm',
        'DELETE /Timesheet/confirm',
      ]);
      expect(adapter.requests.first.queryParameters, {
        'year': 2026,
        'month': 10,
        'centerId': 3,
      });
      expect((adapter.requests[2].data as Map)['name'], 'Наврӯз');
      expect(adapter.requests[4].queryParameters, {'year': 2026, 'month': 10});
    });
  });

  group('rights', () {
    test('only the manager and the super admin open the timesheet', () {
      for (final path in ['/timesheet', '/timesheet/employee/50']) {
        expect(canAccessPath(Role.manager, path), isTrue, reason: path);
        expect(canAccessPath(Role.superAdmin, path), isTrue, reason: path);
        expect(canAccessPath(Role.admin, path), isFalse, reason: path);
        expect(canAccessPath(Role.mentor, path), isFalse, reason: path);
      }
    });
  });

  group('screens', () {
    Future<FakeHttpAdapter> pump(
      WidgetTester tester,
      Widget child, {
      Map<String, Object?>? sheet,
      bool readOnly = false,
      Role role = Role.manager,
      int writeStatus = 200,
    }) async {
      final adapter = FakeHttpAdapter(
        (options) async => options.method == 'GET'
            ? jsonBody({'statusCode': 200, 'data': sheet ?? _sheet()})
            : jsonBody({
                'statusCode': writeStatus,
                'data': null,
                'message': writeStatus == 200 ? null : 'Табель месяца проверен',
              }, statusCode: writeStatus),
      );
      await tester.binding.setSurfaceSize(const Size(400, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        child,
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          isReadOnlyProvider.overrideWithValue(readOnly),
          currentRoleProvider.overrideWithValue(role),
          effectiveCenterIdProvider.overrideWithValue(3),
        ],
      );
      await tester.pumpAndSettle();
      return adapter;
    }

    testWidgets('the month lists holidays and people with their warnings', (
      tester,
    ) async {
      await pump(tester, const TimesheetScreen());
      expect(find.text('Табель ещё не проверен'), findsOneWidget);
      expect(find.text('Наврӯз'), findsOneWidget);
      expect(find.text('Алиев Али'), findsOneWidget);
      expect(find.text('Каримов Акбар'), findsOneWidget);
      expect(find.text('По журналу'), findsOneWidget);
      expect(find.text('Нет графика'), findsOneWidget);
    });

    testWidgets('"checked" sends one confirm request', (tester) async {
      final adapter = await pump(tester, const TimesheetScreen());
      await tester.tap(find.widgetWithText(AppButton, 'Отметить проверенным'));
      await tester.pumpAndSettle();
      final post = adapter.requests.firstWhere((r) => r.method == 'POST');
      expect(post.path, '/Timesheet/confirm');
      expect(post.queryParameters['centerId'], 3);
    });

    testWidgets('an employee card marks a range of days in one request', (
      tester,
    ) async {
      final adapter = await pump(
        tester,
        const TimesheetPersonScreen(isMentor: false, personId: 50),
      );
      expect(find.text('20 из 21'), findsOneWidget);
      expect(find.textContaining('справка'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, 'Отметить дни'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
      await tester.pumpAndSettle();

      final put = adapter.requests.firstWhere((r) => r.method == 'PUT');
      expect(put.path, '/Timesheet/days');
      final body = put.data as Map;
      expect(body['employeeUserId'], 50);
      expect(body['status'], 1);
      expect(body['dates'], hasLength(1));
    });

    testWidgets('a checked month, an approved salary and a teacher cannot be '
        'marked', (tester) async {
      await pump(
        tester,
        const TimesheetPersonScreen(isMentor: false, personId: 50),
        sheet: _sheet(confirmed: true),
      );
      final button = tester.widget<AppButton>(
        find.widgetWithText(AppButton, 'Отметить дни'),
      );
      expect(button.onPressed, isNull);
      expect(find.textContaining('снимите отметку'), findsOneWidget);
    });

    testWidgets('a teacher\'s card only shows the days from the journal', (
      tester,
    ) async {
      await pump(
        tester,
        const TimesheetPersonScreen(isMentor: true, personId: 7),
      );
      expect(find.widgetWithText(AppButton, 'Отметить дни'), findsNothing);
      expect(find.text('Проведены уроки'), findsOneWidget);
      expect(find.text('Уроки не проведены'), findsOneWidget);
    });

    testWidgets('a refusal (409) stays in the sheet with the server reason', (
      tester,
    ) async {
      await pump(
        tester,
        const TimesheetPersonScreen(isMentor: false, personId: 50),
        writeStatus: 409,
      );
      await tester.tap(find.widgetWithText(AppButton, 'Отметить дни'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
      await tester.pumpAndSettle();
      expect(find.text('Табель месяца проверен'), findsOneWidget);
      expect(find.byType(TimesheetMarkSheet), findsOneWidget);
    });

    testWidgets('"worked" sends the hours and no reason', (tester) async {
      final adapter = await pump(
        tester,
        const TimesheetPersonScreen(isMentor: false, personId: 50),
      );
      await tester.tap(find.widgetWithText(AppButton, 'Отметить дни'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Работал').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, '6,5');
      await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
      await tester.pumpAndSettle();
      final body =
          adapter.requests.firstWhere((r) => r.method == 'PUT').data as Map;
      expect(body['status'], 0);
      expect(body['hours'], 6.5);
      expect(body.containsKey('reason'), isFalse);
    });

    testWidgets('a paused subscription sends nothing', (tester) async {
      final adapter = await pump(
        tester,
        const TimesheetScreen(),
        readOnly: true,
      );
      await tester.tap(find.widgetWithText(AppButton, 'Отметить проверенным'));
      await tester.pumpAndSettle();
      expect(adapter.requests.where((r) => r.method != 'GET'), isEmpty);
    });

    testWidgets('a checked month offers no new holiday', (tester) async {
      await pump(
        tester,
        const TimesheetScreen(),
        sheet: _sheet(confirmed: true),
      );
      final add = tester.widget<AppButton>(
        find.widgetWithText(AppButton, 'Добавить праздник'),
      );
      expect(add.onPressed, isNull);
      expect(find.widgetWithText(AppButton, 'Снять отметку'), findsOneWidget);
    });

    testWidgets('a super admin names the branch of a holiday', (tester) async {
      final adapter = await pump(
        tester,
        const TimesheetScreen(),
        role: Role.superAdmin,
      );
      await tester.tap(find.widgetWithText(AppButton, 'Добавить праздник'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Наврӯз');
      await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
      await tester.pumpAndSettle();
      final post = adapter.requests.firstWhere((r) => r.method == 'POST');
      expect(post.path, '/Timesheet/holidays');
      expect((post.data as Map)['centerId'], 3);
    });
  });
}

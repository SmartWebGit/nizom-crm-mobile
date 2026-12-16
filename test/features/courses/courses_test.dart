import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/courses/data/courses_repository.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_form.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/screens/course_screen.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/screens/courses_screen.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/widgets/course_form_sheet.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

import '../../support/fake_file_picker.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

Map<String, Object?> _course({int status = 0}) => {
  'id': 9,
  'courseName': 'Английский',
  'description': 'Уровни A1–B1',
  'durationInMonth': 6,
  'price': 450.0,
  'status': status,
  'centerId': 3,
  'centerName': null,
};

void main() {
  group('domain', () {
    test('a course reads its fields and status', () {
      final course = Course.fromJson(_course(status: 2));
      expect(course.name, 'Английский');
      expect(course.price, 450);
      expect(course.durationInMonth, 6);
      expect(course.status, GroupStatus.completed);
      expect(course.centerId, 3);
    });

    test('the form checks months and price and sends form fields', () {
      expect(CourseFormRules.parseDuration('0'), isNull);
      expect(CourseFormRules.parseDuration('61'), isNull);
      expect(CourseFormRules.parseDuration('6'), 6);
      expect(CourseFormRules.parsePrice('1 250,5'), 1250.5);
      expect(CourseFormRules.parsePrice('-1'), isNull);
      expect(CourseFormRules.validName('  '), isFalse);
      const form = CourseForm(
        name: ' Math ',
        description: '',
        durationInMonth: 6,
        price: 450,
        status: GroupStatus.active,
      );
      final fields = Map.fromEntries(form.toFields(id: 9, centerId: 3));
      expect(fields['Id'], '9');
      expect(fields['CourseName'], 'Math');
      expect(fields['Status'], '0');
      expect(fields['CenterId'], '3');
    });

    test('staff may open courses and a course card; a mentor may not', () {
      for (final role in [Role.admin, Role.manager, Role.superAdmin]) {
        expect(canAccessPath(role, AppRoutes.courses), isTrue);
        expect(canAccessPath(role, AppRoutes.courseCard(9)), isTrue);
      }
      expect(canAccessPath(Role.mentor, AppRoutes.courses), isFalse);
      expect(canAccessPath(Role.mentor, AppRoutes.courseCard(9)), isFalse);
    });
  });

  group('repository', () {
    test('the list asks the filter with name, status and branch', () async {
      final adapter = FakeHttpAdapter.json({
        'statusCode': 200,
        'data': [_course()],
        'pageNumber': 1,
        'pageSize': 20,
        'totalPages': 1,
        'totalRecords': 1,
      });
      final page = await CoursesRepository(fakeDio(adapter)).getPage(
        pageNumber: 1,
        pageSize: 20,
        name: 'Анг',
        status: GroupStatus.inactive,
        durationInMonth: 6,
        centerId: 3,
      );
      final request = adapter.requests.single;
      expect(request.path, '/Course/filter');
      expect(request.queryParameters['durationInMonth'], 6);
      expect(request.queryParameters['name'], 'Анг');
      expect(request.queryParameters['status'], 1);
      expect(request.queryParameters['centerId'], 3);
      expect(page.data.single.name, 'Английский');
    });

    test(
      'income keeps the course row, not a cluster with the same id',
      () async {
        final adapter = FakeHttpAdapter.json({
          'statusCode': 200,
          'data': [
            {'courseId': 9, 'isCluster': true, 'actualMonthlyIncome': 1},
            {
              'courseId': 9,
              'isCluster': false,
              'activeGroupsCount': 2,
              'totalStudentsCount': 18,
              'expectedMonthlyIncome': 5400,
              'actualMonthlyIncome': 3000,
            },
          ],
        });
        final income = await CoursesRepository(fakeDio(adapter))
            .income(9, year: 2026, month: 12);
        expect(income?.students, 18);
        expect(income?.actual, 3000);
        expect(adapter.requests.single.queryParameters['month'], 12);
      },
    );

    test('an edit sends multipart with the id and the branch', () async {
      final adapter = FakeHttpAdapter.json({'statusCode': 200});
      await CoursesRepository(fakeDio(adapter)).update(
        9,
        const CourseForm(
          name: 'A',
          description: '',
          durationInMonth: 3,
          price: 100,
          status: GroupStatus.active,
        ),
        centerId: 3,
      );
      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.path, '/Course');
      final fields = Map.fromEntries((request.data as FormData).fields);
      expect(fields['Id'], '9');
      expect(fields['CenterId'], '3');
      expect((request.data as FormData).files, isEmpty);
    });
  });

  group('screens', () {
    Future<FakeHttpAdapter> pump(
      WidgetTester tester,
      Widget child, {
      Role role = Role.manager,
      FakeFilePicker? picker,
    }) async {
      final adapter = FakeHttpAdapter((options) async {
        if (options.path == '/Course/filter') {
          return jsonBody({
            'statusCode': 200,
            'data': [_course(), _course(status: 1)..['id'] = 10],
            'pageNumber': 1,
            'pageSize': 20,
            'totalPages': 1,
            'totalRecords': 2,
          });
        }
        if (options.path == '/Course/9') {
          return jsonBody({'statusCode': 200, 'data': _course()});
        }
        if (options.path == '/Course/9/groups') {
          return jsonBody({
            'statusCode': 200,
            'data': {
              'groups': [
                {
                  'id': 41,
                  'name': 'English A1 — утро',
                  'status': 0,
                  'currentStudentsCount': 12,
                  'mentor': {'id': 17, 'fullName': 'Рустам Назаров'},
                },
              ],
              'count': 1,
            },
          });
        }
        return jsonBody({'statusCode': 200, 'data': <Object?>[]});
      });
      await tester.binding.setSurfaceSize(const Size(400, 2000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        child,
        scaffold: false,
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          isReadOnlyProvider.overrideWithValue(false),
          currentRoleProvider.overrideWithValue(role),
          effectiveCenterIdProvider.overrideWithValue(3),
          if (picker != null) appFilePickerProvider.overrideWithValue(picker),
        ],
      );
      await tester.pumpAndSettle();
      return adapter;
    }

    testWidgets('the list shows courses with price, months and a status', (
      tester,
    ) async {
      await pump(tester, const CoursesScreen());
      expect(find.text('Курсы'), findsOneWidget);
      expect(find.text('2 курса'), findsOneWidget);
      expect(find.text('Английский'), findsNWidgets(2));
      expect(find.textContaining('6 месяцев'), findsWidgets);
      expect(find.text('Неактивен'), findsOneWidget);
      expect(find.byTooltip('Новый курс'), findsOneWidget);
    });

    testWidgets('the length filter asks the server for that many months', (
      tester,
    ) async {
      final adapter = await pump(tester, const CoursesScreen());
      expect(
        adapter.requests.last.queryParameters.containsKey('durationInMonth'),
        isFalse,
      );

      await tester.tap(find.text('Длительность'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('6 месяцев').last);
      await tester.pumpAndSettle();

      expect(adapter.requests.last.path, '/Course/filter');
      expect(adapter.requests.last.queryParameters['durationInMonth'], 6);
    });

    testWidgets('the card shows the facts and the groups', (tester) async {
      await pump(tester, const CourseScreen(courseId: 9));
      expect(find.text('Английский'), findsOneWidget);
      expect(find.text('Уровни A1–B1'), findsOneWidget);
      expect(find.text('English A1 — утро'), findsOneWidget);
      expect(find.byTooltip('Действия с курсом'), findsOneWidget);
    });

    testWidgets('a picked picture goes as ImageFile, none keeps the old one', (
      tester,
    ) async {
      final picker = FakeFilePicker(file: FakeFilePicker.pdf('cover.png'));
      final adapter = await pump(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => CourseFormSheet.create(context),
              child: const Text('open'),
            ),
          ),
        ),
        picker: picker,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final fields = find.byType(AppTextField);
      await tester.enterText(fields.at(0), 'Математика');
      await tester.enterText(fields.at(1), '9');
      await tester.enterText(fields.at(2), '300');
      await tester.ensureVisible(find.text('Выбрать'));
      await tester.tap(find.text('Выбрать'));
      await tester.pumpAndSettle();
      expect(picker.asked.single, AppFilePicker.imageExtensions);
      expect(find.text('cover.png'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'Добавить курс'));
      await tester.pumpAndSettle();
      final post = adapter.requests.singleWhere((r) => r.method == 'POST');
      final files = (post.data as FormData).files;
      expect(files.single.key, 'ImageFile');
      expect(files.single.value.filename, 'cover.png');
    });

    testWidgets('a new course is sent with its fields', (tester) async {
      final adapter = await pump(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => CourseFormSheet.create(context),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final fields = find.byType(AppTextField);
      await tester.enterText(fields.at(0), 'Математика');
      await tester.enterText(fields.at(1), '9');
      await tester.enterText(fields.at(2), '300');
      await tester.tap(find.widgetWithText(AppButton, 'Добавить курс'));
      await tester.pumpAndSettle();
      final post = adapter.requests.singleWhere((r) => r.method == 'POST');
      expect(post.path, '/Course');
      final sent = Map.fromEntries((post.data as FormData).fields);
      expect(sent['CourseName'], 'Математика');
      expect(sent['DurationInMonth'], '9');
      expect(sent['Price'], '300');
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/unmarked/data/unmarked_repository.dart';
import 'package:nizom_crm_mobile/features/unmarked/domain/unmarked_filter.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/screens/unmarked_lessons_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

Map<String, Object?> _lesson(int id, {bool unplanned = false}) => {
  'lessonId': id,
  'lessonDate': '2026-12-02',
  'groupId': 94,
  'groupName': 'Математика 9 класс',
  'mentorId': 45,
  'mentorName': 'Умед Джураев',
  'studentsCount': 10,
  'isUnplanned': unplanned,
};

void main() {
  test('a lesson reads its teacher and students', () {
    final lesson = UnmarkedLesson.fromJson(_lesson(1, unplanned: true));
    expect(lesson.mentorName, 'Умед Джураев');
    expect(lesson.studentsCount, 10);
    expect(lesson.isUnplanned, isTrue);
  });

  test('the repository passes the filters of the web', () async {
    final adapter = FakeHttpAdapter.json({
      'statusCode': 200,
      'data': [_lesson(1)],
      'pageNumber': 1,
      'pageSize': 20,
      'totalPages': 1,
      'totalRecords': 1,
    });
    await UnmarkedRepository(fakeDio(adapter)).getPage(
      pageNumber: 1,
      pageSize: 20,
      filter: UnmarkedFilter(
        from: DateTime(2026, 11),
        to: DateTime(2026, 11, 30),
        groupId: 94,
        mentorId: 45,
      ),
      centerId: 3,
    );
    final query = adapter.requests.single.queryParameters;
    expect(adapter.requests.single.path, '/Journal/unmarked-lessons');
    expect(query['from'], '2026-11-01');
    expect(query['to'], '2026-11-30');
    expect(query['groupId'], 94);
    expect(query['mentorId'], 45);
    expect(query['centerId'], 3);
  });

  test('staff open the list; a mentor does not', () {
    expect(canAccessPath(Role.manager, AppRoutes.unmarkedLessons), isTrue);
    expect(canAccessPath(Role.mentor, AppRoutes.unmarkedLessons), isFalse);
  });

  Future<FakeHttpAdapter> pump(
    WidgetTester tester, {
    Role role = Role.manager,
    int? pickedCenter,
    UnmarkedFilter? filter,
  }) async {
    final adapter = FakeHttpAdapter((options) async {
      if (options.path == '/Journal/unmarked-lessons') {
        return jsonBody({
          'statusCode': 200,
          'data': [_lesson(1), _lesson(2, unplanned: true)],
          'pageNumber': 1,
          'pageSize': 20,
          'totalPages': 1,
          'totalRecords': 2,
        });
      }
      if (options.method == 'GET') {
        return jsonBody({'statusCode': 200, 'data': <Object?>[]});
      }
      return jsonBody({'statusCode': 200, 'data': null});
    });
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      UnmarkedLessonsScreen(initialFilter: filter),
      scaffold: false,
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        isReadOnlyProvider.overrideWithValue(false),
        currentRoleProvider.overrideWithValue(role),
        centerIdFilterProvider.overrideWithValue(pickedCenter),
      ],
    );
    await tester.pumpAndSettle();
    return adapter;
  }

  testWidgets('lists the lessons; picked ones are marked held at once', (
    tester,
  ) async {
    final adapter = await pump(tester);
    expect(find.text('2 урока'), findsOneWidget);
    expect(find.text('Математика 9 класс'), findsNWidgets(2));
    expect(find.text('Внеплановый урок'), findsOneWidget);

    await tester.tap(find.byTooltip('Выбрать уроки'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Математика 9 класс').first);
    await tester.tap(find.text('Математика 9 класс').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(AppButton, 'Отметить проведёнными · 2'),
    );
    await tester.pumpAndSettle();

    final put = adapter.requests.singleWhere((r) => r.method == 'PUT');
    expect(put.path, '/Journal/lessons/held');
    expect((put.data as Map)['lessonIds'], unorderedEquals([1, 2]));
    expect((put.data as Map)['isHeld'], isTrue);
  });

  testWidgets("opened from a salary: only that teacher's month is asked for", (
    tester,
  ) async {
    final adapter = await pump(
      tester,
      filter: UnmarkedFilter(
        from: DateTime(2026, 8),
        to: DateTime(2026, 8, 31),
        mentorId: 5,
      ),
    );
    // Not the whole branch first and the teacher after it.
    final asked = adapter.requests.singleWhere(
      (r) => r.path == '/Journal/unmarked-lessons',
    );
    expect(asked.queryParameters, containsPair('mentorId', 5));
    expect(asked.queryParameters, containsPair('from', '2026-08-01'));
    expect(asked.queryParameters, containsPair('to', '2026-08-31'));
    expect(find.text('2 урока'), findsOneWidget);
  });

  testWidgets('a super admin without a branch is asked to pick one', (
    tester,
  ) async {
    final adapter = await pump(tester, role: Role.superAdmin);
    expect(find.textContaining('Выберите филиал'), findsOneWidget);
    expect(
      adapter.requests.where((r) => r.path == '/Journal/unmarked-lessons'),
      isEmpty,
    );
  });
}

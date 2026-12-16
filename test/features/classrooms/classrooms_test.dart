import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/classrooms/data/classrooms_repository.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom_form.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/screens/classroom_screen.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/screens/classrooms_screen.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

Map<String, Object?> _room({bool active = true}) => {
  'id': 4,
  'name': 'Кабинет 204',
  'description': 'Проектор',
  'capacity': 14,
  'isActive': active,
  'centerId': 3,
  'center': {'id': 3, 'name': 'Nizom Душанбе'},
};

void main() {
  group('domain', () {
    test('a classroom reads its branch from the nested center', () {
      final room = Classroom.fromJson(_room(active: false));
      expect(room.capacity, 14);
      expect(room.isActive, isFalse);
      expect(room.centerName, 'Nizom Душанбе');
    });

    test('seats are optional, 1 to 200', () {
      expect(ClassroomFormRules.validCapacity(''), isTrue);
      expect(ClassroomFormRules.validCapacity('0'), isFalse);
      expect(ClassroomFormRules.validCapacity('201'), isFalse);
      expect(ClassroomFormRules.validCapacity('14'), isTrue);
    });

    test('staff may open classrooms and a card; a student may not', () {
      expect(canAccessPath(Role.admin, AppRoutes.classrooms), isTrue);
      expect(canAccessPath(Role.manager, AppRoutes.classroomCard(4)), isTrue);
      expect(canAccessPath(Role.student, AppRoutes.classroomCard(4)), isFalse);
    });
  });

  group('repository', () {
    test('create sends JSON with the branch only when given', () async {
      final adapter = FakeHttpAdapter.json({'statusCode': 200});
      const form = ClassroomForm(
        name: ' 204 ',
        description: '',
        capacity: 14,
        isActive: true,
      );
      await ClassroomsRepository(fakeDio(adapter)).create(form);
      await ClassroomsRepository(fakeDio(adapter)).create(form, centerId: 3);
      final first = adapter.requests.first.data as Map;
      expect(first['name'], '204');
      expect(first.containsKey('centerId'), isFalse);
      expect((adapter.requests.last.data as Map)['centerId'], 3);
    });

    test('an edit sends the id and the active flag', () async {
      final adapter = FakeHttpAdapter.json({'statusCode': 200});
      await ClassroomsRepository(fakeDio(adapter)).update(
        4,
        const ClassroomForm(
          name: '204',
          description: '',
          capacity: null,
          isActive: false,
        ),
      );
      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect((request.data as Map)['id'], 4);
      expect((request.data as Map)['isActive'], isFalse);
    });

    test('the day asks one date and reads the slots', () async {
      final adapter = FakeHttpAdapter.json({
        'statusCode': 200,
        'data': {
          'availableTimeSlots': [
            {
              'startTime': '09:00:00',
              'endTime': '10:30:00',
              'isAvailable': false,
              'occupiedBy': 'English A1',
            },
          ],
        },
      });
      final slots = await ClassroomsRepository(fakeDio(adapter))
          .daySlots(4, DateTime(2026, 12, 15));
      final request = adapter.requests.single;
      expect(request.path, '/Classroom/4/schedule');
      expect(request.queryParameters['startDate'], '2026-12-15');
      expect(request.queryParameters['endDate'], '2026-12-15');
      expect(slots.single.start, '09:00');
      expect(slots.single.occupiedBy, 'English A1');
    });
  });

  group('screens', () {
    Future<void> pump(WidgetTester tester, Widget child) async {
      final adapter = FakeHttpAdapter((options) async {
        if (options.path == '/Classroom') {
          return jsonBody({
            'statusCode': 200,
            'data': [_room(), _room(active: false)..['id'] = 5],
            'pageNumber': 1,
            'pageSize': 20,
            'totalPages': 1,
            'totalRecords': 2,
          });
        }
        if (options.path == '/Classroom/4') {
          return jsonBody({'statusCode': 200, 'data': _room()});
        }
        return jsonBody({
          'statusCode': 200,
          'data': {
            'availableTimeSlots': [
              {
                'startTime': '08:00:00',
                'endTime': '09:00:00',
                'isAvailable': true,
              },
              {
                'startTime': '09:00:00',
                'endTime': '10:30:00',
                'isAvailable': false,
                'occupiedBy': 'English A1 — утро',
              },
            ],
          },
        });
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
          currentRoleProvider.overrideWithValue(Role.admin),
          effectiveCenterIdProvider.overrideWithValue(3),
        ],
      );
      await tester.pumpAndSettle();
    }

    testWidgets('the list shows the rooms and a closed one', (tester) async {
      await pump(tester, const ClassroomsScreen());
      expect(find.text('Аудитории'), findsOneWidget);
      expect(find.text('Кабинет 204'), findsNWidgets(2));
      expect(find.text('Закрыта'), findsOneWidget);
      expect(find.byTooltip('Новая аудитория'), findsOneWidget);
    });

    testWidgets('the card shows the day: free and taken', (tester) async {
      await pump(tester, const ClassroomScreen(classroomId: 4));
      expect(find.text('Кабинет 204'), findsOneWidget);
      expect(find.text('Сегодня'), findsOneWidget);
      expect(find.text('Свободна'), findsOneWidget);
      expect(find.text('English A1 — утро'), findsOneWidget);
      expect(find.text('Занята'), findsOneWidget);
    });
  });
}

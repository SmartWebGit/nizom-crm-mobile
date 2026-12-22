import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom_option.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/providers/classroom_options_provider.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_option.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_form_sheet.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_option.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/record_sounds.dart';
import '../../support/test_app.dart';

final _group = Group.fromJson({
  'id': 41,
  'name': 'English A1 — утро',
  'description': 'Начальный уровень',
  'mentor': {'id': 17, 'fullName': 'Рустам Назаров'},
  'course': {'id': 9, 'courseName': 'Английский'},
  'classroom': {'id': 4, 'name': 'Кабинет 204', 'capacity': 14},
  'lessonDays': '1,3,5',
  'lessonStartTime': '09:00:00',
  'lessonEndTime': '10:30:00',
  'status': 0,
});

Map<String, String> _fields(RequestOptions request) =>
    Map.fromEntries((request.data as FormData).fields);

Future<FakeHttpAdapter> _pump(
  WidgetTester tester, {
  Group? group,
  List<ResponseBody Function()> answers = const [],
}) async {
  var call = 0;
  final adapter = FakeHttpAdapter(
    (_) async => answers.isEmpty
        ? jsonBody({'statusCode': 200})
        : answers[call < answers.length ? call++ : answers.length - 1](),
  );
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    Builder(
      builder: (context) => TextButton(
        onPressed: () => group == null
            ? GroupFormSheet.create(context)
            : GroupFormSheet.edit(context, group),
        child: const Text('open'),
      ),
    ),
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(false),
      courseOptionsProvider.overrideWith(
        (ref) async => const [CourseOption(id: 9, name: 'Английский')],
      ),
      activeMentorOptionsProvider.overrideWith(
        (ref) async => const [
          MentorOption(
            id: 17,
            fullName: 'Рустам Назаров',
            hasActiveContract: true,
          ),
          MentorOption(
            id: 18,
            fullName: 'Саидова Мадина',
            hasActiveContract: false,
          ),
        ],
      ),
      classroomOptionsProvider.overrideWith(
        (ref) async => const [
          ClassroomOption(id: 4, name: 'Кабинет 204', isActive: true),
          ClassroomOption(id: 5, name: 'Кабинет 205', isActive: false),
        ],
      ),
    ],
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return adapter;
}

void main() {
  testWidgets('edit starts from the group and sends it whole, classroom too', (
    tester,
  ) async {
    final adapter = await _pump(tester, group: _group);

    expect(find.text('Изменить группу'), findsOneWidget);
    expect(find.text('Английский'), findsOneWidget);
    expect(find.text('Рустам Назаров'), findsOneWidget);
    expect(find.text('Кабинет 204'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
    await tester.pumpAndSettle();

    expect(adapter.requests.single.method, 'PUT');
    expect(adapter.requests.single.path, '/Group/41');
    expect(_fields(adapter.requests.single), {
      'Name': 'English A1 — утро',
      'Description': 'Начальный уровень',
      'CourseId': '9',
      'MentorId': '17',
      'ClassroomId': '4',
      'LessonDays': '1,3,5',
      'LessonStartTime': '09:00',
      'LessonEndTime': '10:30',
      'ConfirmMentorConflicts': 'false',
    });
    expect(find.byType(GroupFormSheet), findsNothing);
    expect(find.text('Группа сохранена'), findsOneWidget);
  });

  testWidgets('an empty new group says what is missing and sends nothing', (
    tester,
  ) async {
    final adapter = await _pump(tester);

    expect(find.text('Новая группа'), findsOneWidget);
    expect(find.text('Например: English A1 — утро'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);
    expect(find.text('10:30'), findsOneWidget);
    expect(find.text('Необязательно'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Создать группу'));
    await tester.pumpAndSettle();

    expect(find.text('Введите название группы'), findsOneWidget);
    expect(find.text('Выберите курс'), findsOneWidget);
    expect(find.text('Выберите ментора'), findsOneWidget);
    expect(find.text('Выберите хотя бы один день'), findsOneWidget);
    expect(find.text('Укажите время'), findsNWidgets(2));
    expect(adapter.requests, isEmpty);
  });

  testWidgets(
    'no day picked is told by the phone, a refusal of the server too',
    (tester) async {
      await letTheLastAlarmPass(tester);
      final adapter = await _pump(
        tester,
        group: _group,
        answers: [
          () => jsonBody({'statusCode': 500}, statusCode: 500),
        ],
      );
      final played = recordSounds();
      final save = find.widgetWithText(AppButton, 'Сохранить');

      for (final day in ['Пн', 'Ср', 'Пт']) {
        await tester.tap(find.text(day));
        await tester.pumpAndSettle();
      }
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('Выберите хотя бы один день'), findsOneWidget);
      expect(played, [
        AppSound.off,
        AppSound.off,
        AppSound.off,
        AppSound.warning,
      ]);
      expect(adapter.requests, isEmpty);

      await tester.tap(find.text('Пн'));
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(adapter.requests, hasLength(1));
      expect(find.byType(GroupFormSheet), findsOneWidget);
      expect(played.last, AppSound.error);
    },
  );

  testWidgets('a mentor without a contract is listed but cannot be given '
      'the group', (tester) async {
    final adapter = await _pump(tester, group: _group);

    await tester.tap(find.text('Рустам Назаров'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Саидова Мадина · нет договора'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'У этого ментора нет действующего договора зарплаты. Выберите '
        'другого или оформите договор',
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
    await tester.pumpAndSettle();
    expect(adapter.requests, isEmpty);
  });

  testWidgets('the group\'s own mentor with a lapsed contract does not block '
      'a rename', (tester) async {
    final adapter = await _pump(
      tester,
      group: _group.copyWith(
        mentor: const GroupMentor(id: 18, fullName: 'Саидова Мадина'),
      ),
    );

    expect(find.text('Саидова Мадина · нет договора'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
    await tester.pumpAndSettle();

    expect(_fields(adapter.requests.single)['MentorId'], '18');
  });

  testWidgets('a taken classroom is asked about, then saved with the '
      'confirmation', (tester) async {
    final adapter = await _pump(
      tester,
      group: _group,
      answers: [
        () => jsonBody({
          'statusCode': 409,
          'code': 'CLASSROOM_TIME_CONFLICT',
          'message': 'English B1 (09:00–10:30)',
        }, statusCode: 409),
        () => jsonBody({'statusCode': 200}),
      ],
    );

    await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
    // The button keeps spinning under the question, so the frames never settle.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Аудитория занята в это время'), findsOneWidget);
    expect(find.text('English B1 (09:00–10:30)'), findsOneWidget);

    await tester.tap(find.text('Всё равно сохранить'));
    await tester.pumpAndSettle();

    expect(adapter.requests, hasLength(2));
    expect(_fields(adapter.requests.last)['ConfirmMentorConflicts'], 'true');
    expect(find.byType(GroupFormSheet), findsNothing);
  });
}

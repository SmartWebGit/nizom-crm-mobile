import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_form_sheet.dart';
import 'package:nizom_crm_mobile/features/subscription/domain/subscription_status.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/providers/subscription_status_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/record_sounds.dart';
import '../../support/test_app.dart';

final _student = StudentProfileDetail.fromJson(const {
  'id': 52,
  'fullName': 'Фаридун Эшонов',
  'phone': '992900101039',
  'birthday': '2008-04-15T00:00:00',
  'gender': 0,
  'activeStatus': 0,
  'guardians': [
    {'id': 7, 'phoneNumber': '992900101040', 'relation': 'Mother'},
  ],
});

/// The text boxes top to bottom: name, phone, email, address, then each parent's phone.
Finder _field(int index) => find.byType(TextFormField).at(index);

Map<String, String> _fields(RequestOptions request) =>
    Map.fromEntries((request.data as FormData).fields);

Future<FakeHttpAdapter> _pump(
  WidgetTester tester, {
  StudentProfileDetail? student,
  SubscriptionStatus? subscription,
}) async {
  final adapter = FakeHttpAdapter.json({'statusCode': 200});
  await tester.binding.setSurfaceSize(const Size(400, 1800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    Builder(
      builder: (context) => TextButton(
        onPressed: () => student == null
            ? StudentFormSheet.create(context)
            : StudentFormSheet.edit(context, student),
        child: const Text('open'),
      ),
    ),
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(false),
      effectiveCenterIdProvider.overrideWithValue(3),
      if (subscription != null)
        subscriptionStatusProvider.overrideWith((ref) async => subscription),
    ],
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return adapter;
}

void main() {
  testWidgets('the student limit of the subscription stops a new student', (
    tester,
  ) async {
    await _pump(
      tester,
      subscription: const SubscriptionStatus(
        studentCapacity: 300,
        studentsUsed: 300,
      ),
    );

    expect(find.text('Достигнут лимит учеников: 300 из 300'), findsOneWidget);
    final button = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'Добавить ученика'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('an empty form says what is missing and sends nothing', (
    tester,
  ) async {
    final adapter = await _pump(tester);

    await tester.tap(find.widgetWithText(AppButton, 'Добавить ученика'));
    await tester.pumpAndSettle();

    expect(find.text('Введите имя и фамилию'), findsOneWidget);
    expect(find.text('Проверьте номер: от 9 до 13 цифр'), findsOneWidget);
    expect(find.text('Выберите пол'), findsOneWidget);
    expect(adapter.requests, isEmpty);
  });

  testWidgets('only the gender is missing: chips are not a form field, the '
      'phone says it all the same', (tester) async {
    await letTheLastAlarmPass(tester);
    final adapter = await _pump(tester);
    await tester.enterText(_field(0), 'Каримов Али');
    await tester.enterText(_field(1), '+992 90 012-34-56');
    await tester.pumpAndSettle();
    final played = recordSounds();

    await tester.tap(find.widgetWithText(AppButton, 'Добавить ученика'));
    await tester.pumpAndSettle();

    expect(find.text('Выберите пол'), findsOneWidget);
    expect(played, [AppSound.warning]);
    expect(adapter.requests, isEmpty);
  });

  testWidgets('a new student with a parent goes out as form fields', (
    tester,
  ) async {
    final adapter = await _pump(tester);

    await tester.enterText(_field(0), 'Каримов Али');
    await tester.enterText(_field(1), '+992 90 012-34-56');
    await tester.tap(find.text('Мужской'));
    await tester.tap(find.text('Добавить родителя'));
    await tester.pumpAndSettle();
    await tester.enterText(_field(4), '992900000001');
    await tester.tap(find.widgetWithText(AppButton, 'Добавить ученика'));
    await tester.pumpAndSettle();

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/Student');
    expect(_fields(request), {
      'FullName': 'Каримов Али',
      'PhoneNumber': '+992900123456',
      'Gender': '0',
      'Guardians[0].PhoneNumber': '992900000001',
      'Guardians[0].Relation': '1',
      'CenterId': '3',
    });
    expect(find.byType(StudentFormSheet), findsNothing);
    expect(find.text('Ученик добавлен'), findsOneWidget);
  });

  testWidgets('an edit keeps the birthday and clears removed parents', (
    tester,
  ) async {
    final adapter = await _pump(tester, student: _student);

    expect(find.text('Изменить ученика'), findsOneWidget);
    await tester.tap(find.byTooltip('Убрать родителя'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
    await tester.pumpAndSettle();

    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/Student/52');
    expect(_fields(request), {
      'FullName': 'Фаридун Эшонов',
      'PhoneNumber': '992900101039',
      'Gender': '0',
      'Birthday': '2008-04-15',
      'ClearGuardians': 'true',
      'ActiveStatus': '0',
    });
  });

  testWidgets('an edit without a known status asks for one instead of '
      'resetting it', (tester) async {
    final unknown = _student.copyWith(activeStatus: null);
    final adapter = await _pump(tester, student: unknown);

    await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
    await tester.pumpAndSettle();

    expect(find.text('Выберите статус'), findsOneWidget);
    expect(adapter.requests, isEmpty);
  });
}

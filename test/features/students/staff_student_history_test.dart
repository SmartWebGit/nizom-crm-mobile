import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/debt_write_off.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/debt_write_offs_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/student_debt_write_offs_block.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/student_sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/student_sms_block.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

const _sms = SmsLog(
  id: 7,
  status: SmsLogStatus.sent,
  text: 'Дарс пагоҳ',
  phoneNumber: '992900000000',
  recipientName: 'Фаридун',
  studentId: 52,
);

void main() {
  Future<void> pumpBlock(
    WidgetTester tester,
    Widget block, {
    List<DebtWriteOff> writeOffs = const [],
    List<SmsLog> logs = const [],
  }) async {
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      SingleChildScrollView(child: block),
      overrides: [
        currentRoleProvider.overrideWithValue(Role.admin),
        isReadOnlyProvider.overrideWithValue(false),
        studentDebtWriteOffsProvider(52).overrideWith((ref) async => writeOffs),
        studentRecentSmsProvider(52).overrideWith((ref) async => logs),
      ],
    );
    await tester.pumpAndSettle();
  }

  testWidgets('no forgiven months: the block takes no place', (tester) async {
    await pumpBlock(tester, const StudentDebtWriteOffsBlock(studentId: 52));

    expect(find.text('Списанные долги'), findsNothing);
    expect(find.text('Открыть журнал списаний'), findsNothing);
  });

  testWidgets('a forgiven month: group and month, reason, the exact sum', (
    tester,
  ) async {
    await pumpBlock(
      tester,
      const StudentDebtWriteOffsBlock(studentId: 52),
      writeOffs: const [
        DebtWriteOff(
          id: 1,
          studentName: 'Фаридун Эшонов',
          groupName: 'Математика 9А',
          month: 12,
          year: 2026,
          amount: 69,
          exactAmount: 69.23,
          reason: 'Перешёл в другую группу',
        ),
      ],
    );

    expect(find.textContaining('Математика 9А'), findsOneWidget);
    expect(find.textContaining('Перешёл в другую группу'), findsOneWidget);
    expect(find.textContaining(formatTjs(69.23)), findsOneWidget);
    expect(find.text('Фаридун Эшонов'), findsNothing);
    expect(find.text('Открыть журнал списаний'), findsOneWidget);
  });

  testWidgets('no SMS yet', (tester) async {
    await pumpBlock(tester, const StudentSmsBlock(studentId: 52));

    expect(find.text('SMS пока не было'), findsOneWidget);
    expect(find.text('Все SMS'), findsNothing);
  });

  testWidgets('one SMS: a row, no "All SMS"; its sheet has no student link', (
    tester,
  ) async {
    await pumpBlock(
      tester,
      const StudentSmsBlock(studentId: 52),
      logs: const [_sms],
    );

    expect(find.text('Все SMS'), findsNothing);
    await tester.tap(find.text('Фаридун'));
    await tester.pumpAndSettle();
    expect(find.text('Дарс пагоҳ'), findsWidgets);
    expect(find.text('Карточка ученика'), findsNothing);
  });

  testWidgets('three SMS: "All SMS" appears', (tester) async {
    await pumpBlock(
      tester,
      const StudentSmsBlock(studentId: 52),
      logs: [for (var i = 0; i < studentSmsRecentShown; i++) _sms],
    );

    expect(find.text('Все SMS'), findsOneWidget);
  });

  test('the card asks for this student\'s own SMS', () async {
    final adapter = FakeHttpAdapter(
      (_) async => jsonBody({
        'statusCode': 200,
        'pageNumber': 1,
        'pageSize': studentSmsRecentShown,
        'totalPages': 0,
        'totalRecords': 0,
        'data': <Object?>[],
      }),
    );
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(fakeDio(adapter))],
    )..listen(studentRecentSmsProvider(52), (_, _) {});
    addTearDown(container.dispose);

    await container.read(studentRecentSmsProvider(52).future);

    final query = adapter.requests.single.queryParameters;
    expect(adapter.requests.single.path, '/sms/logs');
    expect(query['studentId'], 52);
    expect(query['pageSize'], studentSmsRecentShown);
  });

  test('a write-off reads the exact sum', () {
    final writeOff = DebtWriteOff.fromJson(const {
      'id': 1,
      'amount': 69,
      'exactAmount': 69.23,
    });
    expect(writeOff.exactAmount, 69.23);
  });

  testWidgets('a failed load keeps the heading over the retry', (tester) async {
    await pumpApp(
      tester,
      const StudentDebtWriteOffsBlock(studentId: 52),
      overrides: [
        studentDebtWriteOffsProvider(
          52,
        ).overrideWithValue(AsyncError(Exception('offline'), StackTrace.empty)),
      ],
    );

    expect(find.text('Списанные долги'), findsOneWidget);
  });

  test('the SMS history of a student is for the branch staff only', () {
    for (final role in [Role.superAdmin, Role.admin, Role.manager]) {
      expect(canAccessPath(role, '/students/52/sms'), isTrue);
    }
    expect(canAccessPath(Role.mentor, '/students/52/sms'), isFalse);
    expect(canAccessPath(Role.student, '/students/52/sms'), isFalse);
  });
}

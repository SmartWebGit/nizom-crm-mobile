import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_wallet_account.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/wallet_history_provider.dart';
import 'package:nizom_crm_mobile/features/students/presentation/screens/staff_student_screen.dart';

import '../../support/test_app.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, Role role) async {
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpApp(
      tester,
      const StaffStudentScreen(studentId: 52),
      scaffold: false,
      overrides: [
        currentRoleProvider.overrideWithValue(role),
        isReadOnlyProvider.overrideWithValue(false),
        walletRecentLogsProvider(52).overrideWith(
          (ref) async => const [
            WalletLog(
              id: 1,
              amount: 300,
              operation: WalletOperation.topUp,
              isReversed: false,
            ),
          ],
        ),
        studentDetailProvider(52).overrideWith(
          (ref) async => StudentProfileDetail.fromJson({
            'id': 52,
            'fullName': 'Фаридун Эшонов',
            'phone': '+992900000123',
            'activeStatus': 0,
            'guardians': [
              {'phoneNumber': '+992900000999', 'relation': 'Mother'},
            ],
          }),
        ),
        studentWalletBlockProvider(52).overrideWith(
          (ref) async => (
            wallet: const StudentWalletAccount(
              accountCode: '674894',
              balance: 150,
            ),
            payment: StudentPaymentSummary.fromJson({
              'totalDue': 300,
              'dueDate': '2026-12-07',
              'totals': {'isOverdue': true},
            }),
          ),
        ),
        studentGroupsOverviewProvider(52)
            .overrideWith((ref) async => <StudentGroupOverviewItem>[]),
      ],
    );
  }

  testWidgets('staff card: name, phones to ring, wallet and what to pay', (
    tester,
  ) async {
    await pumpCard(tester, Role.admin);

    expect(find.text('Фаридун Эшонов'), findsOneWidget);
    expect(find.text('Телефон ученика'), findsOneWidget);
    expect(find.text(formatPhone('+992900000123')), findsOneWidget);
    expect(find.text('Мать'), findsOneWidget);
    expect(find.text(formatTjs(150)), findsOneWidget);
    expect(find.text(formatTjs(300)), findsOneWidget);
    expect(find.text('просрочено с 7 дек'), findsOneWidget);
    expect(
      find.text('Ученик пока не учится ни в одной группе'),
      findsOneWidget,
    );
    expect(find.text('Последние операции'), findsOneWidget);
    expect(find.text('Принять оплату'), findsOneWidget);
  });

  testWidgets('a mentor sees no "Accept a payment"', (tester) async {
    await pumpCard(tester, Role.mentor);

    expect(find.text('Фаридун Эшонов'), findsOneWidget);
    expect(find.text('Принять оплату'), findsNothing);
  });
}

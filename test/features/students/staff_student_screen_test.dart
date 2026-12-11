import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_wallet_account.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/students/presentation/screens/staff_student_screen.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('staff card: name, phones to ring, wallet and what to pay', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpApp(
      tester,
      const StaffStudentScreen(studentId: 52),
      scaffold: false,
      overrides: [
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

    expect(find.text('Фаридун Эшонов'), findsOneWidget);
    expect(find.text('Телефон студента'), findsOneWidget);
    expect(find.text(formatPhone('+992900000123')), findsOneWidget);
    expect(find.text('Мать'), findsOneWidget);
    expect(find.text(formatTjs(150)), findsOneWidget);
    expect(find.text(formatTjs(300)), findsOneWidget);
    expect(find.text('просрочено с 7 дек'), findsOneWidget);
    expect(
      find.text('Студент пока не учится ни в одной группе'),
      findsOneWidget,
    );
  });
}

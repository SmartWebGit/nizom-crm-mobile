import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/payment_state.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/roster_payment_badge.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

void main() {
  const fields = {
    'paymentState': 'AwaitingPayment',
    'upcomingDueDate': '2026-12-23',
    'upcomingAmount': 1200,
  };

  test('a cohort student carries the state, a subgroup one inside student', () {
    final cohort = CohortStudent.fromJson({'studentId': 1, ...fields});
    final member = GroupStudent.fromJson({
      'student': {'id': 1, 'fullName': 'A', ...fields},
    });
    for (final (state, date, amount) in [
      (cohort.paymentState, cohort.upcomingDueDate, cohort.upcomingAmount),
      (member.paymentState, member.upcomingDueDate, member.upcomingAmount),
    ]) {
      expect(state, PaymentState.awaiting);
      expect(date, DateTime(2026, 12, 23));
      expect(amount, 1200);
    }
  });

  test('hidden finances or an unknown value give no mark', () {
    expect(CohortStudent.fromJson({'studentId': 1}).paymentState, isNull);
    expect(PaymentState.fromValue('Refunded'), isNull);
  });

  testWidgets('awaiting says how much and by when', (tester) async {
    await pumpApp(
      tester,
      RosterPaymentBadge(
        state: PaymentState.awaiting,
        dueDate: DateTime(2026, 12, 23),
        amount: 1200,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining(formatTjs(1200)), findsOneWidget);

    await pumpApp(
      tester,
      const RosterPaymentBadge(state: PaymentState.overdue),
    );
    await tester.pumpAndSettle();
    expect(find.text(_l10n.paymentStateOverdue), findsOneWidget);
  });
}

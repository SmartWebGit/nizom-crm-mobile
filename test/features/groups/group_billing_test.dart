import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_billing.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_billing_line.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/roster_payment_line.dart';

import '../../support/test_app.dart';

GroupStudent _student(
  Map<String, Object?>? billing, {
  num? discount,
  String? state,
}) => GroupStudent.fromJson({
  'student': {
    'id': 501,
    'fullName': 'Фотима Каримова',
    'billing': billing,
    'paymentState': state,
    if (discount != null) 'discount': {'id': 87, 'discountAmount': discount},
  },
});

const _month = {
  'currentPeriodStart': '2026-12-01',
  'currentPeriodEnd': '2027-01-01',
  'nextPaymentDate': '2027-01-01',
};

void main() {
  final group = GroupBilling.fromJson({..._month});

  test('the group reads its period, a list row has none', () {
    final open = Group.fromJson({'id': 1, 'billingPeriod': _month});
    expect(open.billingPeriod?.currentPeriodStart, DateTime(2026, 12));
    expect(open.billingPeriod?.nextPaymentDate, DateTime(2027));
    expect(Group.fromJson({'id': 1}).billingPeriod, isNull);
  });

  testWidgets('the group line: this period, the last one, a later start', (
    tester,
  ) async {
    Future<void> pump(Map<String, Object?> json) =>
        pumpApp(tester, GroupBillingLine(billing: GroupBilling.fromJson(json)));

    await pump({..._month});
    expect(
      find.text(
        'Период оплаты: 1\u00A0дек – 31\u00A0дек · Следующая оплата: 1\u00A0янв',
      ),
      findsOneWidget,
    );
    await pump({..._month, 'nextPaymentDate': null});
    expect(
      find.text('Период оплаты: 1\u00A0дек – 31\u00A0дек · Последний период'),
      findsOneWidget,
    );
    await pump({'nextPaymentDate': '2027-01-10'});
    expect(find.text('Оплата с 10\u00A0янв'), findsOneWidget);
  });

  testWidgets(
    'a debt comes first; the days are written only when they differ',
    (tester) async {
      await pumpApp(
        tester,
        RosterPaymentLine(
          group: group,
          student: _student({
            ..._month,
            'currentPeriodStart': '2026-12-03',
            'currentAmount': 467,
            'currentStatus': 'Pending',
            'unpaidDueAmount': 467,
          }, discount: 100),
        ),
      );
      expect(find.text('Долг: ${formatTjs(467)}'), findsOneWidget);
      expect(find.text('Скидка: ${formatTjs(100)}'), findsOneWidget);
      // The next payment is the group's, so only the shorter period is named.
      expect(find.text('3\u00A0дек – 31\u00A0дек'), findsOneWidget);
    },
  );

  testWidgets('paid like the whole group: one mark and nothing else', (
    tester,
  ) async {
    await pumpApp(
      tester,
      RosterPaymentLine(
        group: group,
        student: _student({
          ..._month,
          'currentAmount': 500,
          'currentStatus': 'Paid',
        }),
      ),
    );
    expect(find.text('Оплачено: ${formatTjs(500)}'), findsOneWidget);
    expect(find.textContaining('дек'), findsNothing);
    expect(find.textContaining('Следующая'), findsNothing);
  });

  testWidgets('a cluster subgroup keeps its state, a debt still wins', (
    tester,
  ) async {
    await pumpApp(
      tester,
      RosterPaymentLine(
        group: group,
        student: _student({..._month, 'unpaidDueAmount': 0}, state: 'Paid'),
      ),
    );
    expect(find.text('Оплачено'), findsOneWidget);
    await pumpApp(
      tester,
      RosterPaymentLine(
        group: group,
        student: _student({..._month, 'unpaidDueAmount': 90}, state: 'Overdue'),
      ),
    );
    expect(find.text('Долг: ${formatTjs(90)}'), findsOneWidget);
  });

  test('hidden money shows nothing at all', () {
    expect(RosterPaymentLine.shows(_student(null)), isFalse);
    expect(RosterPaymentLine.shows(_student(null, discount: 50)), isTrue);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/payment_state.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_entry.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';

void main() {
  StudentGroupOverviewItem item(
    int id, [
    Map<String, Object?> json = const {},
  ]) => StudentGroupOverviewItem.fromJson({
    'groupId': id,
    'groupName': 'G$id',
    'courseName': 'Course',
    ...json,
  });

  StudentGroupOverviewItem subject(int id, int clusterGroupId) =>
      item(id, {'isCluster': true, 'clusterGroupId': clusterGroupId});

  test('the subjects of a cluster group are one entry in its first place', () {
    final entries = studentGroupEntries([
      item(1),
      subject(2, 15),
      item(3),
      subject(4, 15),
      subject(5, 16),
    ]);
    expect(
      [for (final entry in entries) entry.rows.map((row) => row.groupId)],
      [
        [1],
        [2, 4],
        [3],
        [5],
      ],
    );
    expect(
      [for (final entry in entries) entry.isCluster],
      [false, true, false, true],
    );
  });

  test('a cluster row without its group id stays on its own', () {
    final rows = [
      item(1, {'isCluster': true}),
      item(2, {'isCluster': true}),
    ];
    final entries = studentGroupEntries(rows);
    expect(entries, hasLength(2));
    expect(entries.first.isCluster, isFalse);
    expect(studentGroupEntries(const []), isEmpty);
  });

  group('the payment mark', () {
    PaymentState? mark(Map<String, Object?> json) => item(1, json).paymentMark;

    test('is the server\'s own when it sends one', () {
      expect(
        mark({'paymentState': 'AwaitingPayment', 'paymentStatus': 1}),
        PaymentState.awaiting,
      );
    });

    test('an older server: paid, a coming sum, else overdue', () {
      expect(mark({'paymentStatus': 1}), PaymentState.paid);
      expect(
        mark({
          'paymentStatus': 2,
          'upcomingDueDate': '2026-12-30',
          'upcomingAmount': 400,
        }),
        PaymentState.awaiting,
      );
      expect(mark({'paymentStatus': 2}), PaymentState.overdue);
    });

    test('is absent when the money is hidden from the reader', () {
      expect(mark({'paymentStatus': null, 'paymentState': null}), isNull);
    });
  });

  test('a subject is named without the cluster in front', () {
    String name(String group, [Map<String, Object?> json = const {}]) =>
        item(1, {'groupName': group, ...json}).subjectName;
    expect(name('Course — Математика'), 'Математика');
    expect(name('К5 1 — Физика', {'clusterGroupName': 'К5 1'}), 'Физика');
    expect(name('Вечерняя физика'), 'Вечерняя физика');
  });

  test('marks: nobody marked the student yet', () {
    expect(item(1).hasMarks, isFalse);
    expect(item(1, {'lateCount': 1}).hasMarks, isTrue);
  });
}

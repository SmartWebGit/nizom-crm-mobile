import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/domain/payslip.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';

void main() {
  group('UserProfile.fromJson birthday', () {
    test('a placeholder date of birth gives neither a date nor an age', () {
      final profile = UserProfile.fromJson({
        'userId': 1,
        'fullName': 'Каримов Фарход',
        'dateOfBirth': '0001-01-01T00:00:00',
        'age': 2025,
      });

      expect(profile.dateOfBirth, isNull);
      expect(profile.age, isNull);
    });

    test('a real date of birth gives the date and the age from it', () {
      final profile = UserProfile.fromJson({
        'userId': 1,
        'fullName': 'Каримов Фарход',
        'dateOfBirth': '1990-03-15',
        'age': 5,
      });

      expect(profile.dateOfBirth?.year, 1990);
      expect(profile.age, greaterThan(30));
    });
  });

  group('MentorActivityItem.isMoneyEvent', () {
    bool isMoney(String type) =>
        MentorActivityItem(id: 1, title: 'x', type: type).isMoneyEvent;

    test(
      'wallet, charge, debt, discount and reversal events are money events',
      () {
        for (final type in [
          'wallet_topup',
          'group_charge_success',
          'group_charge_failed_insufficient',
          'cluster_group_charge_failed_insufficient',
          'debt_catchup_charge',
          'zero_payment_completed',
          'discount_assigned',
          'cluster_discount_removed',
          'transaction_reversed',
        ]) {
          expect(isMoney(type), isTrue, reason: type);
        }
      },
    );

    test('group, lesson and membership events are not', () {
      for (final type in [
        'group_created',
        'lesson_cancelled',
        'adhoc_lesson_added',
        'student_added_to_group',
        'cluster_subgroup_rescheduled',
        '',
      ]) {
        expect(isMoney(type), isFalse, reason: type);
      }
    });
  });

  group('MentorDashboard.fromJson', () {
    test('missing or broken parts fall back to empty values', () {
      final dashboard = MentorDashboard.fromJson({
        'stats': 'oops',
        'groups': [
          'junk',
          {'groupId': 7, 'groupName': 'A1', 'classroomName': '  '},
        ],
        'salaryHistory': null,
      });
      expect(dashboard.stats, const MentorDashboardStats());
      expect(dashboard.groups.single.groupId, 7);
      expect(dashboard.groups.single.classroomName, isNull);
      expect(dashboard.salaryHistory, isEmpty);
      expect(dashboard.totalPaid, 0);
    });

    test('a salary row reads the older id and netAmount keys too', () {
      final item = MentorSalaryItem.fromJson({
        'id': 12,
        'netAmount': 1500,
        'month': 3,
        'year': 2026,
        'status': 3,
      });
      expect(item.payrollRecordId, 12);
      expect(item.amount, 1500);
      expect(item.status, PayrollStatus.paid);
    });
  });

  group('Payslip.fromJson', () {
    test('lines are trimmed, blank notes are dropped, junk lines skipped', () {
      final payslip = Payslip.fromJson({
        'recordId': 4,
        'status': 2,
        'accruals': [
          {'title': ' Ставка ', 'amount': 2000, 'note': ' '},
          42,
        ],
      });
      expect(payslip.accruals.single.title, 'Ставка');
      expect(payslip.accruals.single.note, isNull);
      expect(payslip.deductions, isEmpty);
      expect(payslip.isFinal, isFalse);
      expect(payslip.status, PayrollStatus.approved);
    });
  });

  group('student profile blocks', () {
    test('guardians: a numeric relation is kept, a missing one is Other', () {
      final detail = StudentProfileDetail.fromJson({
        'id': 3,
        'fullName': 'Ali',
        'email': ' ',
        'guardians': [
          {'phoneNumber': '900', 'relation': 1},
          {'phoneNumber': '901'},
          'junk',
        ],
      });
      expect(detail.email, isNull);
      expect(detail.guardians.map((g) => g.relation), ['1', 'Other']);
    });

    test('activeStatus: known numbers, an unknown one is no status', () {
      StudentProfileDetail detail(Object? status) =>
          StudentProfileDetail.fromJson({'id': 3, 'activeStatus': status});
      expect(detail(0).activeStatus, GroupStatus.active);
      expect(detail(1).activeStatus, GroupStatus.inactive);
      expect(detail(2).activeStatus, GroupStatus.completed);
      expect(detail(7).activeStatus, isNull);
      expect(detail(null).activeStatus, isNull);
    });

    test('payment summary reads isOverdue from totals', () {
      final summary = StudentPaymentSummary.fromJson({
        'totals': {'isOverdue': true},
        'items': [
          {'groupName': 'A1', 'originalAmount': 500, 'discountAmount': 100},
        ],
      });
      expect(summary.isOverdue, isTrue);
      expect(summary.items.single.netAmount, 400);
      expect(StudentPaymentSummary.fromJson({}).isOverdue, isFalse);
    });

    test('a past group reads leftDate when leaveDate is missing', () {
      final item = StudentGroupOverviewItem.fromJson({
        'groupId': 5,
        'leftDate': '2026-05-01',
        'paymentStatus': 2,
      });
      expect(item.leaveDate, DateTime(2026, 5));
      expect(item.isActiveMembership, isTrue);
    });
  });
}

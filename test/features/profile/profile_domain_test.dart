import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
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
}

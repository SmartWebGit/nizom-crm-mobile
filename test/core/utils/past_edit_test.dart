import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/past_edit.dart';

void main() {
  group('PastEditRules', () {
    test('when canEditPast is false, editing past dates is forbidden', () {
      const rules = PastEditRules(canEditPast: false);
      expect(
        rules.validate(isPast: true, reason: 'Some valid reason'),
        PastEditError.forbidden,
      );
      expect(rules.validate(isPast: false), isNull);
    });

    test('reason length checks: 4 chars rejected, 5 chars passes, 501 chars rejected', () {
      const rules = PastEditRules(canEditPast: true);

      // 4 characters -> rejected (too short)
      expect(
        rules.validate(isPast: true, reason: '1234'),
        PastEditError.reasonTooShort,
      );
      expect(
        rules.validate(isPast: true, reason: '  1234  '),
        PastEditError.reasonTooShort,
      );
      expect(
        rules.validate(isPast: true, reason: null),
        PastEditError.reasonTooShort,
      );

      // 5 characters -> passes
      expect(rules.validate(isPast: true, reason: '12345'), isNull);

      // 500 characters -> passes
      final reason500 = 'a' * 500;
      expect(rules.validate(isPast: true, reason: reason500), isNull);

      // 501 characters -> rejected (too long)
      final reason501 = 'a' * 501;
      expect(
        rules.validate(isPast: true, reason: reason501),
        PastEditError.reasonTooLong,
      );
    });

    test(
      'when isPast is false and forceReason is false, no reason is required',
      () {
        const rules = PastEditRules(canEditPast: true);
        expect(rules.validate(isPast: false), isNull);
        expect(rules.validate(isPast: false, reason: ''), isNull);
      },
    );

    test(
      'when forceReason is true, reason is required even if isPast is false',
      () {
        const rules = PastEditRules(canEditPast: true, forceReason: true);
        expect(rules.validate(isPast: false), PastEditError.reasonTooShort);
        expect(rules.validate(isPast: false, reason: '12345'), isNull);
      },
    );

    test('minDateFor calculation', () {
      const staffRules = PastEditRules(canEditPast: true);
      expect(staffRules.minDateFor(), isNull);
      expect(staffRules.minDateFor('2020-01-01'), isNull);

      const restrictedRules = PastEditRules(canEditPast: false);
      // No current date: today in Dushanbe, without a time.
      expect(restrictedRules.minDateFor(), parseDate(dushanbeToday()));
      // If current date is in the past, keeps the current date
      expect(restrictedRules.minDateFor('2020-01-01')?.year, 2020);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status_label.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

void main() {
  group('PayrollStatus', () {
    test('reads the backend numbers (my-payroll.md)', () {
      expect(PayrollStatus.fromValue(0), PayrollStatus.draft);
      expect(PayrollStatus.fromValue(1), PayrollStatus.calculated);
      expect(PayrollStatus.fromValue(2), PayrollStatus.approved);
      expect(PayrollStatus.fromValue(3), PayrollStatus.paid);
      expect(PayrollStatus.fromValue(4), PayrollStatus.cancelled);
    });

    test('an unknown or missing value is a draft', () {
      expect(PayrollStatus.fromValue(99), PayrollStatus.draft);
      expect(PayrollStatus.fromValue(null), PayrollStatus.draft);
      expect(PayrollStatus.fromValue('3'), PayrollStatus.draft);
    });

    test('only approved and paid months have a payslip', () {
      expect(
        [
          for (final s in PayrollStatus.values)
            if (s.hasPayslip) s,
        ],
        [PayrollStatus.approved, PayrollStatus.paid],
      );
    });

    test('label and tone as before', () {
      final l10n = AppLocalizationsRu();
      expect(PayrollStatus.paid.label(l10n), l10n.salaryStatusPaid);
      expect(PayrollStatus.approved.label(l10n), l10n.salaryStatusApproved);
      expect(PayrollStatus.cancelled.label(l10n), l10n.salaryStatusDraft);
      expect(PayrollStatus.paid.tone, StatusTone.success);
      expect(PayrollStatus.approved.tone, StatusTone.info);
      expect(PayrollStatus.calculated.tone, StatusTone.neutral);
    });
  });

  group('PaymentStatus', () {
    test('reads the backend numbers (centers.md); unknown is null', () {
      expect(PaymentStatus.fromValue(0), PaymentStatus.failed);
      expect(PaymentStatus.fromValue(1), PaymentStatus.paid);
      expect(PaymentStatus.fromValue(2), PaymentStatus.pending);
      expect(PaymentStatus.fromValue(7), isNull);
      expect(PaymentStatus.fromValue(null), isNull);
    });
  });
}

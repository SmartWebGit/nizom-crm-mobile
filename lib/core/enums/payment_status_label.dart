import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Localized label of a student's [PaymentStatus] in a filter. `paid` means "no overdue month"
/// rather than "everything is paid" (`api/students.md`), hence "No debt".
extension PaymentStatusLabel on PaymentStatus {
  String label(AppLocalizations l10n) => switch (this) {
    PaymentStatus.paid => l10n.paymentStatusNoDebt,
    PaymentStatus.pending => l10n.paymentStatusDebt,
    PaymentStatus.failed => l10n.paymentStatusFailed,
  };

  /// The values a student can have; `failed` is only for payments.
  static const studentValues = [PaymentStatus.paid, PaymentStatus.pending];
}

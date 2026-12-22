import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payment_state.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The payment mark of a row of a students' list: paid, what is to be paid by when, or overdue.
class RosterPaymentBadge extends StatelessWidget {
  const RosterPaymentBadge({
    super.key,
    required this.state,
    this.dueDate,
    this.amount,
  });

  final PaymentState state;

  /// The nearest unpaid charge of [PaymentState.awaiting].
  final DateTime? dueDate;
  final num? amount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final due = dueDate;
    final sum = amount;
    final (label, tone) = switch (state) {
      PaymentState.paid => (l10n.studentPaid, StatusTone.success),
      PaymentState.overdue => (l10n.paymentStateOverdue, StatusTone.error),
      PaymentState.awaiting => (
        due == null || sum == null
            ? l10n.paymentStateAwaiting
            : l10n.studentGroupPaymentDue(
                formatDayMonthShort(l10n, due),
                formatTjs(sum),
              ),
        StatusTone.warning,
      ),
    };
    return StatusBadge(label: label, tone: tone);
  }
}

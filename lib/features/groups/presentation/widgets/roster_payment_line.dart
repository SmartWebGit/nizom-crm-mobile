import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_billing.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/billing_period_text.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/roster_payment_badge.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The money of one student under their name in the group (the web's columns "Payment status",
/// "Payment" and "Discount"): the debt, or this month paid or awaited, and the discount. The
/// student's period and next payment are written only when they are not the group's own, which the
/// group's card already shows: a student who joined later, a group of the old kind of payments.
class RosterPaymentLine extends StatelessWidget {
  const RosterPaymentLine({super.key, required this.student, this.group});

  final GroupStudent student;
  final GroupBilling? group;

  /// The server hides the money from mentors, and of the others from a student.
  static bool shows(GroupStudent student) =>
      student.paymentState != null ||
      student.billing != null ||
      student.discountAmount != null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final discount = student.discountAmount ?? 0;
    final days = _ownDays(l10n);
    return Wrap(
      spacing: AppSpacing.s1h,
      runSpacing: AppSpacing.s1,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ?_mark(l10n),
        if (discount > 0)
          StatusBadge(
            label: l10n.groupStudentDiscountOf(formatTjs(discount)),
            tone: StatusTone.info,
          ),
        if (days != null)
          Text(
            days,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  Widget? _mark(AppLocalizations l10n) {
    final billing = student.billing;
    final debt = billing?.unpaidDueAmount ?? 0;
    if (debt > 0) {
      return StatusBadge(
        label: l10n.groupStudentDebt(formatTjs(debt)),
        tone: StatusTone.error,
      );
    }
    if (student.paymentState case final state?) {
      return RosterPaymentBadge(
        state: state,
        dueDate: student.upcomingDueDate,
        amount: student.upcomingAmount,
      );
    }
    final amount = billing?.currentAmount;
    if (billing == null || amount == null) return null;
    if (!billing.isPaid) {
      return StatusBadge(
        label: l10n.groupStudentToPay(formatTjs(amount)),
        tone: StatusTone.warning,
      );
    }
    return StatusBadge(
      // A month the student was away is a paid one of 0.
      label: amount > 0
          ? l10n.groupStudentPaid(formatTjs(amount))
          : l10n.studentPaid,
      tone: StatusTone.success,
    );
  }

  String? _ownDays(AppLocalizations l10n) {
    final billing = student.billing;
    if (billing == null) return null;
    final next = billing.nextPaymentDate;
    final text = [
      if (!billing.isPeriodOf(group))
        ?billingPeriodText(
          l10n,
          billing.currentPeriodStart,
          billing.currentPeriodEnd,
        ),
      if (next != null && next != group?.nextPaymentDate)
        l10n.groupBillingNext(formatDayMonthShort(l10n, next)),
    ].join(' · ');
    return text.isEmpty ? null : text;
  }
}

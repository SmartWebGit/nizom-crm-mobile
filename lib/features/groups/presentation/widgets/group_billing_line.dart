import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_billing.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/billing_period_text.dart';

/// The payment period of the group and the next payment, as in the header of the web's group page.
class GroupBillingLine extends StatelessWidget {
  const GroupBillingLine({super.key, required this.billing});

  final GroupBilling billing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final period = billingPeriodText(
      l10n,
      billing.currentPeriodStart,
      billing.currentPeriodEnd,
    );
    final next = billing.nextPaymentDate;
    final nextDay = next == null ? null : formatDayMonthShort(l10n, next);
    final text = period == null
        ? (nextDay == null ? null : l10n.groupBillingStartsOn(nextDay))
        : [
            l10n.groupBillingPeriod(period),
            if (nextDay == null)
              l10n.groupBillingLast
            else
              l10n.groupBillingNext(nextDay),
          ].join(' · ');
    if (text == null) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          LucideIcons.calendarClock,
          size: 16,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.s1h),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

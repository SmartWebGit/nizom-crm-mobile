import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/billing_period_text.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One month to pay of one group in the wallet: the group, until when (or that the date has passed,
/// or that it is paid), the days it is for, the discount, and what is left to pay. A debt of a past
/// month names its month. Only an unpaid month past its date is the "attention" row.
class WalletDueRow extends StatelessWidget {
  const WalletDueRow({
    super.key,
    required this.item,
    this.pastMonth = false,
    this.title,
  });

  final StudentPaymentItem item;

  /// The row's name instead of the group's (the past months' debt as one sum).
  final String? title;

  /// A debt of a month before this one (`previousDebtItems`).
  final bool pastMonth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final due = item.dueDate;
    final dueText = due == null ? null : formatDayMonthShort(l10n, due);
    final overdue = !item.isPaid && item.isOverdue;
    final status = item.isPaid
        ? l10n.studentPaid
        : overdue
        ? (dueText == null
              ? l10n.walletDueOverdue
              : l10n.walletDueOverdueSince(dueText))
        : (dueText == null ? l10n.studentUnpaid : l10n.walletDueUntil(dueText));
    final year = item.year;
    final month = item.month;
    final monthText = pastMonth && year != null && month != null
        ? formatMonthYear(l10n, month, year)
        : null;
    final period = billingPeriodText(l10n, item.periodStart, item.periodEnd);
    final groupName = item.groupName.trim();
    final name = title ?? (groupName.isEmpty ? null : groupName);
    final tone = colors.soft(
      item.isPaid
          ? AppTone.success
          : (overdue ? AppTone.warning : AppTone.info),
    );

    return AppTile(
      title: name ?? monthText ?? l10n.studentToPay,
      subtitle: [
        [if (name != null && monthText != null) monthText, status].join(' · '),
        [
          if (period != null) l10n.studentPaymentPeriod(period),
          if (item.discountAmount > 0)
            l10n.joinDiscount(formatTjs(item.discountAmount)),
        ].join(' · '),
      ].where((line) => line.isNotEmpty).join('\n'),
      // Each of the two lines may wrap once on a narrow phone.
      subtitleMaxLines: 4,
      state: overdue ? TileState.attention : TileState.normal,
      leading: AppIconSquare(
        icon: item.isPaid
            ? LucideIcons.circleCheck
            : (overdue ? LucideIcons.triangleAlert : LucideIcons.calendarClock),
        background: tone.background,
        foreground: tone.foreground,
      ),
      trailing: Text(
        formatTjs(item.isPaid ? item.charged : item.balance),
        maxLines: 1,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: item.isPaid
              ? Theme.of(context).colorScheme.onSurfaceVariant
              : null,
        ),
      ),
    );
  }
}

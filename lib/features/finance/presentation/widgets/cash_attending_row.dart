import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// A student who goes to the lessons while their days are not paid. Red (a problem) when nothing at
/// all was charged for those days; yellow when a charge is there but overdue.
class CashAttendingRow extends StatelessWidget {
  const CashAttendingRow({super.key, required this.row, this.onTap});

  final AttendingNotPaying row;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final noBilling = row.hasLessonsWithoutBilling;
    final tone = context.appColors.soft(
      noBilling ? AppTone.error : AppTone.warning,
    );
    return AppTile(
      title: row.studentName ?? row.groupName ?? l10n.notSpecified,
      subtitle: [
        ?row.groupName,
        l10n.cashAttendingCounts(row.attendedLessons, row.unpaidLessons),
        if (row.firstUnpaidDate != null && row.lastUnpaidDate != null)
          l10n.cashAttendingPeriod(
            formatDate(row.firstUnpaidDate),
            formatDate(row.lastUnpaidDate),
          ),
        [
          if (noBilling) l10n.cashAttendingNoBilling,
          if (row.overdueAmount > 0)
            l10n.cashAttendingOverdue(formatTjs(row.overdueAmount)),
          l10n.cashAttendingWallet(formatTjs(row.walletBalance)),
        ].join(' · '),
      ].where((line) => line.isNotEmpty).join('\n'),
      subtitleMaxLines: 4,
      state: noBilling ? TileState.problem : TileState.attention,
      leading: AppIconSquare(
        icon: LucideIcons.userX,
        background: tone.background,
        foreground: tone.foreground,
      ),
      onTap: onTap,
    );
  }
}

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One monthly charge that looks wrong: whose, which period, what the period costs and what was
/// charged, and the receipts of the charges.
class CashAnomalyRow extends StatelessWidget {
  const CashAnomalyRow({super.key, required this.anomaly, this.onTap});

  final ChargeAnomaly anomaly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tone = context.appColors.soft(AppTone.error);
    final charged = anomaly.chargedAmount;
    final left = anomaly.leftDate;
    return AppTile(
      title: anomaly.studentName ?? anomaly.groupName ?? l10n.notSpecified,
      subtitle: [
        [?anomaly.kind?.label(l10n), ?anomaly.groupName].join(' · '),
        if (anomaly.periodStart != null && anomaly.periodEnd != null)
          l10n.cashAnomalyPeriod(
            formatDate(anomaly.periodStart),
            formatDate(anomaly.periodEnd),
          ),
        l10n.cashAnomalyAmounts(
          formatTjs(anomaly.cycleAmount),
          charged == null ? '—' : formatTjs(charged),
        ),
        if (left != null) l10n.cashAnomalyLeft(formatDate(left)),
      ].where((line) => line.isNotEmpty).join('\n'),
      subtitleMaxLines: 6,
      state: TileState.problem,
      leading: AppIconSquare(
        icon: LucideIcons.triangleAlert,
        background: tone.background,
        foreground: tone.foreground,
      ),
      onTap: onTap,
    );
  }
}

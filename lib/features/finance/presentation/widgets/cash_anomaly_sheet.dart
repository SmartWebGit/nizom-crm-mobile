import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/money_link.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_details_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_receipt_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// One monthly charge that looks wrong: what the period costs and what was charged, the student
/// and the group, and every charge of the period with its receipt.
class CashAnomalySheet extends StatelessWidget {
  const CashAnomalySheet({super.key, required this.anomaly});

  final ChargeAnomaly anomaly;

  static Future<void> show(BuildContext context, ChargeAnomaly anomaly) =>
      showAppSheet<void>(
        context,
        builder: (_) => CashAnomalySheet(anomaly: anomaly),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final charged = anomaly.chargedAmount;
    final exact = anomaly.exactCycleAmount;
    final left = anomaly.leftDate;
    final studentId = anomaly.studentId;
    return MoneyDetailsSheet(
      title: anomaly.kind?.label(l10n) ?? l10n.cashTabAnomalies,
      subtitle: anomaly.periodStart == null || anomaly.periodEnd == null
          ? null
          : l10n.cashAnomalyPeriod(
              formatDate(anomaly.periodStart),
              formatDate(anomaly.periodEnd),
            ),
      facts: [
        l10n.cashAnomalyAmounts(
          formatTjs(anomaly.cycleAmount),
          charged == null ? '—' : formatTjs(charged),
        ),
        if (exact != null && exact != anomaly.cycleAmount)
          l10n.cashAnomalyExact(formatTjs(exact)),
        if (left != null) l10n.cashAnomalyLeft(formatDate(left)),
      ],
      links: [
        if (studentId != null)
          MoneyLink.person(
            l10n,
            CashRecipientType.student,
            id: studentId,
            name: anomaly.studentName,
          ),
        ?MoneyLink.groupOf(
          l10n,
          groupId: anomaly.groupId,
          clusterGroupId: anomaly.clusterGroupId,
          name: anomaly.groupName,
        ),
      ],
      more: [
        if (anomaly.charges.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          SectionDivider(label: l10n.cashAnomalyCharges),
          for (final charge in anomaly.charges) ...[
            const SizedBox(height: AppSpacing.s1h),
            MoneyReceiptTile(
              title: cashEntryTitle(l10n, charge),
              subtitle: cashEntryMeta(l10n, charge),
              code: charge.receiptCode,
            ),
          ],
        ],
      ],
    );
  }
}

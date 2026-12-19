import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cashier_lines.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_block.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// The cash control's summary: everyone's totals, what needs a look, then each cashier.
class CashControlSummaryBody extends StatelessWidget {
  const CashControlSummaryBody({super.key, required this.summary});

  final CashControlSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final attention = [
      (l10n.cashOpenComplaints, summary.openComplaints),
      (l10n.cashSmsProblems, summary.smsProblems),
      (l10n.cashSuspiciousPhones, summary.suspiciousPhones),
      (l10n.cashChargeAnomalies, summary.chargeAnomalies),
      (l10n.cashAttendingNotPaying, summary.attendingNotPaying),
    ].where((line) => line.$2 > 0).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FinanceBlock(
          title: l10n.cashTotalsEveryone,
          children: [CashierLines(totals: summary.totals, detailed: true)],
        ),
        if (attention.isNotEmpty)
          FinanceBlock(
            title: l10n.cashNeedsLook,
            children: [
              for (final (label, count) in attention)
                FinanceLine(
                  label: label,
                  value: '$count',
                  color: colors.soft(AppTone.warning).foreground,
                ),
            ],
          ),
        // The count of open complaints leads to them, where the manager reads and closes them.
        if (summary.openComplaints > 0) ...[
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: l10n.complaintsOpenList,
            variant: AppButtonVariant.outline,
            onPressed: () => context.push(AppRoutes.complaints),
          ),
        ],
        for (final cashier in summary.cashiers)
          FinanceBlock(
            title: cashier.userId == null
                ? l10n.cashAutomatic
                : (cashier.name ?? l10n.walletOperationOther),
            children: [CashierLines(totals: cashier)],
          ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/payment_status.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/proportion_bars.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// "Payments of the month": what was due from the 1st to today, how much of it came (with a bar)
/// and how much is owed, and how many students paid or owe.
class PaymentStatusCard extends StatelessWidget {
  const PaymentStatusCard({super.key, required this.status});

  final PaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProportionBars(
          lines: [
            ProportionLine(
              label: l10n.dashboardCollected,
              value: '${formatScore(status.paidPercentage)} %',
              bars: [
                (
                  fraction: ProportionBars.share(
                    status.paidAmount,
                    status.expectedAmount,
                  ),
                  tone: AppTone.success,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s2),
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: AppSpacing.s2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FinanceLine(
                label: l10n.monthTuitionDue,
                value: formatTjs(status.expectedAmount),
              ),
              FinanceLine(
                label: l10n.dashboardPaid,
                value: formatTjs(status.paidAmount),
                color: colors.successText,
              ),
              FinanceLine(
                label: l10n.dashboardOwed,
                value: formatTjs(status.debtAmount),
                strong: true,
                color: status.debtAmount > 0 ? colors.errorText : null,
              ),
              FinanceLine(
                label: l10n.dashboardStudentsPaid,
                value: '${status.paidStudents} / ${status.totalStudents}',
              ),
              FinanceLine(
                label: l10n.monthDebtors,
                value: '${status.debtStudents}',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/rounded_payout_note.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// How a month's pay adds up: what is earned by kind, then the bonuses, fines, advances and carried
/// debt, and what is to be paid. Zero lines stay out.
class SalaryAmountsCard extends StatelessWidget {
  const SalaryAmountsCard({super.key, required this.record});

  final PayrollRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final negative = record.netAmount < 0;
    FinanceLine? line(String label, num value, {bool minus = false}) =>
        value == 0
        ? null
        : FinanceLine(label: label, value: formatTjs(minus ? -value : value));
    final earned = <FinanceLine?>[
      for (final kind in PayrollComponentKind.values)
        line(kind.label(l10n), record.amounts[kind] ?? 0),
      line(l10n.salaryAdjBonus, record.bonusAmount),
      line(l10n.salaryAmountCorrections, record.correctionsAmount),
    ];
    final deducted = <FinanceLine?>[
      line(l10n.salaryAdjFine, record.fineAmount, minus: true),
      line(l10n.salaryAdjAdvance, record.advanceDeduction, minus: true),
      line(l10n.salaryAdjDebtIn, record.debtCarriedIn, minus: true),
      line(l10n.salaryAdjDebtOut, record.debtCarriedOut),
    ];
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      child: Column(
        children: [
          ...earned.nonNulls,
          FinanceLine(
            label: l10n.salaryAmountGross,
            value: formatTjs(record.grossAmount),
            strong: true,
          ),
          ...deducted.nonNulls,
          const Divider(height: AppSpacing.s3),
          FinanceLine(
            label: l10n.payslipToPay,
            value: formatTjs(record.netAmount),
            strong: true,
            color: negative ? theme.colorScheme.error : null,
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: RoundedPayoutNote(
              netAmount: record.netAmount,
              roundedNetAmount: record.roundedNetAmount,
            ),
          ),
          if (record.plannedWorkDays != null && record.workedDays != null)
            _workedDays(l10n, theme),
        ],
      ),
    );
  }

  Widget _workedDays(AppLocalizations l10n, ThemeData theme) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.s1),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        l10n.payslipWorkedDays(record.workedDays!, record.plannedWorkDays!),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}

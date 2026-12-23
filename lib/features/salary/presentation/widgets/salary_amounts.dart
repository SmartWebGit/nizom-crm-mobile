import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_notice.dart';

/// How a month's pay adds up: what is earned by kind, the bonuses and hand-made changes, then what
/// is taken off, and what is left to pay. Zero lines stay out, and a total stands only under lines
/// it adds up.
class SalaryAmounts extends StatelessWidget {
  const SalaryAmounts({super.key, required this.record});

  final PayrollRecord record;

  /// The order of the web's card.
  static const _kinds = [
    PayrollComponentKind.fixed,
    PayrollComponentKind.daily,
    PayrollComponentKind.perLesson,
    PayrollComponentKind.hourly,
    PayrollComponentKind.perGroup,
    PayrollComponentKind.percentage,
  ];

  FinanceLine? _line(String label, num value, {String? hint}) => value == 0
      ? null
      : FinanceLine(label: label, value: formatTjs(value), hint: hint);

  String? _hint(AppLocalizations l10n, PayrollComponentKind kind) {
    switch (kind) {
      case PayrollComponentKind.fixed:
        final planned = record.plannedWorkDays ?? 0;
        if (planned == 0) return null;
        return [
          l10n.payslipWorkedDays(record.workedDays ?? 0, planned),
          if (!record.isFixedByWorkedDays) l10n.salaryHintNoEffect,
        ].join(' · ');
      case PayrollComponentKind.hourly:
        return l10n.salaryHintHours(formatAmountInput(record.totalHours));
      case PayrollComponentKind.perGroup:
        return l10n.todayGroupsCount(record.totalGroup.toInt());
      case PayrollComponentKind.percentage:
        final late = record.lateLines.fold<num>(
          0,
          (sum, line) => sum + line.amount,
        );
        final paid = record.totalStudentPayments;
        final parts = [
          if (paid > 0) l10n.salaryHintPayments(formatTjs(paid)),
          if (late != 0) l10n.salaryHintLate(formatTjs(late)),
        ];
        return parts.isEmpty ? null : parts.join(' · ');
      case PayrollComponentKind.daily || PayrollComponentKind.perLesson:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final earned = [
      for (final kind in _kinds)
        _line(kind.label(l10n), record.amountOf(kind), hint: _hint(l10n, kind)),
      _line(l10n.salaryAdjBonus, record.bonusAmount),
      _line(
        l10n.salaryAdjManualLine,
        record.sumOf(PayrollAdjustmentType.manualLine),
      ),
      _line(l10n.salaryAmountCorrections, record.lineCorrectionsAmount),
      _line(
        l10n.salaryAdjRounding,
        record.sumOf(PayrollAdjustmentType.rounding),
      ),
    ].nonNulls.toList();
    final deducted = [
      _line(l10n.salaryAdjFine, -record.fineAmount),
      _line(l10n.salaryAdjAdvance, -record.advanceDeduction),
      _line(l10n.salaryAdjDebtIn, -record.debtCarriedIn),
      _line(l10n.salaryAdjDebtOut, record.debtCarriedOut),
    ].nonNulls.toList();
    final noSchedule = record.fixedAmount > 0 && record.plannedWorkDays == 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (earned.isEmpty)
          Text(
            l10n.salaryNoAccruals,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ...earned,
        if (earned.length > 1 || (earned.isNotEmpty && deducted.isNotEmpty))
          FinanceLine(
            label: l10n.salaryAmountGross,
            value: formatTjs(record.grossAmount),
            strong: true,
          ),
        if (deducted.isNotEmpty) ...[
          const Divider(height: AppSpacing.s3),
          ...deducted,
          FinanceLine(
            label: l10n.payslipToPay,
            value: formatTjs(record.netAmount),
            strong: true,
            color: record.netAmount < 0
                ? Theme.of(context).colorScheme.error
                : null,
          ),
        ],
        if (noSchedule) ...[
          const SizedBox(height: AppSpacing.s2),
          AppNotice(
            message: l10n.salaryNoSchedule,
            icon: LucideIcons.triangleAlert,
            tone: AppTone.warning,
          ),
        ],
      ],
    );
  }
}

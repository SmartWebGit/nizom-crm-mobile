import 'package:nizom_crm_mobile/core/enums/payroll_component_kind_label.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// "Оклад 2 000 TJS · За урок 50 TJS · Процент 10%": the server's own `summary` is Russian only,
/// so the line is built here from the components.
String payrollSummary(
  AppLocalizations l10n,
  List<PayrollComponent> components,
) {
  return components
      .map((item) {
        final rate = item.kind.isPercent
            ? '${formatScore(item.rate)}%'
            : formatTjs(item.rate);
        final byDays = item.kind.hasWorkedDaysMode && item.fixedByWorkedDays
            ? ' (${l10n.payrollFixedByDaysShort})'
            : '';
        return '${item.kind.label(l10n)} $rate$byDays';
      })
      .join(' · ');
}

/// "с 01.11.2026" for a version without an end, "01.11.2026 — 14.11.2026" for one with it.
String payrollPeriod(AppLocalizations l10n, PayrollContract contract) {
  final from = contract.effectiveFrom;
  final to = contract.effectiveTo;
  if (from == null) return l10n.notSpecified;
  return to == null
      ? l10n.payrollPeriodOpen(formatDate(from))
      : l10n.payrollPeriodRange(formatDate(from), formatDate(to));
}

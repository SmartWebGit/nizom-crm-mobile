import 'package:nizom_crm_mobile/core/enums/payroll_component_kind.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind_label.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_line.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// A line of the calculation in words.
extension PayrollLineText on PayrollLine {
  /// "Процент · English A1"; a late payment says its month: "Оплата за 08.2026 · English A1".
  String title(AppLocalizations l10n) => [
    switch (sourcePeriod) {
      final period? => l10n.salaryLateFor(period),
      null => kind.label(l10n),
    },
    ?groupName,
  ].join(' · ');

  /// How the sum came to be and, when it is not for the whole month, for which days of it:
  /// "22 из 26 раб. дн. × 3 000 TJS · 01.11.2026 — 15.11.2026". Empty when the server did not say.
  String details(AppLocalizations l10n) => [
    ?_formula(l10n),
    if (!coversWholeMonth)
      l10n.payrollPeriodRange(formatDate(periodFrom), formatDate(periodTo)),
  ].join(' · ');

  String? _formula(AppLocalizations l10n) {
    if ((quantity, rate) case (final quantity?, final rate?)) {
      final count = formatAmountInput(quantity);
      final price = formatTjs(rate);
      final of = switch (base) {
        final base? => formatAmountInput(base),
        null => null,
      };
      return switch (kind) {
        PayrollComponentKind.daily => l10n.salaryFormulaDaily(count, price),
        PayrollComponentKind.hourly => l10n.salaryFormulaHourly(count, price),
        PayrollComponentKind.perLesson => l10n.salaryFormulaPerLesson(
          count,
          price,
        ),
        PayrollComponentKind.fixed when of != null =>
          fixedByWorkedDays
              ? l10n.salaryFormulaFixedByDays(count, of, price)
              : l10n.salaryFormulaFixed(count, of, price),
        PayrollComponentKind.perGroup when of != null =>
          l10n.salaryFormulaPerGroup(count, of, price),
        PayrollComponentKind.percentage when of != null && baseAmount != null =>
          l10n.salaryFormulaPercentage(
            formatAmountInput(rate),
            formatTjs(baseAmount!),
            count,
            of,
          ),
        _ => null,
      };
    }
    return null;
  }
}

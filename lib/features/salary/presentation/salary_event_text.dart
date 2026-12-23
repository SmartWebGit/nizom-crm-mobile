import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_event.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// A step of a record's life in words. The server's own `text` is Russian only.
extension PayrollEventText on PayrollEvent {
  /// "Рассчитано · 3 400 TJS", "Изменено: Премия 400 TJS → 500 TJS".
  String title(AppLocalizations l10n) => switch (kind) {
    PayrollEventKind.calculated => _withSum(l10n.salaryEventCalculated),
    PayrollEventKind.approved => _withSum(l10n.salaryEventApproved),
    PayrollEventKind.unapproved => l10n.salaryEventUnapproved,
    PayrollEventKind.paid => _withSum(l10n.salaryEventPaid),
    PayrollEventKind.adjustmentAdded => l10n.salaryEventAdded(_what(l10n)),
    PayrollEventKind.adjustmentChanged => l10n.salaryEventChanged(_what(l10n)),
    PayrollEventKind.adjustmentDeleted => l10n.salaryEventDeleted(_what(l10n)),
    PayrollEventKind.debtCarried => _withSum(l10n.salaryEventDebtCarried),
  };

  /// Who and when, and under it why.
  String get meta => [
    [?userName, if (at != null) formatDateTime(at)].join(' · '),
    ?reason,
  ].where((line) => line.isNotEmpty).join('\n');

  String _withSum(String label) => switch (amount) {
    final amount? => '$label · ${formatTjs(amount)}',
    null => label,
  };

  /// "Премия 400 TJS → 500 TJS": what was corrected, the sum before and after.
  String _what(AppLocalizations l10n) {
    final before = previousAmount;
    final after = amount;
    final sums = [
      if (before != null && before != after) formatTjs(before),
      if (after != null) formatTjs(after),
    ].join(' → ');
    return [
      adjustmentType?.label(l10n) ?? l10n.salaryAdjManualLine,
      if (sums.isNotEmpty) sums,
    ].join(' ');
  }
}

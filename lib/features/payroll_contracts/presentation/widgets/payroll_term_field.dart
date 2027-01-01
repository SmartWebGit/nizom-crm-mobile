import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_range_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';

/// When a version holds: one calendar for both days, the end may stay empty ("no end"). Under a new
/// version that starts inside the one in force ([current]) it says when that one ends.
class PayrollTermField extends StatelessWidget {
  const PayrollTermField({
    super.key,
    required this.from,
    required this.to,
    required this.onChanged,
    this.current,
    this.errorText,
    this.enabled = true,
  });

  final DateTime from;
  final DateTime? to;
  final void Function(DateTime from, DateTime? to) onChanged;
  final PayrollContract? current;
  final String? errorText;
  final bool enabled;

  /// The latest day the calendar offers: five years ahead, or the end the contract already has.
  DateTime get _latestDay {
    final limit = DateTime(parseDate(dushanbeToday())!.year + 5, 12, 31);
    final end = to ?? from;
    return end.isAfter(limit) ? end : limit;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentEnds = current?.endsWhenReplacedOn(from);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDateRangeField(
          label: l10n.payrollTerm,
          from: from,
          to: to,
          openEnd: true,
          maxDate: _latestDay,
          errorText: errorText,
          enabled: enabled,
          onChanged: onChanged,
        ),
        if (currentEnds != null) ...[
          const SizedBox(height: AppSpacing.s1),
          AppFormHint(l10n.payrollCurrentEnds(formatDate(currentEnds))),
        ],
      ],
    );
  }
}

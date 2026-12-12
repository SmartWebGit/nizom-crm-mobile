import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';

/// A line of the record's history: what, when and by whom, and the reason under it.
class SalaryEventRow extends StatelessWidget {
  const SalaryEventRow({super.key, required this.event});

  final PayrollEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final label = salaryEventLabel(l10n, event.kind);
    if (label == null) return const SizedBox.shrink();
    final amount = event.amount;
    final at = event.at;
    final who = [
      ?event.userName,
      if (at != null) formatDateTime(at),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            amount == null ? label : '$label · ${formatTjs(amount)}',
            style: theme.textTheme.bodyMedium,
          ),
          if (who.isNotEmpty)
            Text(
              who,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (event.reason case final reason?)
            Text(reason, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

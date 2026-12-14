import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// The lines a sum came from: a kind of pay, its group and period, how much of what, and the sum.
class SalaryLineTile extends StatelessWidget {
  const SalaryLineTile({super.key, required this.line});

  final PayrollLine line;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final from = line.periodFrom;
    final to = line.periodTo;
    final quantity = line.quantity;
    final base = line.base;
    final parts = [
      if (line.sourcePeriod case final source?) l10n.salaryLineLate(source),
      if (from != null && to != null)
        l10n.payrollPeriodRange(formatDate(from), formatDate(to)),
      if (quantity != null)
        base == null
            ? formatScore(quantity)
            : l10n.salaryLineOf(formatScore(quantity), formatScore(base)),
    ];
    return AppTile(
      title: line.groupName == null
          ? line.kind.label(l10n)
          : '${line.kind.label(l10n)} · ${line.groupName}',
      subtitle: parts.isEmpty ? null : parts.join(' · '),
      trailing: Text(
        formatTjs(line.amount),
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }
}

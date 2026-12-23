import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_line.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_line_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// The lines a record's sum came from: this month's own ones, then the percent of late payments for
/// months that were already closed.
class SalaryLinesBlock extends StatelessWidget {
  const SalaryLinesBlock({super.key, required this.record});

  final PayrollRecord record;

  List<Widget> _tiles(List<PayrollLine> lines, {required bool late}) => [
    for (final (index, line) in lines.indexed) ...[
      if (index > 0) const SizedBox(height: AppSpacing.s2),
      SalaryLineTile(
        // A line of an old calculation has no key of its own, and both lists count from zero.
        key: ValueKey((late, line.key ?? index)),
        recordId: record.id,
        line: line,
        locked: record.isLocked,
      ),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final own = record.ownLines;
    final late = record.lateLines;
    final lateSum = late.fold<num>(0, (sum, line) => sum + line.amount);
    const gap = SizedBox(height: AppSpacing.s2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (own.isNotEmpty) ...[
          SectionDivider(label: l10n.salaryLinesTitle),
          gap,
          ..._tiles(own, late: false),
        ],
        if (own.isNotEmpty && late.isNotEmpty)
          const SizedBox(height: AppSpacing.s4),
        if (late.isNotEmpty) ...[
          SectionDivider(
            label: '${l10n.salaryLateTitle} · ${formatTjs(lateSum)}',
          ),
          gap,
          AppFormHint(l10n.salaryLateHint),
          gap,
          ..._tiles(late, late: true),
        ],
      ],
    );
  }
}

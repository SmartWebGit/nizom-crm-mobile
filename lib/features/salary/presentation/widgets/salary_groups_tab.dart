import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_group_tile.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_substitutions.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';

/// "Группы" of a teacher's record: what the students of each group paid in the month, and the
/// lessons held by somebody else than planned.
class SalaryGroupsTab extends StatelessWidget {
  const SalaryGroupsTab({super.key, required this.record});

  final PayrollRecord record;

  @override
  Widget build(BuildContext context) {
    final groups = record.groups;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (groups.isEmpty) AppFormHint(context.l10n.salaryGroupsEmpty),
          for (final (index, group) in groups.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.s2),
            SalaryGroupTile(group: group),
          ],
          if (record.substitutions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s4),
            SalarySubstitutions(items: record.substitutions),
          ],
        ],
      ),
    );
  }
}

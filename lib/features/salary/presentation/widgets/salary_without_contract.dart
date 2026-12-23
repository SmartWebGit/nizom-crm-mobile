import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_unpaid_mentor.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_unpaid_mentor_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// Teachers who held lessons this month without a payroll contract: their pay is not counted.
class SalaryWithoutContract extends StatelessWidget {
  const SalaryWithoutContract({super.key, required this.mentors});

  final List<PayrollUnpaidMentor> mentors;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gap = SizedBox(height: AppSpacing.s2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.salaryWithoutContractTitle),
        gap,
        AppFormHint(l10n.salaryWithoutContractHint),
        for (final mentor in mentors) ...[
          gap,
          SalaryUnpaidMentorTile(
            key: ValueKey(mentor.mentorId),
            mentor: mentor,
          ),
        ],
      ],
    );
  }
}

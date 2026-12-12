import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// Teachers who held lessons this month without a payroll contract: their pay is not counted.
/// A tap opens the card, where the contract is added.
class SalaryWithoutContract extends StatelessWidget {
  const SalaryWithoutContract({super.key, required this.mentors});

  final List<PayrollMentorWithoutContract> mentors;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.salaryWithoutContractTitle),
        const SizedBox(height: AppSpacing.s2),
        for (final mentor in mentors) ...[
          AppTile(
            title: mentor.fullName,
            subtitle: l10n.salaryWithoutContractLessons(mentor.lessonCount),
            leading: const Icon(LucideIcons.fileWarning),
            state: TileState.problem,
            onTap: () => context.push(AppRoutes.mentorCard(mentor.mentorId)),
          ),
          const SizedBox(height: AppSpacing.s2),
        ],
      ],
    );
  }
}

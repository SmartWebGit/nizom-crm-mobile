import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/widgets/payroll_contract_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_unpaid_mentor.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// Teachers who held lessons this month without a payroll contract: their pay is not counted. The
/// button makes the contract right here, from the first of those lessons; a tap opens the card.
class SalaryWithoutContract extends ConsumerWidget {
  const SalaryWithoutContract({super.key, required this.mentors});

  final List<PayrollUnpaidMentor> mentors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final readOnly = ref.watch(isReadOnlyProvider);
    const gap = SizedBox(height: AppSpacing.s2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.salaryWithoutContractTitle),
        gap,
        AppFormHint(l10n.salaryWithoutContractHint),
        for (final mentor in mentors) ...[
          gap,
          AppTile(
            title: mentor.fullName,
            titleMaxLines: 2,
            subtitle: [
              l10n.salaryWithoutContractLessons(
                mentor.lessonCount,
                mentor.heldLessonCount,
              ),
              [
                salaryDaySpan(l10n, mentor.firstDate, mentor.lastDate),
                ...mentor.groupNames,
              ].where((part) => part.isNotEmpty).join(' · '),
            ].where((line) => line.isNotEmpty).join('\n'),
            subtitleMaxLines: 4,
            leading: const Icon(LucideIcons.fileWarning),
            state: TileState.problem,
            onTap: () => context.push(AppRoutes.mentorCard(mentor.mentorId)),
            bottom: can(role, AppAction.employeesContract)
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppButton(
                      label: l10n.salaryWithoutContractAdd,
                      variant: AppButtonVariant.outline,
                      size: AppButtonSize.small,
                      expanded: false,
                      icon: LucideIcons.plus,
                      locked: readOnly,
                      onPressed: () => PayrollContractSheet.show(
                        context,
                        subject: PayrollSubject.mentor(mentor.mentorId),
                        from: mentor.firstDate,
                      ),
                    ),
                  )
                : null,
          ),
        ],
      ],
    );
  }
}

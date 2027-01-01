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
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/providers/payroll_contracts_providers.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/widgets/payroll_contract_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_unpaid_mentor.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// A teacher whose lessons are not paid for: how many, when and in which groups. The button makes
/// the contract right here, from the first of those lessons; a tap opens the card.
class SalaryUnpaidMentorTile extends ConsumerStatefulWidget {
  const SalaryUnpaidMentorTile({super.key, required this.mentor});

  final PayrollUnpaidMentor mentor;

  @override
  ConsumerState<SalaryUnpaidMentorTile> createState() =>
      _SalaryUnpaidMentorTileState();
}

class _SalaryUnpaidMentorTileState
    extends ConsumerState<SalaryUnpaidMentorTile> {
  bool _loading = false;

  /// A contract that starts later in the month is asked for first: the new one ends before it and
  /// starts with the same pay.
  Future<void> _addContract() async {
    if (_loading) return;
    final mentor = widget.mentor;
    final subject = PayrollSubject.mentor(mentor.mentorId);
    setState(() => _loading = true);
    final versions = await ref
        .read(payrollContractActionsProvider)
        .versionsOf(subject);
    if (!mounted) return;
    setState(() => _loading = false);
    await PayrollContractSheet.show(
      context,
      subject: subject,
      versions: versions,
      from: mentor.firstDate,
      personName: mentor.fullName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mentor = widget.mentor;
    return AppTile(
      title: mentor.fullName,
      titleMaxLines: 2,
      subtitle: [
        l10n.salaryWithoutContractLessons(
          mentor.lessonCount,
          mentor.heldLessonCount,
        ),
        [
          salaryDaySpan(l10n, mentor.firstDate, mentor.lastDate),
          ...mentor.groups,
        ].where((part) => part.isNotEmpty).join(' · '),
      ].where((line) => line.isNotEmpty).join('\n'),
      subtitleMaxLines: 4,
      leading: const Icon(LucideIcons.fileWarning),
      state: TileState.problem,
      onTap: () => context.push(AppRoutes.mentorCard(mentor.mentorId)),
      bottom: can(ref.watch(currentRoleProvider), AppAction.employeesContract)
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                label: l10n.salaryWithoutContractAdd,
                variant: AppButtonVariant.outline,
                size: AppButtonSize.small,
                expanded: false,
                icon: LucideIcons.plus,
                loading: _loading,
                locked: ref.watch(isReadOnlyProvider),
                onPressed: _addContract,
              ),
            )
          : null,
    );
  }
}

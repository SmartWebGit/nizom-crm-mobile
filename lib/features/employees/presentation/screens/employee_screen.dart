import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/role_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/providers/employees_providers.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/widgets/employee_more_button.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/widgets/payroll_contracts_section.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_contacts_card.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_facts_card.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_header.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// An employee's card for the branch's staff: who it is, how to reach them and what they do at
/// the center; "⋯" changes, re-photos and deletes (for a role below one's own).
class EmployeeScreen extends ConsumerWidget {
  const EmployeeScreen({super.key, required this.employeeId});

  final int employeeId;

  Future<void> _refresh(WidgetRef ref) async {
    try {
      final _ = await ref.refresh(employeeDetailProvider(employeeId).future);
    } on Object {
      // The screen shows the error with "Retry"; the pull gesture just ends.
    }
  }

  List<PersonFact> _facts(AppLocalizations l10n, Employee employee) {
    final experience = employee.experience;
    return [
      (
        icon: LucideIcons.building2,
        label: l10n.fieldCenter,
        value: employee.centerName,
      ),
      (
        icon: LucideIcons.briefcase,
        label: l10n.mentorExperience,
        value: experience == null
            ? null
            : l10n.mentorExperienceYears(experience),
      ),
      (
        icon: LucideIcons.keyRound,
        label: l10n.mentorLogin,
        value: employee.username,
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    const sectionGap = SizedBox(height: AppSpacing.s4);
    const gap = SizedBox(height: AppSpacing.s2);
    final detail = ref.watch(employeeDetailProvider(employeeId));
    final employee = detail.value;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.employeeCardTitle),
        actions: [
          if (employee != null && EmployeeMoreButton.visibleFor(ref, employee))
            EmployeeMoreButton(employee: employee),
        ],
      ),
      body: AsyncValueView<Employee>(
        value: detail,
        onRetry: () => ref.invalidate(employeeDetailProvider(employeeId)),
        loading: ListView(
          padding: context.screenPadding,
          children: const [
            ProfileBlockSkeleton(lines: 2),
            SizedBox(height: AppSpacing.s4),
            ProfileBlockSkeleton(lines: 3),
          ],
        ),
        data: (employee) => AppRefresh(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: context.screenPadding,
            children: [
              PersonHeader(
                id: employee.id,
                name: employee.fullName,
                imageUrl: employee.imageUrl,
                status: employee.activeStatus,
                caption: employee.role?.label(l10n),
              ),
              sectionGap,
              SectionDivider(label: l10n.mentorContacts),
              gap,
              PersonContactsCard(
                phone: employee.phone,
                email: employee.email,
                address: employee.address,
                gender: employee.gender,
                birthday: employee.birthday,
              ),
              sectionGap,
              SectionDivider(label: l10n.mentorWork),
              gap,
              PersonFactsCard(facts: _facts(l10n, employee)),
              if (PayrollContractsSection.visibleFor(ref)) ...[
                sectionGap,
                PayrollContractsSection(
                  subject: PayrollSubject.employee(employee.id),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

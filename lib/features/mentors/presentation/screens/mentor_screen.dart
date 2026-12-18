import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentors_providers.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_document_row.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_more_button.dart';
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

/// A teacher's card for the branch's staff: who it is, how to reach them, what they do at the
/// center and their document; "⋯" changes, re-photos, uploads and deletes.
class MentorScreen extends ConsumerWidget {
  const MentorScreen({super.key, required this.mentorId});

  final int mentorId;

  Future<void> _refresh(WidgetRef ref) async {
    try {
      final _ = await ref.refresh(mentorDetailProvider(mentorId).future);
    } on Object {
      // The screen shows the error with "Retry"; the pull gesture just ends.
    }
  }

  List<PersonFact> _facts(AppLocalizations l10n, MentorProfile mentor) {
    final experience = mentor.experience;
    final groups = mentor.groupsCount;
    final students = mentor.studentsCount;
    return [
      (
        icon: LucideIcons.building2,
        label: l10n.fieldCenter,
        value: mentor.centerName,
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
        value: mentor.username,
      ),
      if (groups != null)
        (
          icon: LucideIcons.users,
          label: l10n.mentorActiveGroups,
          value: '$groups',
        ),
      if (students != null)
        (
          icon: LucideIcons.graduationCap,
          label: l10n.mentorTotalStudents,
          value: '$students',
        ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    const sectionGap = SizedBox(height: AppSpacing.s4);
    const gap = SizedBox(height: AppSpacing.s2);
    final detail = ref.watch(mentorDetailProvider(mentorId));
    final mentor = detail.value;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.mentorCardTitle),
        actions: [
          if (mentor != null && MentorMoreButton.visibleFor(ref))
            MentorMoreButton(mentor: mentor),
        ],
      ),
      body: AsyncValueView<MentorProfile>(
        value: detail,
        onRetry: () => ref.invalidate(mentorDetailProvider(mentorId)),
        loading: ListView(
          padding: context.screenPadding,
          children: const [
            ProfileBlockSkeleton(lines: 2),
            SizedBox(height: AppSpacing.s4),
            ProfileBlockSkeleton(lines: 3),
          ],
        ),
        data: (mentor) => AppRefresh(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: context.screenPadding,
            children: [
              PersonHeader(
                id: mentor.id,
                name: mentor.fullName,
                imageUrl: mentor.imageUrl,
                status: mentor.activeStatus,
              ),
              sectionGap,
              SectionDivider(label: l10n.mentorContacts),
              gap,
              PersonContactsCard(
                phone: mentor.phone,
                email: mentor.email,
                address: mentor.address,
                gender: mentor.gender,
                birthday: mentor.birthday,
              ),
              sectionGap,
              SectionDivider(label: l10n.mentorWork),
              gap,
              PersonFactsCard(facts: _facts(l10n, mentor)),
              sectionGap,
              MentorDocumentRow(mentor: mentor),
              if (PayrollContractsSection.visibleFor(ref)) ...[
                sectionGap,
                PayrollContractsSection(
                  subject: PayrollSubject.mentor(mentor.id),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

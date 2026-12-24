import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_section.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_document_row.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_contacts_card.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_facts_card.dart';

/// "Данные" of a teacher's card: how to reach them, the experience, the login and the document.
class MentorDetailsTab extends StatelessWidget {
  const MentorDetailsTab({super.key, required this.mentor});

  final MentorProfile mentor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final experience = mentor.experience;
    final center = mentor.centerName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PersonContactsCard(
          phone: mentor.phone,
          email: mentor.email,
          address: mentor.address,
          gender: mentor.gender,
          birthday: mentor.birthday,
          framed: false,
        ),
        DeskSection(
          title: l10n.mentorWork,
          child: PersonFactsCard(
            framed: false,
            facts: [
              // The card's answer leaves the branch out: a "Not set" here would be untrue.
              if (center != null)
                (
                  icon: LucideIcons.building2,
                  label: l10n.fieldCenter,
                  value: center,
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
            ],
          ),
        ),
        const Divider(height: AppSpacing.s4h),
        MentorDocumentRow(mentor: mentor, framed: false),
      ],
    );
  }
}

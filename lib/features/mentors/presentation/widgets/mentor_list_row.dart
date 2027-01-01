import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_member_row.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One teacher of the staff's list: avatar, name, the groups and students under it, and a red row
/// when no payroll contract is in force (without one they cannot be given a group). A tap opens the
/// card.
class MentorListRow extends StatelessWidget {
  const MentorListRow({super.key, required this.mentor, this.skeleton = false});

  final MentorProfile mentor;

  /// The made-up row of the first-load skeleton: opens nothing.
  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final opens = !skeleton && mentor.id > 0;
    final noContract = mentor.hasActiveContract == false;
    final groups = mentor.groupsCount;
    final students = mentor.studentsCount;
    final status = mentor.activeStatus;
    return GroupMemberRow(
      id: mentor.id,
      name: mentor.fullName,
      imageUrl: mentor.imageUrl,
      alert: noContract,
      caption: noContract
          ? l10n.mentorNoContract
          : groups == null || students == null
          ? null
          : l10n.mentorGroupsAndStudents(groups, students),
      badge: status == GroupStatus.inactive
          ? StatusBadge(label: status!.label(l10n), tone: status.tone)
          : null,
      showChevron: opens,
      onTap: opens ? () => context.push(AppRoutes.mentorCard(mentor.id)) : null,
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/student_card_access.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_rating_table.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_group_lessons.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// What a student sees under the course card (DESIGN.md, "Группа глазами студента"): "My lessons"
/// (their own marks and homework) and the rating by points, in a going or a finished group. Both
/// read the journal ([seesGroupJournal]); a group not started yet has none, and one calm card says
/// so.
class GroupMemberBlocks extends ConsumerWidget {
  const GroupMemberBlocks({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (!seesGroupJournal(ref.watch(currentRoleProvider), group)) {
      // A status this app does not know: nothing is guessed.
      if (group.status != GroupStatus.inactive) return const SizedBox.shrink();
      return EmptyState(
        icon: LucideIcons.calendarClock,
        message: l10n.groupNotStartedTitle,
        hint: l10n.groupNotStartedHint,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.groupMyLessons),
        const SizedBox(height: AppSpacing.s2),
        StudentGroupLessons(groupId: group.id),
        const SizedBox(height: AppSpacing.s4),
        SectionDivider(label: l10n.groupTabRating),
        const SizedBox(height: AppSpacing.s2),
        AppCard(
          padding: EdgeInsets.zero,
          child: GroupRatingTable(groupId: group.id),
        ),
      ],
    );
  }
}

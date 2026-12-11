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

/// What a student sees under the course card (DESIGN.md, "Группа глазами студента"): while the
/// group goes on, "My lessons" (their own marks and homework) and the rating by points. Both read
/// the journal, which the server opens only for a group going on ([seesGroupJournal]); before the
/// start and after the end one calm card says why there is nothing to show.
class GroupMemberBlocks extends ConsumerWidget {
  const GroupMemberBlocks({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (!seesGroupJournal(ref.watch(currentRoleProvider), group)) {
      final finished = group.status == GroupStatus.completed;
      return EmptyState(
        icon: finished ? LucideIcons.circleCheck : LucideIcons.calendarClock,
        message: finished ? l10n.groupFinishedTitle : l10n.groupNotStartedTitle,
        hint: finished ? l10n.groupFinishedHint : l10n.groupNotStartedHint,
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

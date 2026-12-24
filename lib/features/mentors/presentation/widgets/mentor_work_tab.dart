import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_preview_list.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_section.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_group_tile.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_lesson_tile.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/mentor_stat_tiles.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';

/// "Работа" of a teacher's card: the three numbers, every group they teach now and the last lessons
/// with who came. A row opens its group.
class MentorWorkTab extends StatelessWidget {
  const MentorWorkTab({
    super.key,
    required this.overview,
    required this.onOpenGroup,
  });

  final MentorDashboard overview;
  final ValueChanged<int> onOpenGroup;

  VoidCallback? _opens(int groupId) =>
      groupId > 0 ? () => onOpenGroup(groupId) : null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final groups = overview.groups;
    final lessons = overview.recentLessons;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MentorStatTiles(
          stats: overview.stats,
          lessonsHint: l10n.mentorStatLessonsHint,
        ),
        DeskSection(
          title: l10n.navGroups,
          child: groups.isEmpty
              ? EmptyState(
                  message: l10n.mentorNoGroups,
                  icon: LucideIcons.users,
                  framed: false,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s1h,
                  children: [
                    for (final group in groups)
                      MentorGroupTile(
                        group: group,
                        onTap: _opens(group.groupId),
                      ),
                  ],
                ),
        ),
        if (lessons.isNotEmpty)
          DeskSection(
            title: l10n.mentorRecentLessons,
            child: DeskPreviewList(
              showAllLabel: l10n.deskShowAll,
              rows: [
                for (final lesson in lessons)
                  MentorLessonTile(
                    lesson: lesson,
                    onTap: _opens(lesson.groupId),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

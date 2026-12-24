import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_preview_list.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_section.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_journal_comment.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_study_summary.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_stat_tile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_comment_row.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_group_entry_list.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_stat_tiles.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_upcoming_lesson.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_schedule_days.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// "Учёба" of the staff's student card: the numbers, the groups with each one's payment, the next
/// lessons and what the mentors wrote. Each part loads on its own.
class StaffStudentStudyTab extends ConsumerWidget {
  const StaffStudentStudyTab({super.key, required this.studentId});

  final int studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    const rows = SkeletonTileList(itemCount: 2, avatar: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AsyncBlock<StudentStudySummary>(
          value: ref.watch(studentStudySummaryProvider(studentId)),
          onRetry: () => ref.invalidate(studentStudySummaryProvider(studentId)),
          loading: const SkeletonBox(height: ProfileStatTile.skeletonHeight),
          data: (summary) => StudentStatTiles(
            summary: summary,
            attendanceHint: l10n.studentStatAttendanceHint(
              summary.presentCount,
              summary.totalLessons,
            ),
            gradeHint: l10n.studentStatGradeHint(summary.scoredLessonsCount),
          ),
        ),
        DeskSection(
          title: l10n.navGroups,
          child: AsyncBlock<List<StudentGroupOverviewItem>>(
            value: ref.watch(studentGroupsOverviewProvider(studentId)),
            onRetry: () =>
                ref.invalidate(studentGroupsOverviewProvider(studentId)),
            loading: rows,
            data: (groups) => groups.isEmpty
                ? EmptyState(
                    message: l10n.staffStudentNoGroups,
                    icon: LucideIcons.users,
                    framed: false,
                  )
                : StudentGroupEntryList(groups: groups),
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        // No heading: every day stands under its own ("Today · 24 Dec").
        AsyncBlock<List<StudentUpcomingLesson>>(
          value: ref.watch(studentNextLessonsProvider(studentId)),
          onRetry: () => ref.invalidate(studentNextLessonsProvider(studentId)),
          isEmpty: (lessons) => lessons.isEmpty,
          isSecondary: true,
          loading: rows,
          data: (lessons) =>
              StudentScheduleDays(lessons: lessons, forStaff: true),
        ),
        AsyncBlock<List<StudentJournalComment>>(
          value: ref.watch(studentCommentsProvider(studentId)),
          onRetry: () => ref.invalidate(studentCommentsProvider(studentId)),
          isEmpty: (comments) => comments.isEmpty,
          isSecondary: true,
          loading: const SizedBox.shrink(),
          data: (comments) => DeskSection(
            title: l10n.studentMentorCommentsTitle,
            child: DeskPreviewList(
              showAllLabel: l10n.deskShowAll,
              rows: [
                for (final comment in comments)
                  AppTile.custom(child: StudentCommentRow(comment: comment)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

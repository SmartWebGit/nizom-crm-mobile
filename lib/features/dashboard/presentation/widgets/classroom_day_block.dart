import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/classroom_timeline.dart';
import 'package:nizom_crm_mobile/shared/widgets/lesson_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One room of the day: its name and seats, then its lessons by time (an overlap with another
/// lesson in the same room is marked red), or "Free all day". A lesson opens its group.
class ClassroomDayBlock extends StatelessWidget {
  const ClassroomDayBlock({
    super.key,
    required this.classroom,
    this.isToday = false,
  });

  final TimelineClassroom classroom;

  /// Only today's timeline reflects real-time availability; other days are anchored to opening hour.
  final bool isToday;

  VoidCallback? _open(BuildContext context, TimelineLesson lesson) {
    final cluster = lesson.clusterGroupId;
    if (lesson.isCluster && cluster != null && cluster > 0) {
      return () => context.push(AppRoutes.clusterGroup(cluster));
    }
    if (!lesson.isCluster && lesson.groupId > 0) {
      return () => context.push(AppRoutes.groupJournal(lesson.groupId));
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final capacity = classroom.capacity;
    final title = capacity == null
        ? classroom.name
        : '${classroom.name} · ${l10n.dashboardSeats(capacity)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s4),
        Row(
          children: [
            Expanded(child: SectionDivider(label: title)),
            if (isToday && classroom.isAvailableNow) ...[
              const SizedBox(width: AppSpacing.s2),
              StatusBadge(
                label: l10n.dashboardRoomFreeNow,
                tone: AppTone.success,
              ),
            ],
          ],
        ),
        if (classroom.lessons.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s2),
            child: Text(
              l10n.dashboardRoomFree,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.appColors.successText,
              ),
            ),
          ),
        for (final lesson in classroom.lessons) ...[
          const SizedBox(height: AppSpacing.s1h),
          LessonRow(
            time: lesson.startTime,
            title: lesson.groupName,
            subtitle: [
              l10n.dashboardUntil(lesson.endTime),
              ?lesson.mentorName,
              if (lesson.isConflict && lesson.conflictGroupNames.isNotEmpty)
                l10n.dashboardOverlapsWith(
                  lesson.conflictGroupNames.join(', '),
                ),
            ].join(' · '),
            badge: lesson.isConflict
                ? StatusBadge(
                    label: l10n.dashboardConflict,
                    tone: AppTone.error,
                  )
                : null,
            onTap: _open(context, lesson),
          ),
        ],
      ],
    );
  }
}

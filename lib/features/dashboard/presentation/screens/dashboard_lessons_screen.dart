import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/day_lesson_status.dart';
import 'package:nizom_crm_mobile/core/enums/day_lesson_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/widgets/dashboard_day_header.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/widgets/day_lessons_counters.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_lessons.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/lesson_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// "Topics and homework" (web `/dashboard/lesson-plans`): any day's lessons of the branch and
/// whether the teacher wrote the topic and the homework, the unfilled first. A lesson opens the
/// group's journal. The staff home shows only today's; here any day.
class DashboardLessonsScreen extends ConsumerWidget {
  const DashboardLessonsScreen({super.key});

  /// "Teacher · room", the scheduled teacher too when someone stood in.
  static String? _details(DayLesson lesson) {
    final mentor = lesson.isSubstitution && lesson.scheduledMentorName != null
        ? '${lesson.mentorName ?? ''} ← ${lesson.scheduledMentorName}'
        : lesson.mentorName;
    final text = [?mentor, ?lesson.classroomName].join(' · ');
    return text.isEmpty ? null : text;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.dashboardLessonsTitle),
      ),
      body: AppRefresh(
        onRefresh: () => ref.refresh(dashboardLessonsProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            DashboardDayHeader(day: lessonsDayProvider),
            const SizedBox(height: AppSpacing.s3),
            AsyncBlock<DayLessons>(
              value: ref.watch(dashboardLessonsProvider),
              onRetry: () => ref.invalidate(dashboardLessonsProvider),
              isEmpty: (day) => day.lessons.isEmpty,
              emptyMessage: l10n.dashboardNoLessonsThatDay,
              emptyIcon: LucideIcons.calendar,
              loading: const SkeletonTileList(avatar: false),
              data: (day) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DayLessonsCounters(summary: day.summary),
                  for (final lesson in day.lessons) ...[
                    const SizedBox(height: AppSpacing.s1h),
                    LessonRow(
                      time: shortTime(lesson.startTime),
                      title: lesson.groupName,
                      subtitle: _details(lesson),
                      live: lesson.status == DayLessonStatus.inProgress,
                      badge: switch (lesson.status) {
                        final status? => StatusBadge(
                          label: status.label(l10n),
                          tone: status.tone,
                        ),
                        null => null,
                      },
                      onTap: lesson.groupId > 0
                          ? () => context.push(
                              AppRoutes.groupJournal(lesson.groupId),
                            )
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

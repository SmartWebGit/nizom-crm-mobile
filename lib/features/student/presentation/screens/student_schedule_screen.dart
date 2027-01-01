import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_upcoming_lesson.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_schedule_days.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The student's coming lessons by day (`upcoming-lessons`, up to 50): "Today · 9 Dec", "Tomorrow",
/// then weekdays. A bottom-bar tab of the student. Not on the canvas: laid out as the mentor's
/// week.
class StudentScheduleScreen extends ConsumerWidget {
  const StudentScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final lessons = ref.watch(studentUpcomingLessonsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AppRefresh(
          onRefresh: () async {
            ref.invalidate(studentUpcomingLessonsProvider);
            try {
              await ref.read(studentUpcomingLessonsProvider.future);
            } on Object {
              // The block shows its own error with "Retry"; the pull gesture just ends.
            }
          },
          child: ListView(
            padding: context.screenPadding,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              Semantics(
                header: true,
                child: Text(l10n.navSchedule, style: textTheme.titleLarge),
              ),
              const SizedBox(height: AppSpacing.s3),
              AsyncBlock<List<StudentUpcomingLesson>>(
                value: lessons,
                onRetry: () => ref.invalidate(studentUpcomingLessonsProvider),
                isEmpty: (list) => list.isEmpty,
                emptyMessage: l10n.studentNoUpcomingLessons,
                emptyIcon: LucideIcons.calendar,
                loading: const SkeletonTileList(itemCount: 5, avatar: false),
                data: (list) => StudentScheduleDays(lessons: list),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_recent_lesson.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_recent_lesson_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "My lessons" of the group screen for a student: the newest past lessons of this group with the
/// topic, the homework and the student's own mark and grade.
class StudentGroupLessons extends ConsumerWidget {
  const StudentGroupLessons({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = dushanbeNow();
    return AsyncBlock<List<StudentRecentLesson>>(
      value: ref.watch(studentGroupLessonsProvider(groupId)),
      onRetry: () => ref.invalidate(studentGroupLessonsProvider(groupId)),
      isEmpty: (list) => list.isEmpty,
      emptyMessage: l10n.studentNoPastLessons,
      emptyIcon: LucideIcons.bookOpen,
      loading: const SkeletonTileList(itemCount: 2, avatar: false),
      data: (lessons) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, lesson) in lessons.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.s1h),
            StudentRecentLessonRow(lesson: lesson, now: now, showGroup: false),
          ],
        ],
      ),
    );
  }
}

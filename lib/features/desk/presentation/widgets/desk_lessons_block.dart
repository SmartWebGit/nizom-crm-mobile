import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/day_lesson_status.dart';
import 'package:nizom_crm_mobile/core/enums/day_lesson_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_lessons.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_counter_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/lesson_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// "Lessons today" of the branch for the head of it: how many, how many going on, how many went by
/// without a topic or homework; then the lessons themselves, the unfilled first. A row opens the
/// group's journal. A few rows, the rest on "Show all".
class DeskLessonsBlock extends StatefulWidget {
  const DeskLessonsBlock({super.key, required this.day});

  final DayLessons day;

  @override
  State<DeskLessonsBlock> createState() => _DeskLessonsBlockState();
}

class _DeskLessonsBlockState extends State<DeskLessonsBlock> {
  static const int _previewRows = 3;

  bool _all = false;

  /// "Teacher · room", or nothing when neither is known.
  static String? _details(DayLesson lesson) {
    final text = [?lesson.mentorName, ?lesson.classroomName].join(' · ');
    return text.isEmpty ? null : text;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final summary = widget.day.summary;
    final lessons = widget.day.lessons;

    if (lessons.isEmpty) {
      return EmptyState(
        message: l10n.deskNoLessonsToday,
        icon: LucideIcons.calendar,
        actionLabel: l10n.deskOpenClassrooms,
        onAction: () => context.push(AppRoutes.dashboardSchedule),
      );
    }

    final shown = _all ? lessons : lessons.take(_previewRows).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: TodayCounterPlate(
                  icon: LucideIcons.calendarRange,
                  iconFace: colors.primaryFill,
                  iconEdge: colors.primaryEdge,
                  iconColor: colors.onSuccess,
                  value: '${summary.totalLessons}',
                  label: l10n.deskLessonsTotalLabel,
                ),
              ),
              const SizedBox(width: AppSpacing.s1h),
              Expanded(
                child: TodayCounterPlate(
                  icon: LucideIcons.play,
                  iconFace: colors.successFill,
                  iconEdge: colors.successEdge,
                  iconColor: colors.onSuccess,
                  value: '${summary.inProgressCount}',
                  label: l10n.deskLessonsActiveLabel,
                ),
              ),
              const SizedBox(width: AppSpacing.s1h),
              Expanded(
                child: TodayCounterPlate(
                  icon: LucideIcons.circleAlert,
                  iconFace: colors.warningFill,
                  iconEdge: colors.warningEdge,
                  iconColor: colors.onWarning,
                  value: '${summary.gaps}',
                  label: l10n.deskLessonsGapsLabel,
                  state: summary.gaps > 0
                      ? TileState.attention
                      : TileState.normal,
                ),
              ),
            ],
          ),
        ),
        for (final lesson in shown) ...[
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
                    AppRoutes.groupJournal(
                      lesson.groupId,
                      lessonId: lesson.lessonId,
                      date: lesson.lessonDate,
                    ),
                  )
                : null,
          ),
        ],
        if (!_all && lessons.length > _previewRows) ...[
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: l10n.deskShowAllLessons(lessons.length),
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            onPressed: () => setState(() => _all = true),
          ),
        ],
      ],
    );
  }
}

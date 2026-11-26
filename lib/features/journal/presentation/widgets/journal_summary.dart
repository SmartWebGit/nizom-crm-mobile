import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_counts.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_status.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_row_mode_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The summary card of the day (DESIGN.md, "Журнал · день"): a bar split by status, "4/10" marked,
/// and the lesson badge (not held / held / ahead). Under it the switch of what the rows show
/// ("Attendance / Grades 0–10") and the green "The rest" button that marks everyone not marked yet
/// as present.
///
/// The bar only repeats the numbers, so no status rests on color alone: each row says its status
/// in words.
class JournalSummary extends ConsumerWidget {
  const JournalSummary({super.key, required this.groupId, required this.day});

  final int groupId;
  final JournalDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final key = (groupId: groupId, lessonId: day.lessonId);
    final draft = ref.watch(journalDraftProvider(key));
    final mode = ref.watch(journalRowModeProvider(groupId));
    final editable = isJournalEditable(ref, day);
    final type = draft.lessonType ?? day.type;

    final counts = JournalCounts.of(
      day.students.where((s) => s.hasEntry).map(draft.attendanceOf),
    );
    final showRest = editable && counts.unmarked > 0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _StatusBar(counts: counts)),
              const SizedBox(width: AppSpacing.s3),
              Text(
                '${counts.marked}/${counts.total}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(width: AppSpacing.s2),
              _LessonBadge(day: day),
            ],
          ),
          if (counts.total > 0) ...[
            const SizedBox(height: AppSpacing.s3),
            Row(
              children: [
                Expanded(
                  child: AppSegmented<JournalRowMode>(
                    selected: mode,
                    onChanged: (next) =>
                        ref
                                .read(journalRowModeProvider(groupId).notifier)
                                .state =
                            next,
                    segments: [
                      AppSegment(
                        value: JournalRowMode.attendance,
                        label: l10n.journalEntryAttendance,
                      ),
                      AppSegment(
                        value: JournalRowMode.grades,
                        label: l10n.journalModeGrades(type.maxGrade.toInt()),
                      ),
                    ],
                  ),
                ),
                if (showRest) ...[
                  const SizedBox(width: AppSpacing.s2),
                  AppButton(
                    label: counts.marked == 0
                        ? l10n.journalMarkAllPresent
                        : l10n.journalRestPresent,
                    icon: Icons.done_all_rounded,
                    variant: AppButtonVariant.success,
                    size: AppButtonSize.small,
                    expanded: false,
                    onPressed: () => ref
                        .read(journalDraftProvider(key).notifier)
                        .markUnmarkedPresent(day.students),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The bar: present, late, absent, excused, in that order (the order of the keys); the rest of the
/// track is the students not marked yet.
class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.counts});

  final JournalCounts counts;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final segments = [
      (counts.present, colors.success),
      (counts.late, colors.warning),
      (counts.absent, Theme.of(context).colorScheme.error),
      (counts.excused, colors.neutral),
      (counts.unmarked, colors.track),
    ];

    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: AppRadius.smBorder,
        child: SizedBox(
          height: AppSpacing.s2h,
          child: counts.total == 0
              ? ColoredBox(color: colors.track)
              : Row(
                  children: [
                    for (final (count, color) in segments)
                      if (count > 0)
                        Expanded(
                          flex: count,
                          child: ColoredBox(color: color),
                        ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// "Ahead" for a lesson still to come, else "Held" or "Not held".
class _LessonBadge extends StatelessWidget {
  const _LessonBadge({required this.day});

  final JournalDay day;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (day.isInFuture) {
      return StatusBadge(label: l10n.journalLessonAhead, tone: StatusTone.info);
    }
    return day.status == LessonStatus.held
        ? StatusBadge(label: l10n.journalLessonHeld, tone: StatusTone.success)
        : StatusBadge(label: l10n.journalNotHeld, tone: StatusTone.warning);
  }
}

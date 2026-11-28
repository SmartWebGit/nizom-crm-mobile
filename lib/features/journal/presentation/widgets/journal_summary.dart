import 'dart:math' as math;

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
      padding: const EdgeInsets.all(AppSpacing.s2h),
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
            _ModeRow(
              labels: [
                l10n.journalEntryAttendance,
                l10n.journalModeGrades(type.maxGrade.toInt()),
              ],
              modes: AppSegmented<JournalRowMode>(
                selected: mode,
                onChanged: (next) =>
                    ref.read(journalRowModeProvider(groupId).notifier).state =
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
              restLabel: !showRest
                  ? null
                  : counts.marked == 0
                  ? l10n.journalMarkAllPresent
                  : l10n.journalRestPresent,
              onRest: () => ref
                  .read(journalDraftProvider(key).notifier)
                  .markUnmarkedPresent(day.students),
            ),
          ],
        ],
      ),
    );
  }
}

/// The switch of the rows and "The rest" next to it; under it when the words of both do not fit in
/// one line, so that nothing is cut.
class _ModeRow extends StatelessWidget {
  const _ModeRow({
    required this.modes,
    required this.labels,
    required this.restLabel,
    required this.onRest,
  });

  final Widget modes;

  /// The words of the switch, to measure them.
  final List<String> labels;

  /// `null`: no button (everybody is marked, or the lesson cannot be changed).
  final String? restLabel;
  final VoidCallback onRest;

  @override
  Widget build(BuildContext context) {
    final label = restLabel;
    if (label == null) return modes;

    final style = Theme.of(context).textTheme.labelMedium;
    double widthOf(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    // Each half of the switch needs the longest word and its padding; the track has its own inset.
    final switchWidth =
        (labels.map(widthOf).reduce(math.max) + AppSpacing.s2 * 2) *
            labels.length +
        AppSpacing.s1h;
    final buttonWidth =
        widthOf(label) + AppButtonSize.small.horizontalPadding * 2;

    Widget button({required bool alone}) => AppButton(
      label: label,
      // Next to the switch there is no room for the icon.
      icon: alone ? Icons.done_all_rounded : null,
      variant: AppButtonVariant.success,
      size: AppButtonSize.small,
      expanded: alone,
      onPressed: onRest,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (switchWidth + buttonWidth + AppSpacing.s1h <=
            constraints.maxWidth) {
          return Row(
            children: [
              Expanded(child: modes),
              const SizedBox(width: AppSpacing.s1h),
              button(alone: false),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            modes,
            const SizedBox(height: AppSpacing.s2),
            button(alone: true),
          ],
        );
      },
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
                  // A `ColoredBox` without a child is 0 high unless the row stretches it.
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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

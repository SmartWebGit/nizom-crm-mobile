import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_counts.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_row_mode_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_status_bar.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_summary_lesson_badge.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_summary_mode_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';

/// The summary card of the day (DESIGN.md, "Журнал · день"): a bar split by status, "4/10" marked,
/// and the lesson badge (not held / held / ahead). Under it the switch of what the rows show
/// ("Attendance / Grades 0–10") and the green "The rest" button that marks everyone not marked yet
/// as present.
///
/// A student (a viewer) gets no "4/10": how many are marked is the mentor's progress, and to a
/// student it reads as "4 of 10 came".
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
    final viewer = isJournalViewer(ref);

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
              Expanded(child: JournalStatusBar(counts: counts)),
              const SizedBox(width: AppSpacing.s3),
              if (!viewer) ...[
                Text(
                  '${counts.marked}/${counts.total}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(width: AppSpacing.s2),
              ],
              JournalSummaryLessonBadge(day: day, viewer: viewer),
            ],
          ),
          if (counts.total > 0) ...[
            const SizedBox(height: AppSpacing.s3),
            JournalSummaryModeRow(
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

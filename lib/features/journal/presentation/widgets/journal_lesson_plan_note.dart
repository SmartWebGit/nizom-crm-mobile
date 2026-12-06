import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_plan_line.dart';

/// Why the lesson on screen differs from the schedule, as on the web: "Substitution — scheduled
/// teacher: …" and / or "Unplanned lesson". Nothing when the lesson goes by the schedule.
class JournalLessonPlanNote extends ConsumerWidget {
  const JournalLessonPlanNote({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lesson = ref.watch(journalActiveLessonProvider(groupId)).valueOrNull;
    if (lesson == null || (!lesson.isSubstituted && !lesson.isUnplanned)) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final name = lesson.scheduledMentorName ?? l10n.notSpecified;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (lesson.isSubstituted)
            JournalLessonPlanLine(
              icon: LucideIcons.arrowLeftRight,
              text: l10n.journalLessonSubstitution(name),
            ),
          if (lesson.isUnplanned)
            JournalLessonPlanLine(
              icon: LucideIcons.calendarPlus,
              text: l10n.journalLessonUnplanned,
            ),
        ],
      ),
    );
  }
}

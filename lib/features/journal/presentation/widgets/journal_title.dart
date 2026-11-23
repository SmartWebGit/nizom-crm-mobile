import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';

/// App bar title: the group, and under it the weekday, date and time of the lesson on screen
/// ("Mon, 10.11.2026 · 14:00 — 15:30"). "Journal" until the lesson is loaded.
class JournalTitle extends ConsumerWidget {
  const JournalTitle({super.key, required this.groupId});

  final int groupId;

  static String _subtitle(JournalDay day, BuildContext context) {
    final date = formatDate(day.date);
    final weekday = day.weekday?.shortLabel(context.l10n);
    final time = day.timeRange;
    return [if (weekday != null) '$weekday, $date' else date, ?time].join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lesson = ref.watch(journalActiveLessonProvider(groupId)).valueOrNull;
    final day = lesson == null
        ? null
        : ref
              .watch(
                journalDayProvider((groupId: groupId, lessonId: lesson.id)),
              )
              .valueOrNull;
    if (day == null || day.groupName.isEmpty) {
      return Text(context.l10n.journalTitle);
    }

    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          day.groupName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall,
        ),
        Text(
          _subtitle(day, context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

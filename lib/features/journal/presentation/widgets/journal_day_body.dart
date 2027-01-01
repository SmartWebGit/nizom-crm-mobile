import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_skeleton.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_state_fade.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';

/// Everything under the lesson strip. Works out which lesson is on screen, then loads it, and
/// shows loading (skeleton), a failure with "Retry", "no lessons", or the day itself.
///
/// A reload of the same lesson (after a save) keeps the day on screen; only another lesson
/// starts from the skeleton.
class JournalDayBody extends ConsumerWidget {
  const JournalDayBody({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lesson = ref.watch(journalActiveLessonProvider(groupId));

    final (Object stateKey, Widget content) = lesson.when(
      loading: () => ('loading', const JournalDaySkeleton()),
      error: (error, _) {
        if (lesson.isLoading) return ('loading', const JournalDaySkeleton());
        return (
          'error',
          ErrorState(
            message: errorMessage(l10n, error),
            onRetry: () {
              ref.invalidate(journalMonthsProvider(groupId));
              ref.invalidate(journalBlocksProvider(groupId));
              ref.invalidate(journalLessonsProvider);
            },
          ),
        );
      },
      data: (active) {
        if (active == null) {
          return (
            'empty',
            EmptyState(
              message: l10n.journalNoLessons,
              icon: LucideIcons.calendarX,
            ),
          );
        }

        final key = (groupId: groupId, lessonId: active.id);
        final day = ref.watch(journalDayProvider(key));
        return day.when(
          skipLoadingOnReload: true,
          loading: () => ('loading', const JournalDaySkeleton()),
          error: (error, _) {
            if (day.isLoading) return ('loading', const JournalDaySkeleton());
            return (
              'error',
              ErrorState(
                message: errorMessage(l10n, error),
                onRetry: () => ref.invalidate(journalDayProvider(key)),
              ),
            );
          },
          data: (data) =>
              (('day', active.id), JournalDayView(groupId: groupId, day: data)),
        );
      },
    );

    return AppStateFade(state: stateKey, child: content);
  }
}

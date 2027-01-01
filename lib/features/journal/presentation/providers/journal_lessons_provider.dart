import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_navigation.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_period.dart';

import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';

/// One month or lesson block of one group.
typedef JournalPeriodKey = ({int groupId, JournalPeriod period});

/// Lessons of one period in date order, for the strip above the day.
final journalLessonsProvider = FutureProvider.autoDispose
    .family<List<JournalLesson>, JournalPeriodKey>(
      (ref, key) => ref
          .watch(journalRepositoryProvider)
          .getLessons(key.groupId, key.period),
    );

/// The lesson on screen: the user's pick, else the one shown so far, else the default one. `null`
/// data: the group has no lessons (in this period, or at all).
final journalActiveLessonProvider = NotifierProvider.autoDispose
    .family<JournalActiveLesson, AsyncValue<JournalLesson?>, int>(
      JournalActiveLesson.new,
    );

class JournalActiveLesson extends Notifier<AsyncValue<JournalLesson?>> {
  JournalActiveLesson(this.groupId);

  final int groupId;

  /// Outlives a reload of the list: what is typed belongs to this lesson.
  int? _shownId;

  @override
  AsyncValue<JournalLesson?> build() {
    final period = ref.watch(journalActivePeriodProvider(groupId));
    return period.when(
      loading: () => const AsyncLoading<JournalLesson?>(),
      // "Retry" on a failed months load reloads it: show that as loading, not as the old error.
      error: (error, stack) => period.isLoading
          ? const AsyncLoading<JournalLesson?>()
          : AsyncError<JournalLesson?>(error, stack),
      data: (value) {
        if (value == null) return const AsyncData<JournalLesson?>(null);
        final lessons = ref.watch(
          journalLessonsProvider((groupId: groupId, period: value)),
        );
        final nav = ref.watch(journalNavProvider(groupId));
        return lessons.whenData((list) {
          final targetDate = nav.targetDate;
          final lesson =
              lessonById(list, nav.lessonId) ??
              (targetDate == null ? null : lessonOnDate(list, targetDate)) ??
              lessonById(list, _shownId) ??
              pickDefaultLesson(list);
          _shownId = lesson?.id;
          return lesson;
        });
      },
    );
  }
}

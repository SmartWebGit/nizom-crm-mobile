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

/// The lesson on screen: the user's pick, else the default one. `null` data: the group has no
/// lessons (in this period, or at all).
final journalActiveLessonProvider = Provider.autoDispose
    .family<AsyncValue<JournalLesson?>, int>((ref, groupId) {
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
          final pickedId = ref.watch(journalNavProvider(groupId)).lessonId;
          return lessons.whenData((list) {
            for (final lesson in list) {
              if (lesson.id == pickedId) return lesson;
            }
            return pickDefaultLesson(list);
          });
        },
      );
    });

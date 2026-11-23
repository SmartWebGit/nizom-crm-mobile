import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';

/// What the user picked on the month bar and the lesson strip. A `null` field means "not picked":
/// the screen then opens on the default month / lesson (see `journal_navigation.dart`).
class JournalNavState {
  const JournalNavState({this.month, this.lessonId});

  final JournalMonth? month;
  final int? lessonId;
}

/// Month and lesson picked by the user, per group. Dies with the screen, so the next visit starts
/// on the default lesson again.
class JournalNavNotifier extends AutoDisposeFamilyNotifier<JournalNavState, int> {
  @override
  JournalNavState build(int groupId) => const JournalNavState();

  /// A new month has its own lessons, so the lesson pick is dropped.
  void selectMonth(JournalMonth month) => state = JournalNavState(month: month);

  void selectLesson(int lessonId) =>
      state = JournalNavState(month: state.month, lessonId: lessonId);
}

final journalNavProvider =
    NotifierProvider.autoDispose.family<JournalNavNotifier, JournalNavState, int>(
      JournalNavNotifier.new,
    );

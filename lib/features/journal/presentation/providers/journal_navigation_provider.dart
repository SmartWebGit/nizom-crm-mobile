import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_view.dart';

/// What the user picked: the view, the month on the month bar, the lesson on the strip. A `null`
/// month or lesson means "not picked": the screen then opens on the default one (see
/// `journal_navigation.dart`). The view starts on the day, which is what a mentor needs on a phone.
class JournalNavState {
  const JournalNavState({
    this.view = JournalView.day,
    this.month,
    this.lessonId,
  });

  final JournalView view;
  final JournalMonth? month;
  final int? lessonId;
}

/// View, month and lesson picked by the user, per group. Dies with the screen, so the next visit
/// starts on the default lesson again.
class JournalNavNotifier extends Notifier<JournalNavState> {
  JournalNavNotifier(this.groupId);

  final int groupId;

  @override
  JournalNavState build() => const JournalNavState();

  /// Switching the view keeps the month and the lesson, so the way back finds them as they were.
  void selectView(JournalView view) => state = JournalNavState(
    view: view,
    month: state.month,
    lessonId: state.lessonId,
  );

  /// A new month has its own lessons, so the lesson pick is dropped.
  void selectMonth(JournalMonth month) =>
      state = JournalNavState(view: state.view, month: month);

  void selectLesson(int lessonId) => state = JournalNavState(
    view: state.view,
    month: state.month,
    lessonId: lessonId,
  );

  /// A tap on a date of the table: that lesson, as a day.
  void openLesson(int lessonId) =>
      state = JournalNavState(month: state.month, lessonId: lessonId);
}

final journalNavProvider = NotifierProvider.autoDispose
    .family<JournalNavNotifier, JournalNavState, int>(JournalNavNotifier.new);

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_period.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_view.dart';

/// What the user picked: the view, the month (or the lesson block), the lesson on the strip. A `null`
/// period or lesson means "not picked": the screen then opens on the default one (see
/// `journal_navigation.dart`). The view starts on the day, which is what a mentor needs on a phone.
class JournalNavState {
  const JournalNavState({
    this.view = JournalView.day,
    this.period,
    this.lessonId,
    this.targetDate,
  });

  final JournalView view;
  final JournalPeriod? period;
  final int? lessonId;

  /// Optional initial date to focus (e.g. tapping an unmarked past lesson from Home).
  final DateTime? targetDate;
}

/// View, period and lesson picked by the user, per group. Dies with the screen, so the next visit
/// starts on the default lesson again.
class JournalNavNotifier extends Notifier<JournalNavState> {
  JournalNavNotifier(this.groupId);

  final int groupId;

  @override
  JournalNavState build() => const JournalNavState();

  /// Switching the view keeps the period and the lesson, so the way back finds them as they were.
  void selectView(JournalView view) => state = JournalNavState(
    view: view,
    period: state.period,
    lessonId: state.lessonId,
    targetDate: state.targetDate,
  );

  /// A new month or block has its own lessons, so the lesson pick is dropped.
  void selectPeriod(JournalPeriod period) =>
      state = JournalNavState(view: state.view, period: period);

  void selectLesson(int lessonId) => state = JournalNavState(
    view: state.view,
    period: state.period,
    lessonId: lessonId,
  );

  /// A tap on a date of the table: that lesson, as a day.
  void openLesson(int lessonId) =>
      state = JournalNavState(period: state.period, lessonId: lessonId);

  /// Opens the journal focused on a specific lesson and/or calendar day.
  void openTarget({int? lessonId, DateTime? date}) =>
      state = JournalNavState(lessonId: lessonId, targetDate: date);
}

final journalNavProvider = NotifierProvider.autoDispose
    .family<JournalNavNotifier, JournalNavState, int>(JournalNavNotifier.new);

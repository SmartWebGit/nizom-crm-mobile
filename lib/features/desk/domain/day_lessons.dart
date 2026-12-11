import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';

part 'day_lessons.freezed.dart';
part 'day_lessons.g.dart';

/// The day's lessons of the whole branch from `GET /api/Dashboard/today-lessons`, as staff see
/// them: the counts are over the whole day (`summary`).
@Freezed(toJson: false)
abstract class DayLessonsSummary with _$DayLessonsSummary {
  const factory DayLessonsSummary({
    @Default(0) int totalLessons,
    @Default(0) int notStartedCount,
    @Default(0) int inProgressCount,
    @Default(0) int filledCount,

    /// Past lessons with neither a topic nor homework.
    @Default(0) int missingCount,

    /// Past lessons with only one of the two.
    @Default(0) int incompleteCount,
  }) = _DayLessonsSummary;

  const DayLessonsSummary._();

  factory DayLessonsSummary.fromJson(Map<String, dynamic> json) =>
      _$DayLessonsSummaryFromJson(json);

  /// Lessons that went by without a topic or homework.
  int get gaps => missingCount + incompleteCount;
}

/// The summary and the lessons, the unfilled ones first (the server's order).
class DayLessons {
  const DayLessons({required this.summary, required this.lessons});

  final DayLessonsSummary summary;
  final List<DayLesson> lessons;
}

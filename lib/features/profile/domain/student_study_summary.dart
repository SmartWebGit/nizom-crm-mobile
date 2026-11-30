import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

part 'student_study_summary.freezed.dart';
part 'student_study_summary.g.dart';

/// How the student studies (`GET /api/Student/{id}/summary`): attendance, grades, groups.
@Freezed(toJson: false)
abstract class StudentStudySummary with _$StudentStudySummary {
  const factory StudentStudySummary({
    @Default(0) num attendanceRatePercent,
    @Default(0) int presentCount,
    @Default(0) int lateCount,
    @Default(0) int absentCount,
    @Default(0) int excusedCount,
    num? averageGrade,
    @Default(0) int scoredLessonsCount,
    @Default(0) int activeGroupsCount,
    @JsonKey(fromJson: parseDate) DateTime? studyingSince,
  }) = _StudentStudySummary;

  const StudentStudySummary._();

  factory StudentStudySummary.fromJson(Map<String, dynamic> json) =>
      _$StudentStudySummaryFromJson(json);

  int get totalLessons => presentCount + lateCount + absentCount;
}

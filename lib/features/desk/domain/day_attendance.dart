import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'day_attendance.freezed.dart';
part 'day_attendance.g.dart';

/// Who came to today's lessons that have started, from `GET /api/Dashboard/daily-group-attendance`
/// (`nizom-docs/api/dashboard.md`). The totals are over every group, not one page.
@Freezed(toJson: false)
abstract class DayAttendanceSummary with _$DayAttendanceSummary {
  const factory DayAttendanceSummary({
    @Default(0) int totalEligibleGroups,
    @Default(0) int totalStudents,

    /// Present and late together.
    @Default(0) int totalArrived,
    @Default(0) int totalLate,
    @Default(0) int totalAbsent,
  }) = _DayAttendanceSummary;

  factory DayAttendanceSummary.fromJson(Map<String, dynamic> json) =>
      _$DayAttendanceSummaryFromJson(json);
}

/// A student marked absent today in one group: the person to ring.
@Freezed(toJson: false)
abstract class AbsentStudent with _$AbsentStudent {
  const factory AbsentStudent({
    @JsonKey(defaultValue: 0) required int studentId,
    @JsonKey(defaultValue: '') required String fullName,
    @JsonKey(fromJson: nonEmptyString) String? phoneNumber,

    /// Marked lessons missed in a row, this one included.
    @Default(1) int consecutiveAbsentDays,

    /// Filled from the group the row came in, not from the student's JSON.
    @Default('') String groupName,
  }) = _AbsentStudent;

  factory AbsentStudent.fromJson(Map<String, dynamic> json) =>
      _$AbsentStudentFromJson(json);
}

/// The day's totals and everyone absent, the longest streak first.
class DayAttendance {
  const DayAttendance({required this.summary, required this.absent});

  final DayAttendanceSummary summary;
  final List<AbsentStudent> absent;

  /// Students of the started lessons nobody marked yet.
  int get unmarked =>
      (summary.totalStudents - summary.totalArrived - summary.totalAbsent)
          .clamp(0, summary.totalStudents);

  /// Reads `data` of the answer: the groups' absent lists flattened, each row with its group.
  factory DayAttendance.fromJson(Map<String, dynamic> json) {
    final absent = <AbsentStudent>[
      for (final group in json['items'] as List? ?? const [])
        if (group is Map<String, dynamic>)
          for (final row in group['absentStudents'] as List? ?? const [])
            if (row is Map<String, dynamic>)
              AbsentStudent.fromJson(row)
                  .copyWith(groupName: trimmedString(group['groupName'])),
    ]..sort((a, b) => b.consecutiveAbsentDays - a.consecutiveAbsentDays);
    final summary = jsonObject(json['summary']);
    return DayAttendance(
      summary: summary == null
          ? const DayAttendanceSummary()
          : DayAttendanceSummary.fromJson(summary),
      absent: absent,
    );
  }
}

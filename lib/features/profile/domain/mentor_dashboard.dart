import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'mentor_dashboard.freezed.dart';
part 'mentor_dashboard.g.dart';

@Freezed(toJson: false)
abstract class MentorDashboardStats with _$MentorDashboardStats {
  const factory MentorDashboardStats({
    @Default(0) int totalStudents,
    @Default(0) int activeGroups,
    @Default(0) int completedLessons,
    double? averageRating,
  }) = _MentorDashboardStats;

  factory MentorDashboardStats.fromJson(Map<String, dynamic> json) =>
      _$MentorDashboardStatsFromJson(json);
}

@Freezed(toJson: false)
abstract class MentorDashboardGroup with _$MentorDashboardGroup {
  const factory MentorDashboardGroup({
    @JsonKey(defaultValue: 0) required int groupId,
    @JsonKey(defaultValue: '') required String groupName,
    @JsonKey(defaultValue: '') required String courseName,
    @JsonKey(defaultValue: '') required String lessonDays,
    @JsonKey(defaultValue: '') required String startTime,
    @JsonKey(defaultValue: '') required String endTime,
    @JsonKey(defaultValue: 0) required int studentCount,
    @JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,
    @JsonKey(fromJson: nonEmptyString) String? classroomName,
  }) = _MentorDashboardGroup;

  factory MentorDashboardGroup.fromJson(Map<String, dynamic> json) =>
      _$MentorDashboardGroupFromJson(json);
}

@Freezed(toJson: false)
abstract class MentorDashboardLesson with _$MentorDashboardLesson {
  const factory MentorDashboardLesson({
    @JsonKey(defaultValue: 0) required int lessonId,
    @JsonKey(defaultValue: 0) required int groupId,
    @JsonKey(defaultValue: '') required String groupName,
    @JsonKey(defaultValue: 0) required int presentCount,
    @JsonKey(defaultValue: 0) required int absentCount,
    @JsonKey(fromJson: nonEmptyString) String? topic,
    @JsonKey(fromJson: parseDate) DateTime? lessonDate,
  }) = _MentorDashboardLesson;

  factory MentorDashboardLesson.fromJson(Map<String, dynamic> json) =>
      _$MentorDashboardLessonFromJson(json);
}

@Freezed(toJson: false)
abstract class MentorSalaryItem with _$MentorSalaryItem {
  const factory MentorSalaryItem({
    /// `payrollRecordId`, or `id` in older responses.
    @JsonKey(readValue: _readRecordId, defaultValue: 0)
    required int payrollRecordId,
    @JsonKey(defaultValue: 1) required int month,
    @JsonKey(defaultValue: 2026) required int year,

    /// `amount`, or `netAmount` in older responses.
    @JsonKey(readValue: _readAmount, defaultValue: 0) required num amount,
    @JsonKey(fromJson: PayrollStatus.fromValue) required PayrollStatus status,
    @JsonKey(fromJson: parseDate) DateTime? paidDate,
    @JsonKey(fromJson: nonEmptyString) String? centerName,
    @JsonKey(fromJson: nonEmptyString) String? summaryText,
  }) = _MentorSalaryItem;

  factory MentorSalaryItem.fromJson(Map<String, dynamic> json) =>
      _$MentorSalaryItemFromJson(json);
}

@Freezed(toJson: false)
abstract class MentorScheduleItem with _$MentorScheduleItem {
  const factory MentorScheduleItem({
    @JsonKey(defaultValue: 1) required int dayOfWeek,
    @JsonKey(defaultValue: '') required String startTime,
    @JsonKey(defaultValue: '') required String endTime,
    @JsonKey(defaultValue: 0) required int groupId,
    @JsonKey(defaultValue: '') required String groupName,
    @JsonKey(fromJson: nonEmptyString) String? classroomName,
  }) = _MentorScheduleItem;

  factory MentorScheduleItem.fromJson(Map<String, dynamic> json) =>
      _$MentorScheduleItemFromJson(json);
}

@Freezed(toJson: false)
abstract class MentorActivityItem with _$MentorActivityItem {
  const factory MentorActivityItem({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String title,
    @Default('') String type,
    @JsonKey(fromJson: nonEmptyString) String? description,
    @JsonKey(fromJson: parseDate) DateTime? createdAt,
    @JsonKey(fromJson: nonEmptyString) String? subjectType,
    int? subjectId,
    @JsonKey(fromJson: nonEmptyString) String? relatedEntityType,
    int? relatedEntityId,
  }) = _MentorActivityItem;

  const MentorActivityItem._();

  factory MentorActivityItem.fromJson(Map<String, dynamic> json) =>
      _$MentorActivityItemFromJson(json);

  /// Money events (`wallet_topup`, `group_charge_*`, `debt_catchup_charge`, `*_discount_*`,
  /// `zero_payment_completed`, `transaction_reversed`; `nizom-docs/api/activities.md`). They are
  /// about students' wallets, not about a mentor's work, so the mentor feed does not show them.
  bool get isMoneyEvent => _moneyTypeMarkers.any(type.contains);
}

const _moneyTypeMarkers = <String>[
  'wallet_',
  'charge',
  'debt_',
  'discount',
  'zero_payment',
  'transaction_',
];

/// `GET /api/Mentor/dashboard`
@Freezed(toJson: false)
abstract class MentorDashboard with _$MentorDashboard {
  const factory MentorDashboard({
    @JsonKey(readValue: _readObject)
    @Default(MentorDashboardStats())
    MentorDashboardStats stats,
    @JsonKey(readValue: objectList)
    @Default([])
    List<MentorDashboardGroup> groups,
    @JsonKey(readValue: objectList)
    @Default([])
    List<MentorDashboardLesson> recentLessons,
    @JsonKey(readValue: objectList)
    @Default([])
    List<MentorSalaryItem> salaryHistory,
    @Default(0) num totalPaid,
    @JsonKey(readValue: objectList)
    @Default([])
    List<MentorScheduleItem> weeklySchedule,
    @JsonKey(readValue: objectList)
    @Default([])
    List<MentorActivityItem> recentActivities,
  }) = _MentorDashboard;

  factory MentorDashboard.fromJson(Map<String, dynamic> json) =>
      _$MentorDashboardFromJson(json);
}

Object? _readRecordId(Map<dynamic, dynamic> json, String key) =>
    json['payrollRecordId'] ?? json['id'];

Object? _readAmount(Map<dynamic, dynamic> json, String key) =>
    json['amount'] ?? json['netAmount'];

/// The object at `json[key]`; `null` (the default) when it is missing or not an object.
Object? _readObject(Map<dynamic, dynamic> json, String key) =>
    jsonObject(json[key]);

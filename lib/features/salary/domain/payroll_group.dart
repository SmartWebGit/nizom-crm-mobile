import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'payroll_group.freezed.dart';
part 'payroll_group.g.dart';

/// `[ "2026-08-04T00:00:00", … ]` as calendar days, the broken ones skipped.
List<DateTime> _days(Object? value) => [
  if (value is List)
    for (final item in value) ?parseDay(item),
];

/// A student of a teacher's group and their money for the month.
@Freezed(toJson: false)
abstract class PayrollGroupStudent with _$PayrollGroupStudent {
  const factory PayrollGroupStudent({
    @JsonKey(defaultValue: 0) required int studentId,
    @JsonKey(name: 'studentName', fromJson: trimmedString) required String name,
    @JsonKey(name: 'profileImage', fromJson: fileUrl) String? imageUrl,
    @Default(0) num expectedAmount,
    @Default(0) num actualPaid,

    /// What is still owed for the month.
    @Default(0) num balance,
    @JsonKey(fromJson: PaymentStatus.fromValue) PaymentStatus? paymentStatus,

    /// `false`: left the group.
    @Default(true) bool isActive,
  }) = _PayrollGroupStudent;

  const PayrollGroupStudent._();

  factory PayrollGroupStudent.fromJson(Map<String, dynamic> json) =>
      _$PayrollGroupStudentFromJson(json);

  bool get hasPaid => paymentStatus == PaymentStatus.paid;
}

/// A teacher's group in the month (`groups` of the card): what its students paid, and how many of
/// its lessons the teacher held. The percent and the pay per group come from these.
@Freezed(toJson: false)
abstract class PayrollGroup with _$PayrollGroup {
  const factory PayrollGroup({
    @JsonKey(name: 'groupId', defaultValue: 0) required int id,
    @JsonKey(name: 'groupName', fromJson: trimmedString) required String name,
    @JsonKey(fromJson: nonEmptyString) String? courseName,
    @JsonKey(fromJson: nonEmptyString) String? lessonTime,
    @Default(false) bool isCluster,
    @Default(0) num actualCollected,
    @Default(0) num expectedAmount,

    /// 0–100.
    @Default(0) num collectionPercentage,
    @Default(0) num calculatedHours,
    @Default(0) int lessonsTaughtByMentor,
    @Default(0) int totalLessonsInGroup,
    @JsonKey(fromJson: _days) @Default(<DateTime>[]) List<DateTime> lessonDates,

    /// Past lessons nobody marked as held: nothing is paid for them.
    @Default(0) int unconfirmedLessonCount,
    @JsonKey(fromJson: _days)
    @Default(<DateTime>[])
    List<DateTime> unconfirmedLessonDates,
    @JsonKey(readValue: objectList)
    @Default(<PayrollGroupStudent>[])
    List<PayrollGroupStudent> students,
  }) = _PayrollGroup;

  const PayrollGroup._();

  factory PayrollGroup.fromJson(Map<String, dynamic> json) =>
      _$PayrollGroupFromJson(json);

  int get paidStudentCount =>
      students.where((student) => student.hasPaid).length;
}

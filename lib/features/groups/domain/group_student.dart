import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/payment_state.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_billing.dart';

part 'group_student.freezed.dart';
part 'group_student.g.dart';

/// A student in the group, from `GET /api/StudentGroup/group/{groupId}` (`data[]` is a
/// membership: `{ id, groupId, student: { id, fullName, imagePath, joinedDate, ... }, isLeft,
/// joinDate, ... }`, as `StudentGroup` in the web's `types/studentGroup.ts`). Only the fields the
/// group screen shows.
@Freezed(toJson: false)
abstract class GroupStudent with _$GroupStudent {
  const factory GroupStudent({
    /// Matches `studentId` of the journal; never shown.
    @JsonKey(readValue: _readStudentField, defaultValue: 0)
    required int studentId,
    @JsonKey(readValue: _readStudentField, defaultValue: '')
    required String fullName,
    @JsonKey(readValue: _readStudentField, fromJson: fileUrl) String? imageUrl,

    /// The day the student joined this group.
    @JsonKey(readValue: _readJoinDate, fromJson: parseDate) DateTime? joinDate,
    @Default(false) bool isLeft,

    /// The student's discount in this group (`student.discount`), so much off each month; `null`
    /// without one, or for those who do not see money.
    @JsonKey(readValue: _readDiscountField, fromJson: looseInt) int? discountId,
    @JsonKey(readValue: _readDiscountField, fromJson: looseNum)
    num? discountAmount,

    /// Only a cluster subgroup says it (`student.paymentState`); `null` in a course group and for
    /// those who do not see money.
    @JsonKey(readValue: _readStudentField, fromJson: PaymentState.fromValue)
    PaymentState? paymentState,
    @JsonKey(readValue: _readStudentField, fromJson: parseDate)
    DateTime? upcomingDueDate,
    @JsonKey(readValue: _readStudentField, fromJson: looseNum)
    num? upcomingAmount,

    /// What the student pays for now and owes; `null` for those who do not see money.
    @JsonKey(readValue: _readStudentField, fromJson: _parseBilling)
    StudentBilling? billing,
  }) = _GroupStudent;

  factory GroupStudent.fromJson(Map<String, dynamic> json) =>
      _$GroupStudentFromJson(json);
}

/// A student who left the group, from `GET /api/StudentGroup/group/{groupId}/left-students`
/// (`data[]`: `{ studentId, fullName, imagePath, leftReason, leftDate, ... }`, `LeftStudent` on
/// the web). `leftReason` comes only to those who may see it.
@Freezed(toJson: false)
abstract class LeftGroupStudent with _$LeftGroupStudent {
  const factory LeftGroupStudent({
    @JsonKey(defaultValue: 0) required int studentId,
    @JsonKey(defaultValue: '') required String fullName,
    @JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,
    @JsonKey(fromJson: parseDate) DateTime? leftDate,
    @JsonKey(fromJson: nonEmptyString) String? leftReason,
  }) = _LeftGroupStudent;

  factory LeftGroupStudent.fromJson(Map<String, dynamic> json) =>
      _$LeftGroupStudentFromJson(json);
}

/// The membership nests the person: `student.id`, `student.fullName`, `student.imagePath`.
Object? _readStudentField(Map<dynamic, dynamic> json, String key) {
  final student = jsonObject(json['student']);
  return switch (key) {
    'studentId' => student?['id'],
    'imageUrl' => student?['imagePath'],
    _ => student?[key],
  };
}

StudentBilling? _parseBilling(Object? value) {
  final json = jsonObject(value);
  return json == null ? null : StudentBilling.fromJson(json);
}

Object? _readDiscountField(Map<dynamic, dynamic> json, String key) {
  final discount = jsonObject(jsonObject(json['student'])?['discount']);
  return discount?[key == 'discountId' ? 'id' : 'discountAmount'];
}

/// The membership's own `joinDate`, else the student's `joinedDate`.
Object? _readJoinDate(Map<dynamic, dynamic> json, String key) =>
    json['joinDate'] ?? jsonObject(json['student'])?['joinedDate'];

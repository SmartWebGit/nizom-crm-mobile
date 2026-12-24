import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'staff_birthday.freezed.dart';
part 'staff_birthday.g.dart';

/// A colleague whose birthday is in the coming seven days, today included (`GET
/// /api/User/upcoming-birthdays`, `nizom-docs/api/users-employees.md`): staff and teachers, no
/// students.
@Freezed(toJson: false)
abstract class StaffBirthday with _$StaffBirthday {
  const factory StaffBirthday({
    @JsonKey(defaultValue: 0) required int userId,
    @JsonKey(defaultValue: '') required String fullName,
    @JsonKey(fromJson: parseBirthday) DateTime? dateOfBirth,
    @JsonKey(fromJson: _readRole) Role? role,
    @JsonKey(fromJson: nonEmptyString) String? phoneNumber,
    @JsonKey(name: 'image', fromJson: fileUrl) String? imageUrl,
  }) = _StaffBirthday;

  const StaffBirthday._();

  factory StaffBirthday.fromJson(Map<String, dynamic> json) =>
      _$StaffBirthdayFromJson(json);

  /// The day of the birthday from [today] on; the 29th of February is the 28th in a common year,
  /// as the server counts.
  DateTime? nextOn(DateTime today) {
    final birth = dateOfBirth;
    if (birth == null) return null;
    DateTime inYear(int year) => DateTime(
      year,
      birth.month,
      math.min(birth.day, DateTime(year, birth.month + 1, 0).day),
    );
    final day = DateTime(today.year, today.month, today.day);
    final thisYear = inYear(day.year);
    return thisYear.isBefore(day) ? inYear(day.year + 1) : thisYear;
  }
}

Role? _readRole(Object? value) => Role.fromClaim(nonEmptyString(value));

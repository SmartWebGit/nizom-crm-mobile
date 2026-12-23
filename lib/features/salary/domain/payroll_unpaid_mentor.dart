import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'payroll_unpaid_mentor.freezed.dart';
part 'payroll_unpaid_mentor.g.dart';

List<String> _readGroups(Object? value) => [
  if (value is List)
    for (final item in value)
      if (item case {'groupName': final String name} when name.isNotEmpty)
        switch (looseInt(item['lessonCount'])) {
          final count? when count > 0 => '$name ($count)',
          _ => name,
        },
];

/// A teacher who had lessons in the center's groups without a contract that day, so no pay is
/// counted for them (`mentorsWithoutContract`, `nizom-docs/api/payroll-month-close.md`).
@Freezed(toJson: false)
abstract class PayrollUnpaidMentor with _$PayrollUnpaidMentor {
  const factory PayrollUnpaidMentor({
    @JsonKey(defaultValue: 0) required int mentorId,
    @JsonKey(fromJson: trimmedString) required String fullName,
    @Default(0) int lessonCount,
    @Default(0) int heldLessonCount,

    /// The first and the last of those lessons: a contract has to begin by the first one.
    @JsonKey(fromJson: parseDay) DateTime? firstDate,
    @JsonKey(fromJson: parseDay) DateTime? lastDate,

    /// Each group with the number of those lessons: "IELTS-2 (3)".
    @JsonKey(fromJson: _readGroups) @Default(<String>[]) List<String> groups,
  }) = _PayrollUnpaidMentor;

  factory PayrollUnpaidMentor.fromJson(Map<String, dynamic> json) =>
      _$PayrollUnpaidMentorFromJson(json);
}

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'payroll_substitution.freezed.dart';
part 'payroll_substitution.g.dart';

/// A lesson of the month held by another teacher than the scheduled one (`substitutions` of the
/// card, `nizom-docs/api/salary.md` §9.6). The pay already goes to who held it; the list explains
/// "taught 7 of 8".
@Freezed(toJson: false)
abstract class PayrollSubstitution with _$PayrollSubstitution {
  const factory PayrollSubstitution({
    @JsonKey(fromJson: parseDay) DateTime? date,
    @JsonKey(fromJson: trimmedString) required String groupName,

    /// 0: the record's teacher was replaced; 1: they stood in for the other one.
    @JsonKey(name: 'direction', fromJson: _isCover) required bool coversOther,
    @JsonKey(fromJson: trimmedString) required String otherMentorName,

    /// Only a held lesson is paid.
    @Default(true) bool isHeld,
    @Default(false) bool isUnplanned,
  }) = _PayrollSubstitution;

  factory PayrollSubstitution.fromJson(Map<String, dynamic> json) =>
      _$PayrollSubstitutionFromJson(json);
}

bool _isCover(Object? value) => value == 1;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'debt_write_off.freezed.dart';
part 'debt_write_off.g.dart';

/// One forgiven month of a student (`GET /api/DebtWriteOffs`, `nizom-docs/api/debt-write-offs.md`):
/// whose, of which group and month, how much, why and by whom. Not money: no wallet or till moved.
@Freezed(toJson: false)
abstract class DebtWriteOff with _$DebtWriteOff {
  const factory DebtWriteOff({
    @JsonKey(defaultValue: 0) required int id,
    int? studentId,
    @JsonKey(defaultValue: '') required String studentName,

    /// A course group or a cluster group (cohort): one of the two.
    int? groupId,
    int? clusterGroupId,
    @JsonKey(fromJson: nonEmptyString) String? groupName,
    int? month,
    int? year,
    @Default(0) num amount,

    /// The sum before a transfer rounded it to whole somoni; `null` — it was not rounded.
    num? exactAmount,
    @JsonKey(defaultValue: '') required String reason,
    @JsonKey(fromJson: parseDate) DateTime? writtenOffAt,
    @JsonKey(fromJson: nonEmptyString) String? performedByName,
  }) = _DebtWriteOff;

  factory DebtWriteOff.fromJson(Map<String, dynamic> json) =>
      _$DebtWriteOffFromJson(json);

  /// The reason the server takes: 5 to 500 characters, edges trimmed.
  static const int minReasonLength = 5;
  static const int maxReasonLength = 500;
}

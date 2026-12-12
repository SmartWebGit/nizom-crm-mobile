import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'activation_preview.freezed.dart';
part 'activation_preview.g.dart';

/// What to ask before a group is activated (`GET /api/GroupActivation/activation-preview/{id}`,
/// `group-activation.md` §8.1). Amounts are at the course price, before the students' discounts.
@Freezed(toJson: false)
abstract class ActivationPreview with _$ActivationPreview {
  const factory ActivationPreview({
    /// Payments count from a day before today: ask how the first period is paid.
    @JsonKey(defaultValue: false) required bool choiceRequired,
    @JsonKey(defaultValue: 0) required int studentCount,
    @JsonKey(fromJson: parseDate) DateTime? billingStartDate,
    @JsonKey(fromJson: parseDate) DateTime? activationDate,
    num? fullPrice,
    @JsonKey(fromJson: parseDate) DateTime? lessonsPeriodStart,

    /// The day the next period starts: the first one runs to the day before.
    @JsonKey(fromJson: parseDate) DateTime? lessonsPeriodEnd,
    @JsonKey(fromJson: looseInt) int? lessonsLeft,
    @JsonKey(fromJson: looseInt) int? lessonsTotal,
    num? lessonsAmount,

    /// Not `null`: the activation would be refused with this text (the billing start is too old).
    @JsonKey(fromJson: nonEmptyString) String? activationError,
  }) = _ActivationPreview;

  factory ActivationPreview.fromJson(Map<String, dynamic> json) =>
      _$ActivationPreviewFromJson(json);
}

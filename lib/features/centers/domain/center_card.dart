import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'center_card.freezed.dart';
part 'center_card.g.dart';

/// A branch's own settings (`GET /api/Center/by-id`): only what the app reads of its card.
@Freezed(toJson: false)
abstract class CenterCard with _$CenterCard {
  const factory CenterCard({
    @JsonKey(defaultValue: 0) required int id,

    /// `ru`, `tg` or `en`: SMS and letters to students, printed receipts.
    @JsonKey(fromJson: nonEmptyString) String? language,
  }) = _CenterCard;

  factory CenterCard.fromJson(Map<String, dynamic> json) =>
      _$CenterCardFromJson(json);
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'center_option.freezed.dart';
part 'center_option.g.dart';

/// Lightweight center entry for the SuperAdmin center picker (`GET /api/Center/simple-paginated`).
@Freezed(toJson: false)
abstract class CenterOption with _$CenterOption {
  const factory CenterOption({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String name,
  }) = _CenterOption;

  factory CenterOption.fromJson(Map<String, dynamic> json) =>
      _$CenterOptionFromJson(json);
}

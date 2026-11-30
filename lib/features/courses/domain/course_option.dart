import 'package:freezed_annotation/freezed_annotation.dart';

part 'course_option.freezed.dart';
part 'course_option.g.dart';

/// A course as `GET /api/Course/simple` returns it: just enough to fill a picker.
@Freezed(toJson: false)
abstract class CourseOption with _$CourseOption {
  const factory CourseOption({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(name: 'courseName', defaultValue: '') required String name,
  }) = _CourseOption;

  factory CourseOption.fromJson(Map<String, dynamic> json) =>
      _$CourseOptionFromJson(json);
}

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_study_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudentStudySummary {

 num get attendanceRatePercent; int get presentCount; int get lateCount; int get absentCount; int get excusedCount; num? get averageGrade; int get scoredLessonsCount; int get activeGroupsCount;@JsonKey(fromJson: parseDate) DateTime? get studyingSince;
/// Create a copy of StudentStudySummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentStudySummaryCopyWith<StudentStudySummary> get copyWith => _$StudentStudySummaryCopyWithImpl<StudentStudySummary>(this as StudentStudySummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudentStudySummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentStudySummary&&(identical(other.attendanceRatePercent, _this.attendanceRatePercent) || other.attendanceRatePercent == _this.attendanceRatePercent)&&(identical(other.presentCount, _this.presentCount) || other.presentCount == _this.presentCount)&&(identical(other.lateCount, _this.lateCount) || other.lateCount == _this.lateCount)&&(identical(other.absentCount, _this.absentCount) || other.absentCount == _this.absentCount)&&(identical(other.excusedCount, _this.excusedCount) || other.excusedCount == _this.excusedCount)&&(identical(other.averageGrade, _this.averageGrade) || other.averageGrade == _this.averageGrade)&&(identical(other.scoredLessonsCount, _this.scoredLessonsCount) || other.scoredLessonsCount == _this.scoredLessonsCount)&&(identical(other.activeGroupsCount, _this.activeGroupsCount) || other.activeGroupsCount == _this.activeGroupsCount)&&(identical(other.studyingSince, _this.studyingSince) || other.studyingSince == _this.studyingSince));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudentStudySummary;
  return Object.hash(runtimeType,_this.attendanceRatePercent,_this.presentCount,_this.lateCount,_this.absentCount,_this.excusedCount,_this.averageGrade,_this.scoredLessonsCount,_this.activeGroupsCount,_this.studyingSince);
}

@override
String toString() {
  final _this = this as StudentStudySummary;
  return 'StudentStudySummary(attendanceRatePercent: ${_this.attendanceRatePercent}, presentCount: ${_this.presentCount}, lateCount: ${_this.lateCount}, absentCount: ${_this.absentCount}, excusedCount: ${_this.excusedCount}, averageGrade: ${_this.averageGrade}, scoredLessonsCount: ${_this.scoredLessonsCount}, activeGroupsCount: ${_this.activeGroupsCount}, studyingSince: ${_this.studyingSince})';
}


}

/// @nodoc
abstract mixin class $StudentStudySummaryCopyWith<$Res>  {
  factory $StudentStudySummaryCopyWith(StudentStudySummary value, $Res Function(StudentStudySummary) _then) = _$StudentStudySummaryCopyWithImpl;
@useResult
$Res call({
 num attendanceRatePercent, int presentCount, int lateCount, int absentCount, int excusedCount, num? averageGrade, int scoredLessonsCount, int activeGroupsCount,@JsonKey(fromJson: parseDate) DateTime? studyingSince
});




}
/// @nodoc
class _$StudentStudySummaryCopyWithImpl<$Res>
    implements $StudentStudySummaryCopyWith<$Res> {
  _$StudentStudySummaryCopyWithImpl(this._self, this._then);

  final StudentStudySummary _self;
  final $Res Function(StudentStudySummary) _then;

/// Create a copy of StudentStudySummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? attendanceRatePercent = null,Object? presentCount = null,Object? lateCount = null,Object? absentCount = null,Object? excusedCount = null,Object? averageGrade = freezed,Object? scoredLessonsCount = null,Object? activeGroupsCount = null,Object? studyingSince = freezed,}) {
  return _then(StudentStudySummary(
attendanceRatePercent: null == attendanceRatePercent ? _self.attendanceRatePercent : attendanceRatePercent // ignore: cast_nullable_to_non_nullable
as num,presentCount: null == presentCount ? _self.presentCount : presentCount // ignore: cast_nullable_to_non_nullable
as int,lateCount: null == lateCount ? _self.lateCount : lateCount // ignore: cast_nullable_to_non_nullable
as int,absentCount: null == absentCount ? _self.absentCount : absentCount // ignore: cast_nullable_to_non_nullable
as int,excusedCount: null == excusedCount ? _self.excusedCount : excusedCount // ignore: cast_nullable_to_non_nullable
as int,averageGrade: freezed == averageGrade ? _self.averageGrade : averageGrade // ignore: cast_nullable_to_non_nullable
as num?,scoredLessonsCount: null == scoredLessonsCount ? _self.scoredLessonsCount : scoredLessonsCount // ignore: cast_nullable_to_non_nullable
as int,activeGroupsCount: null == activeGroupsCount ? _self.activeGroupsCount : activeGroupsCount // ignore: cast_nullable_to_non_nullable
as int,studyingSince: freezed == studyingSince ? _self.studyingSince : studyingSince // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentStudySummary].
extension StudentStudySummaryPatterns on StudentStudySummary {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentStudySummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentStudySummary() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentStudySummary value)  $default,){
final _that = this;
switch (_that) {
case _StudentStudySummary():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentStudySummary value)?  $default,){
final _that = this;
switch (_that) {
case _StudentStudySummary() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( num attendanceRatePercent,  int presentCount,  int lateCount,  int absentCount,  int excusedCount,  num? averageGrade,  int scoredLessonsCount,  int activeGroupsCount, @JsonKey(fromJson: parseDate)  DateTime? studyingSince)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentStudySummary() when $default != null:
return $default(_that.attendanceRatePercent,_that.presentCount,_that.lateCount,_that.absentCount,_that.excusedCount,_that.averageGrade,_that.scoredLessonsCount,_that.activeGroupsCount,_that.studyingSince);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( num attendanceRatePercent,  int presentCount,  int lateCount,  int absentCount,  int excusedCount,  num? averageGrade,  int scoredLessonsCount,  int activeGroupsCount, @JsonKey(fromJson: parseDate)  DateTime? studyingSince)  $default,) {final _that = this;
switch (_that) {
case _StudentStudySummary():
return $default(_that.attendanceRatePercent,_that.presentCount,_that.lateCount,_that.absentCount,_that.excusedCount,_that.averageGrade,_that.scoredLessonsCount,_that.activeGroupsCount,_that.studyingSince);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( num attendanceRatePercent,  int presentCount,  int lateCount,  int absentCount,  int excusedCount,  num? averageGrade,  int scoredLessonsCount,  int activeGroupsCount, @JsonKey(fromJson: parseDate)  DateTime? studyingSince)?  $default,) {final _that = this;
switch (_that) {
case _StudentStudySummary() when $default != null:
return $default(_that.attendanceRatePercent,_that.presentCount,_that.lateCount,_that.absentCount,_that.excusedCount,_that.averageGrade,_that.scoredLessonsCount,_that.activeGroupsCount,_that.studyingSince);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StudentStudySummary extends StudentStudySummary {
  const _StudentStudySummary({this.attendanceRatePercent = 0, this.presentCount = 0, this.lateCount = 0, this.absentCount = 0, this.excusedCount = 0, this.averageGrade, this.scoredLessonsCount = 0, this.activeGroupsCount = 0, @JsonKey(fromJson: parseDate) this.studyingSince}): super._();
  factory _StudentStudySummary.fromJson(Map<String, dynamic> json) => _$StudentStudySummaryFromJson(json);

@override@JsonKey() final  num attendanceRatePercent;
@override@JsonKey() final  int presentCount;
@override@JsonKey() final  int lateCount;
@override@JsonKey() final  int absentCount;
@override@JsonKey() final  int excusedCount;
@override final  num? averageGrade;
@override@JsonKey() final  int scoredLessonsCount;
@override@JsonKey() final  int activeGroupsCount;
@override@JsonKey(fromJson: parseDate) final  DateTime? studyingSince;

/// Create a copy of StudentStudySummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentStudySummaryCopyWith<_StudentStudySummary> get copyWith => __$StudentStudySummaryCopyWithImpl<_StudentStudySummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentStudySummary&&(identical(other.attendanceRatePercent, attendanceRatePercent) || other.attendanceRatePercent == attendanceRatePercent)&&(identical(other.presentCount, presentCount) || other.presentCount == presentCount)&&(identical(other.lateCount, lateCount) || other.lateCount == lateCount)&&(identical(other.absentCount, absentCount) || other.absentCount == absentCount)&&(identical(other.excusedCount, excusedCount) || other.excusedCount == excusedCount)&&(identical(other.averageGrade, averageGrade) || other.averageGrade == averageGrade)&&(identical(other.scoredLessonsCount, scoredLessonsCount) || other.scoredLessonsCount == scoredLessonsCount)&&(identical(other.activeGroupsCount, activeGroupsCount) || other.activeGroupsCount == activeGroupsCount)&&(identical(other.studyingSince, studyingSince) || other.studyingSince == studyingSince));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,attendanceRatePercent,presentCount,lateCount,absentCount,excusedCount,averageGrade,scoredLessonsCount,activeGroupsCount,studyingSince);
}

@override
String toString() {
    return 'StudentStudySummary(attendanceRatePercent: $attendanceRatePercent, presentCount: $presentCount, lateCount: $lateCount, absentCount: $absentCount, excusedCount: $excusedCount, averageGrade: $averageGrade, scoredLessonsCount: $scoredLessonsCount, activeGroupsCount: $activeGroupsCount, studyingSince: $studyingSince)';
}


}

/// @nodoc
abstract mixin class _$StudentStudySummaryCopyWith<$Res> implements $StudentStudySummaryCopyWith<$Res> {
  factory _$StudentStudySummaryCopyWith(_StudentStudySummary value, $Res Function(_StudentStudySummary) _then) = __$StudentStudySummaryCopyWithImpl;
@override @useResult
$Res call({
 num attendanceRatePercent, int presentCount, int lateCount, int absentCount, int excusedCount, num? averageGrade, int scoredLessonsCount, int activeGroupsCount,@JsonKey(fromJson: parseDate) DateTime? studyingSince
});




}
/// @nodoc
class __$StudentStudySummaryCopyWithImpl<$Res>
    implements _$StudentStudySummaryCopyWith<$Res> {
  __$StudentStudySummaryCopyWithImpl(this._self, this._then);

  final _StudentStudySummary _self;
  final $Res Function(_StudentStudySummary) _then;

/// Create a copy of StudentStudySummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? attendanceRatePercent = null,Object? presentCount = null,Object? lateCount = null,Object? absentCount = null,Object? excusedCount = null,Object? averageGrade = freezed,Object? scoredLessonsCount = null,Object? activeGroupsCount = null,Object? studyingSince = freezed,}) {
  return _then(_StudentStudySummary(
attendanceRatePercent: null == attendanceRatePercent ? _self.attendanceRatePercent : attendanceRatePercent // ignore: cast_nullable_to_non_nullable
as num,presentCount: null == presentCount ? _self.presentCount : presentCount // ignore: cast_nullable_to_non_nullable
as int,lateCount: null == lateCount ? _self.lateCount : lateCount // ignore: cast_nullable_to_non_nullable
as int,absentCount: null == absentCount ? _self.absentCount : absentCount // ignore: cast_nullable_to_non_nullable
as int,excusedCount: null == excusedCount ? _self.excusedCount : excusedCount // ignore: cast_nullable_to_non_nullable
as int,averageGrade: freezed == averageGrade ? _self.averageGrade : averageGrade // ignore: cast_nullable_to_non_nullable
as num?,scoredLessonsCount: null == scoredLessonsCount ? _self.scoredLessonsCount : scoredLessonsCount // ignore: cast_nullable_to_non_nullable
as int,activeGroupsCount: null == activeGroupsCount ? _self.activeGroupsCount : activeGroupsCount // ignore: cast_nullable_to_non_nullable
as int,studyingSince: freezed == studyingSince ? _self.studyingSince : studyingSince // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

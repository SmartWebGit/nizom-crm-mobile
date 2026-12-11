// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_lessons.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DayLessonsSummary {

 int get totalLessons; int get notStartedCount; int get inProgressCount; int get filledCount;/// Past lessons with neither a topic nor homework.
 int get missingCount;/// Past lessons with only one of the two.
 int get incompleteCount;
/// Create a copy of DayLessonsSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayLessonsSummaryCopyWith<DayLessonsSummary> get copyWith => _$DayLessonsSummaryCopyWithImpl<DayLessonsSummary>(this as DayLessonsSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DayLessonsSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayLessonsSummary&&(identical(other.totalLessons, _this.totalLessons) || other.totalLessons == _this.totalLessons)&&(identical(other.notStartedCount, _this.notStartedCount) || other.notStartedCount == _this.notStartedCount)&&(identical(other.inProgressCount, _this.inProgressCount) || other.inProgressCount == _this.inProgressCount)&&(identical(other.filledCount, _this.filledCount) || other.filledCount == _this.filledCount)&&(identical(other.missingCount, _this.missingCount) || other.missingCount == _this.missingCount)&&(identical(other.incompleteCount, _this.incompleteCount) || other.incompleteCount == _this.incompleteCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DayLessonsSummary;
  return Object.hash(runtimeType,_this.totalLessons,_this.notStartedCount,_this.inProgressCount,_this.filledCount,_this.missingCount,_this.incompleteCount);
}

@override
String toString() {
  final _this = this as DayLessonsSummary;
  return 'DayLessonsSummary(totalLessons: ${_this.totalLessons}, notStartedCount: ${_this.notStartedCount}, inProgressCount: ${_this.inProgressCount}, filledCount: ${_this.filledCount}, missingCount: ${_this.missingCount}, incompleteCount: ${_this.incompleteCount})';
}


}

/// @nodoc
abstract mixin class $DayLessonsSummaryCopyWith<$Res>  {
  factory $DayLessonsSummaryCopyWith(DayLessonsSummary value, $Res Function(DayLessonsSummary) _then) = _$DayLessonsSummaryCopyWithImpl;
@useResult
$Res call({
 int totalLessons, int notStartedCount, int inProgressCount, int filledCount, int missingCount, int incompleteCount
});




}
/// @nodoc
class _$DayLessonsSummaryCopyWithImpl<$Res>
    implements $DayLessonsSummaryCopyWith<$Res> {
  _$DayLessonsSummaryCopyWithImpl(this._self, this._then);

  final DayLessonsSummary _self;
  final $Res Function(DayLessonsSummary) _then;

/// Create a copy of DayLessonsSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalLessons = null,Object? notStartedCount = null,Object? inProgressCount = null,Object? filledCount = null,Object? missingCount = null,Object? incompleteCount = null,}) {
  return _then(DayLessonsSummary(
totalLessons: null == totalLessons ? _self.totalLessons : totalLessons // ignore: cast_nullable_to_non_nullable
as int,notStartedCount: null == notStartedCount ? _self.notStartedCount : notStartedCount // ignore: cast_nullable_to_non_nullable
as int,inProgressCount: null == inProgressCount ? _self.inProgressCount : inProgressCount // ignore: cast_nullable_to_non_nullable
as int,filledCount: null == filledCount ? _self.filledCount : filledCount // ignore: cast_nullable_to_non_nullable
as int,missingCount: null == missingCount ? _self.missingCount : missingCount // ignore: cast_nullable_to_non_nullable
as int,incompleteCount: null == incompleteCount ? _self.incompleteCount : incompleteCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DayLessonsSummary].
extension DayLessonsSummaryPatterns on DayLessonsSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayLessonsSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayLessonsSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayLessonsSummary value)  $default,){
final _that = this;
switch (_that) {
case _DayLessonsSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayLessonsSummary value)?  $default,){
final _that = this;
switch (_that) {
case _DayLessonsSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalLessons,  int notStartedCount,  int inProgressCount,  int filledCount,  int missingCount,  int incompleteCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayLessonsSummary() when $default != null:
return $default(_that.totalLessons,_that.notStartedCount,_that.inProgressCount,_that.filledCount,_that.missingCount,_that.incompleteCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalLessons,  int notStartedCount,  int inProgressCount,  int filledCount,  int missingCount,  int incompleteCount)  $default,) {final _that = this;
switch (_that) {
case _DayLessonsSummary():
return $default(_that.totalLessons,_that.notStartedCount,_that.inProgressCount,_that.filledCount,_that.missingCount,_that.incompleteCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalLessons,  int notStartedCount,  int inProgressCount,  int filledCount,  int missingCount,  int incompleteCount)?  $default,) {final _that = this;
switch (_that) {
case _DayLessonsSummary() when $default != null:
return $default(_that.totalLessons,_that.notStartedCount,_that.inProgressCount,_that.filledCount,_that.missingCount,_that.incompleteCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _DayLessonsSummary extends DayLessonsSummary {
  const _DayLessonsSummary({this.totalLessons = 0, this.notStartedCount = 0, this.inProgressCount = 0, this.filledCount = 0, this.missingCount = 0, this.incompleteCount = 0}): super._();
  factory _DayLessonsSummary.fromJson(Map<String, dynamic> json) => _$DayLessonsSummaryFromJson(json);

@override@JsonKey() final  int totalLessons;
@override@JsonKey() final  int notStartedCount;
@override@JsonKey() final  int inProgressCount;
@override@JsonKey() final  int filledCount;
/// Past lessons with neither a topic nor homework.
@override@JsonKey() final  int missingCount;
/// Past lessons with only one of the two.
@override@JsonKey() final  int incompleteCount;

/// Create a copy of DayLessonsSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayLessonsSummaryCopyWith<_DayLessonsSummary> get copyWith => __$DayLessonsSummaryCopyWithImpl<_DayLessonsSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayLessonsSummary&&(identical(other.totalLessons, totalLessons) || other.totalLessons == totalLessons)&&(identical(other.notStartedCount, notStartedCount) || other.notStartedCount == notStartedCount)&&(identical(other.inProgressCount, inProgressCount) || other.inProgressCount == inProgressCount)&&(identical(other.filledCount, filledCount) || other.filledCount == filledCount)&&(identical(other.missingCount, missingCount) || other.missingCount == missingCount)&&(identical(other.incompleteCount, incompleteCount) || other.incompleteCount == incompleteCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,totalLessons,notStartedCount,inProgressCount,filledCount,missingCount,incompleteCount);
}

@override
String toString() {
    return 'DayLessonsSummary(totalLessons: $totalLessons, notStartedCount: $notStartedCount, inProgressCount: $inProgressCount, filledCount: $filledCount, missingCount: $missingCount, incompleteCount: $incompleteCount)';
}


}

/// @nodoc
abstract mixin class _$DayLessonsSummaryCopyWith<$Res> implements $DayLessonsSummaryCopyWith<$Res> {
  factory _$DayLessonsSummaryCopyWith(_DayLessonsSummary value, $Res Function(_DayLessonsSummary) _then) = __$DayLessonsSummaryCopyWithImpl;
@override @useResult
$Res call({
 int totalLessons, int notStartedCount, int inProgressCount, int filledCount, int missingCount, int incompleteCount
});




}
/// @nodoc
class __$DayLessonsSummaryCopyWithImpl<$Res>
    implements _$DayLessonsSummaryCopyWith<$Res> {
  __$DayLessonsSummaryCopyWithImpl(this._self, this._then);

  final _DayLessonsSummary _self;
  final $Res Function(_DayLessonsSummary) _then;

/// Create a copy of DayLessonsSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalLessons = null,Object? notStartedCount = null,Object? inProgressCount = null,Object? filledCount = null,Object? missingCount = null,Object? incompleteCount = null,}) {
  return _then(_DayLessonsSummary(
totalLessons: null == totalLessons ? _self.totalLessons : totalLessons // ignore: cast_nullable_to_non_nullable
as int,notStartedCount: null == notStartedCount ? _self.notStartedCount : notStartedCount // ignore: cast_nullable_to_non_nullable
as int,inProgressCount: null == inProgressCount ? _self.inProgressCount : inProgressCount // ignore: cast_nullable_to_non_nullable
as int,filledCount: null == filledCount ? _self.filledCount : filledCount // ignore: cast_nullable_to_non_nullable
as int,missingCount: null == missingCount ? _self.missingCount : missingCount // ignore: cast_nullable_to_non_nullable
as int,incompleteCount: null == incompleteCount ? _self.incompleteCount : incompleteCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

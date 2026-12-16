// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mentor_day_lessons.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DayLesson {

@JsonKey(defaultValue: 0) int get lessonId;@JsonKey(defaultValue: 0) int get groupId;@JsonKey(defaultValue: '') String get groupName;/// Who gives this lesson (is paid for it).
 int? get mentorId;@JsonKey(fromJson: nonEmptyString) String? get mentorName;/// The teacher by the schedule (since 2026-12-06). Another than [mentorId]: a substitution.
 int? get scheduledMentorId;@JsonKey(fromJson: nonEmptyString) String? get scheduledMentorName;/// An extra lesson outside the schedule (`POST /Journal/{groupId}/lesson`).
 bool get isUnplanned;@JsonKey(fromJson: nonEmptyString) String? get classroomName;@JsonKey(fromJson: parseDate) DateTime? get lessonDate;/// `HH:mm:ss`, from the group's schedule.
@JsonKey(defaultValue: '') String get startTime;@JsonKey(defaultValue: '') String get endTime;/// Marked as held, by attendance or by hand (since 2026-12-07): it counts for the salary.
 bool get isHeld;/// Topic and homework filled or not; staff see it on their home.
@JsonKey(fromJson: DayLessonStatus.fromValue) DayLessonStatus? get status;
/// Create a copy of DayLesson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayLessonCopyWith<DayLesson> get copyWith => _$DayLessonCopyWithImpl<DayLesson>(this as DayLesson, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DayLesson;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayLesson&&(identical(other.lessonId, _this.lessonId) || other.lessonId == _this.lessonId)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.mentorId, _this.mentorId) || other.mentorId == _this.mentorId)&&(identical(other.mentorName, _this.mentorName) || other.mentorName == _this.mentorName)&&(identical(other.scheduledMentorId, _this.scheduledMentorId) || other.scheduledMentorId == _this.scheduledMentorId)&&(identical(other.scheduledMentorName, _this.scheduledMentorName) || other.scheduledMentorName == _this.scheduledMentorName)&&(identical(other.isUnplanned, _this.isUnplanned) || other.isUnplanned == _this.isUnplanned)&&(identical(other.classroomName, _this.classroomName) || other.classroomName == _this.classroomName)&&(identical(other.lessonDate, _this.lessonDate) || other.lessonDate == _this.lessonDate)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.isHeld, _this.isHeld) || other.isHeld == _this.isHeld)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DayLesson;
  return Object.hash(runtimeType,_this.lessonId,_this.groupId,_this.groupName,_this.mentorId,_this.mentorName,_this.scheduledMentorId,_this.scheduledMentorName,_this.isUnplanned,_this.classroomName,_this.lessonDate,_this.startTime,_this.endTime,_this.isHeld,_this.status);
}

@override
String toString() {
  final _this = this as DayLesson;
  return 'DayLesson(lessonId: ${_this.lessonId}, groupId: ${_this.groupId}, groupName: ${_this.groupName}, mentorId: ${_this.mentorId}, mentorName: ${_this.mentorName}, scheduledMentorId: ${_this.scheduledMentorId}, scheduledMentorName: ${_this.scheduledMentorName}, isUnplanned: ${_this.isUnplanned}, classroomName: ${_this.classroomName}, lessonDate: ${_this.lessonDate}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, isHeld: ${_this.isHeld}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $DayLessonCopyWith<$Res>  {
  factory $DayLessonCopyWith(DayLesson value, $Res Function(DayLesson) _then) = _$DayLessonCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int lessonId,@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName, int? mentorId,@JsonKey(fromJson: nonEmptyString) String? mentorName, int? scheduledMentorId,@JsonKey(fromJson: nonEmptyString) String? scheduledMentorName, bool isUnplanned,@JsonKey(fromJson: nonEmptyString) String? classroomName,@JsonKey(fromJson: parseDate) DateTime? lessonDate,@JsonKey(defaultValue: '') String startTime,@JsonKey(defaultValue: '') String endTime, bool isHeld,@JsonKey(fromJson: DayLessonStatus.fromValue) DayLessonStatus? status
});




}
/// @nodoc
class _$DayLessonCopyWithImpl<$Res>
    implements $DayLessonCopyWith<$Res> {
  _$DayLessonCopyWithImpl(this._self, this._then);

  final DayLesson _self;
  final $Res Function(DayLesson) _then;

/// Create a copy of DayLesson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lessonId = null,Object? groupId = null,Object? groupName = null,Object? mentorId = freezed,Object? mentorName = freezed,Object? scheduledMentorId = freezed,Object? scheduledMentorName = freezed,Object? isUnplanned = null,Object? classroomName = freezed,Object? lessonDate = freezed,Object? startTime = null,Object? endTime = null,Object? isHeld = null,Object? status = freezed,}) {
  return _then(DayLesson(
lessonId: null == lessonId ? _self.lessonId : lessonId // ignore: cast_nullable_to_non_nullable
as int,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,mentorId: freezed == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int?,mentorName: freezed == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String?,scheduledMentorId: freezed == scheduledMentorId ? _self.scheduledMentorId : scheduledMentorId // ignore: cast_nullable_to_non_nullable
as int?,scheduledMentorName: freezed == scheduledMentorName ? _self.scheduledMentorName : scheduledMentorName // ignore: cast_nullable_to_non_nullable
as String?,isUnplanned: null == isUnplanned ? _self.isUnplanned : isUnplanned // ignore: cast_nullable_to_non_nullable
as bool,classroomName: freezed == classroomName ? _self.classroomName : classroomName // ignore: cast_nullable_to_non_nullable
as String?,lessonDate: freezed == lessonDate ? _self.lessonDate : lessonDate // ignore: cast_nullable_to_non_nullable
as DateTime?,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,isHeld: null == isHeld ? _self.isHeld : isHeld // ignore: cast_nullable_to_non_nullable
as bool,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DayLessonStatus?,
  ));
}

}


/// Adds pattern-matching-related methods to [DayLesson].
extension DayLessonPatterns on DayLesson {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayLesson value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayLesson() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayLesson value)  $default,){
final _that = this;
switch (_that) {
case _DayLesson():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayLesson value)?  $default,){
final _that = this;
switch (_that) {
case _DayLesson() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int lessonId, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName,  int? mentorId, @JsonKey(fromJson: nonEmptyString)  String? mentorName,  int? scheduledMentorId, @JsonKey(fromJson: nonEmptyString)  String? scheduledMentorName,  bool isUnplanned, @JsonKey(fromJson: nonEmptyString)  String? classroomName, @JsonKey(fromJson: parseDate)  DateTime? lessonDate, @JsonKey(defaultValue: '')  String startTime, @JsonKey(defaultValue: '')  String endTime,  bool isHeld, @JsonKey(fromJson: DayLessonStatus.fromValue)  DayLessonStatus? status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayLesson() when $default != null:
return $default(_that.lessonId,_that.groupId,_that.groupName,_that.mentorId,_that.mentorName,_that.scheduledMentorId,_that.scheduledMentorName,_that.isUnplanned,_that.classroomName,_that.lessonDate,_that.startTime,_that.endTime,_that.isHeld,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int lessonId, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName,  int? mentorId, @JsonKey(fromJson: nonEmptyString)  String? mentorName,  int? scheduledMentorId, @JsonKey(fromJson: nonEmptyString)  String? scheduledMentorName,  bool isUnplanned, @JsonKey(fromJson: nonEmptyString)  String? classroomName, @JsonKey(fromJson: parseDate)  DateTime? lessonDate, @JsonKey(defaultValue: '')  String startTime, @JsonKey(defaultValue: '')  String endTime,  bool isHeld, @JsonKey(fromJson: DayLessonStatus.fromValue)  DayLessonStatus? status)  $default,) {final _that = this;
switch (_that) {
case _DayLesson():
return $default(_that.lessonId,_that.groupId,_that.groupName,_that.mentorId,_that.mentorName,_that.scheduledMentorId,_that.scheduledMentorName,_that.isUnplanned,_that.classroomName,_that.lessonDate,_that.startTime,_that.endTime,_that.isHeld,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int lessonId, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName,  int? mentorId, @JsonKey(fromJson: nonEmptyString)  String? mentorName,  int? scheduledMentorId, @JsonKey(fromJson: nonEmptyString)  String? scheduledMentorName,  bool isUnplanned, @JsonKey(fromJson: nonEmptyString)  String? classroomName, @JsonKey(fromJson: parseDate)  DateTime? lessonDate, @JsonKey(defaultValue: '')  String startTime, @JsonKey(defaultValue: '')  String endTime,  bool isHeld, @JsonKey(fromJson: DayLessonStatus.fromValue)  DayLessonStatus? status)?  $default,) {final _that = this;
switch (_that) {
case _DayLesson() when $default != null:
return $default(_that.lessonId,_that.groupId,_that.groupName,_that.mentorId,_that.mentorName,_that.scheduledMentorId,_that.scheduledMentorName,_that.isUnplanned,_that.classroomName,_that.lessonDate,_that.startTime,_that.endTime,_that.isHeld,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _DayLesson extends DayLesson {
  const _DayLesson({@JsonKey(defaultValue: 0) required this.lessonId, @JsonKey(defaultValue: 0) required this.groupId, @JsonKey(defaultValue: '') required this.groupName, this.mentorId, @JsonKey(fromJson: nonEmptyString) this.mentorName, this.scheduledMentorId, @JsonKey(fromJson: nonEmptyString) this.scheduledMentorName, this.isUnplanned = false, @JsonKey(fromJson: nonEmptyString) this.classroomName, @JsonKey(fromJson: parseDate) this.lessonDate, @JsonKey(defaultValue: '') required this.startTime, @JsonKey(defaultValue: '') required this.endTime, this.isHeld = false, @JsonKey(fromJson: DayLessonStatus.fromValue) this.status}): super._();
  factory _DayLesson.fromJson(Map<String, dynamic> json) => _$DayLessonFromJson(json);

@override@JsonKey(defaultValue: 0) final  int lessonId;
@override@JsonKey(defaultValue: 0) final  int groupId;
@override@JsonKey(defaultValue: '') final  String groupName;
/// Who gives this lesson (is paid for it).
@override final  int? mentorId;
@override@JsonKey(fromJson: nonEmptyString) final  String? mentorName;
/// The teacher by the schedule (since 2026-12-06). Another than [mentorId]: a substitution.
@override final  int? scheduledMentorId;
@override@JsonKey(fromJson: nonEmptyString) final  String? scheduledMentorName;
/// An extra lesson outside the schedule (`POST /Journal/{groupId}/lesson`).
@override@JsonKey() final  bool isUnplanned;
@override@JsonKey(fromJson: nonEmptyString) final  String? classroomName;
@override@JsonKey(fromJson: parseDate) final  DateTime? lessonDate;
/// `HH:mm:ss`, from the group's schedule.
@override@JsonKey(defaultValue: '') final  String startTime;
@override@JsonKey(defaultValue: '') final  String endTime;
/// Marked as held, by attendance or by hand (since 2026-12-07): it counts for the salary.
@override@JsonKey() final  bool isHeld;
/// Topic and homework filled or not; staff see it on their home.
@override@JsonKey(fromJson: DayLessonStatus.fromValue) final  DayLessonStatus? status;

/// Create a copy of DayLesson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayLessonCopyWith<_DayLesson> get copyWith => __$DayLessonCopyWithImpl<_DayLesson>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayLesson&&(identical(other.lessonId, lessonId) || other.lessonId == lessonId)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.mentorId, mentorId) || other.mentorId == mentorId)&&(identical(other.mentorName, mentorName) || other.mentorName == mentorName)&&(identical(other.scheduledMentorId, scheduledMentorId) || other.scheduledMentorId == scheduledMentorId)&&(identical(other.scheduledMentorName, scheduledMentorName) || other.scheduledMentorName == scheduledMentorName)&&(identical(other.isUnplanned, isUnplanned) || other.isUnplanned == isUnplanned)&&(identical(other.classroomName, classroomName) || other.classroomName == classroomName)&&(identical(other.lessonDate, lessonDate) || other.lessonDate == lessonDate)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.isHeld, isHeld) || other.isHeld == isHeld)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lessonId,groupId,groupName,mentorId,mentorName,scheduledMentorId,scheduledMentorName,isUnplanned,classroomName,lessonDate,startTime,endTime,isHeld,status);
}

@override
String toString() {
    return 'DayLesson(lessonId: $lessonId, groupId: $groupId, groupName: $groupName, mentorId: $mentorId, mentorName: $mentorName, scheduledMentorId: $scheduledMentorId, scheduledMentorName: $scheduledMentorName, isUnplanned: $isUnplanned, classroomName: $classroomName, lessonDate: $lessonDate, startTime: $startTime, endTime: $endTime, isHeld: $isHeld, status: $status)';
}


}

/// @nodoc
abstract mixin class _$DayLessonCopyWith<$Res> implements $DayLessonCopyWith<$Res> {
  factory _$DayLessonCopyWith(_DayLesson value, $Res Function(_DayLesson) _then) = __$DayLessonCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int lessonId,@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName, int? mentorId,@JsonKey(fromJson: nonEmptyString) String? mentorName, int? scheduledMentorId,@JsonKey(fromJson: nonEmptyString) String? scheduledMentorName, bool isUnplanned,@JsonKey(fromJson: nonEmptyString) String? classroomName,@JsonKey(fromJson: parseDate) DateTime? lessonDate,@JsonKey(defaultValue: '') String startTime,@JsonKey(defaultValue: '') String endTime, bool isHeld,@JsonKey(fromJson: DayLessonStatus.fromValue) DayLessonStatus? status
});




}
/// @nodoc
class __$DayLessonCopyWithImpl<$Res>
    implements _$DayLessonCopyWith<$Res> {
  __$DayLessonCopyWithImpl(this._self, this._then);

  final _DayLesson _self;
  final $Res Function(_DayLesson) _then;

/// Create a copy of DayLesson
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lessonId = null,Object? groupId = null,Object? groupName = null,Object? mentorId = freezed,Object? mentorName = freezed,Object? scheduledMentorId = freezed,Object? scheduledMentorName = freezed,Object? isUnplanned = null,Object? classroomName = freezed,Object? lessonDate = freezed,Object? startTime = null,Object? endTime = null,Object? isHeld = null,Object? status = freezed,}) {
  return _then(_DayLesson(
lessonId: null == lessonId ? _self.lessonId : lessonId // ignore: cast_nullable_to_non_nullable
as int,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,mentorId: freezed == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int?,mentorName: freezed == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String?,scheduledMentorId: freezed == scheduledMentorId ? _self.scheduledMentorId : scheduledMentorId // ignore: cast_nullable_to_non_nullable
as int?,scheduledMentorName: freezed == scheduledMentorName ? _self.scheduledMentorName : scheduledMentorName // ignore: cast_nullable_to_non_nullable
as String?,isUnplanned: null == isUnplanned ? _self.isUnplanned : isUnplanned // ignore: cast_nullable_to_non_nullable
as bool,classroomName: freezed == classroomName ? _self.classroomName : classroomName // ignore: cast_nullable_to_non_nullable
as String?,lessonDate: freezed == lessonDate ? _self.lessonDate : lessonDate // ignore: cast_nullable_to_non_nullable
as DateTime?,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,isHeld: null == isHeld ? _self.isHeld : isHeld // ignore: cast_nullable_to_non_nullable
as bool,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DayLessonStatus?,
  ));
}


}


/// @nodoc
mixin _$UnmarkedLesson {

@JsonKey(defaultValue: 0) int get lessonId;@JsonKey(defaultValue: 0) int get groupId;@JsonKey(defaultValue: '') String get groupName;@JsonKey(fromJson: parseDate) DateTime? get lessonDate; bool get isUnplanned;/// The teacher of the lesson (a substitute, else the group's teacher): who is not paid yet.
@JsonKey(fromJson: nonEmptyString) String? get mentorName;/// Students in the lesson's journal; `0` still counts as a lesson to pay.
 int get studentsCount;
/// Create a copy of UnmarkedLesson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnmarkedLessonCopyWith<UnmarkedLesson> get copyWith => _$UnmarkedLessonCopyWithImpl<UnmarkedLesson>(this as UnmarkedLesson, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UnmarkedLesson;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnmarkedLesson&&(identical(other.lessonId, _this.lessonId) || other.lessonId == _this.lessonId)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.lessonDate, _this.lessonDate) || other.lessonDate == _this.lessonDate)&&(identical(other.isUnplanned, _this.isUnplanned) || other.isUnplanned == _this.isUnplanned)&&(identical(other.mentorName, _this.mentorName) || other.mentorName == _this.mentorName)&&(identical(other.studentsCount, _this.studentsCount) || other.studentsCount == _this.studentsCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UnmarkedLesson;
  return Object.hash(runtimeType,_this.lessonId,_this.groupId,_this.groupName,_this.lessonDate,_this.isUnplanned,_this.mentorName,_this.studentsCount);
}

@override
String toString() {
  final _this = this as UnmarkedLesson;
  return 'UnmarkedLesson(lessonId: ${_this.lessonId}, groupId: ${_this.groupId}, groupName: ${_this.groupName}, lessonDate: ${_this.lessonDate}, isUnplanned: ${_this.isUnplanned}, mentorName: ${_this.mentorName}, studentsCount: ${_this.studentsCount})';
}


}

/// @nodoc
abstract mixin class $UnmarkedLessonCopyWith<$Res>  {
  factory $UnmarkedLessonCopyWith(UnmarkedLesson value, $Res Function(UnmarkedLesson) _then) = _$UnmarkedLessonCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int lessonId,@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(fromJson: parseDate) DateTime? lessonDate, bool isUnplanned,@JsonKey(fromJson: nonEmptyString) String? mentorName, int studentsCount
});




}
/// @nodoc
class _$UnmarkedLessonCopyWithImpl<$Res>
    implements $UnmarkedLessonCopyWith<$Res> {
  _$UnmarkedLessonCopyWithImpl(this._self, this._then);

  final UnmarkedLesson _self;
  final $Res Function(UnmarkedLesson) _then;

/// Create a copy of UnmarkedLesson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lessonId = null,Object? groupId = null,Object? groupName = null,Object? lessonDate = freezed,Object? isUnplanned = null,Object? mentorName = freezed,Object? studentsCount = null,}) {
  return _then(UnmarkedLesson(
lessonId: null == lessonId ? _self.lessonId : lessonId // ignore: cast_nullable_to_non_nullable
as int,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,lessonDate: freezed == lessonDate ? _self.lessonDate : lessonDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isUnplanned: null == isUnplanned ? _self.isUnplanned : isUnplanned // ignore: cast_nullable_to_non_nullable
as bool,mentorName: freezed == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String?,studentsCount: null == studentsCount ? _self.studentsCount : studentsCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [UnmarkedLesson].
extension UnmarkedLessonPatterns on UnmarkedLesson {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UnmarkedLesson value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UnmarkedLesson() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UnmarkedLesson value)  $default,){
final _that = this;
switch (_that) {
case _UnmarkedLesson():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UnmarkedLesson value)?  $default,){
final _that = this;
switch (_that) {
case _UnmarkedLesson() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int lessonId, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(fromJson: parseDate)  DateTime? lessonDate,  bool isUnplanned, @JsonKey(fromJson: nonEmptyString)  String? mentorName,  int studentsCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UnmarkedLesson() when $default != null:
return $default(_that.lessonId,_that.groupId,_that.groupName,_that.lessonDate,_that.isUnplanned,_that.mentorName,_that.studentsCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int lessonId, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(fromJson: parseDate)  DateTime? lessonDate,  bool isUnplanned, @JsonKey(fromJson: nonEmptyString)  String? mentorName,  int studentsCount)  $default,) {final _that = this;
switch (_that) {
case _UnmarkedLesson():
return $default(_that.lessonId,_that.groupId,_that.groupName,_that.lessonDate,_that.isUnplanned,_that.mentorName,_that.studentsCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int lessonId, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(fromJson: parseDate)  DateTime? lessonDate,  bool isUnplanned, @JsonKey(fromJson: nonEmptyString)  String? mentorName,  int studentsCount)?  $default,) {final _that = this;
switch (_that) {
case _UnmarkedLesson() when $default != null:
return $default(_that.lessonId,_that.groupId,_that.groupName,_that.lessonDate,_that.isUnplanned,_that.mentorName,_that.studentsCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _UnmarkedLesson implements UnmarkedLesson {
  const _UnmarkedLesson({@JsonKey(defaultValue: 0) required this.lessonId, @JsonKey(defaultValue: 0) required this.groupId, @JsonKey(defaultValue: '') required this.groupName, @JsonKey(fromJson: parseDate) this.lessonDate, this.isUnplanned = false, @JsonKey(fromJson: nonEmptyString) this.mentorName, this.studentsCount = 0});
  factory _UnmarkedLesson.fromJson(Map<String, dynamic> json) => _$UnmarkedLessonFromJson(json);

@override@JsonKey(defaultValue: 0) final  int lessonId;
@override@JsonKey(defaultValue: 0) final  int groupId;
@override@JsonKey(defaultValue: '') final  String groupName;
@override@JsonKey(fromJson: parseDate) final  DateTime? lessonDate;
@override@JsonKey() final  bool isUnplanned;
/// The teacher of the lesson (a substitute, else the group's teacher): who is not paid yet.
@override@JsonKey(fromJson: nonEmptyString) final  String? mentorName;
/// Students in the lesson's journal; `0` still counts as a lesson to pay.
@override@JsonKey() final  int studentsCount;

/// Create a copy of UnmarkedLesson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnmarkedLessonCopyWith<_UnmarkedLesson> get copyWith => __$UnmarkedLessonCopyWithImpl<_UnmarkedLesson>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnmarkedLesson&&(identical(other.lessonId, lessonId) || other.lessonId == lessonId)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.lessonDate, lessonDate) || other.lessonDate == lessonDate)&&(identical(other.isUnplanned, isUnplanned) || other.isUnplanned == isUnplanned)&&(identical(other.mentorName, mentorName) || other.mentorName == mentorName)&&(identical(other.studentsCount, studentsCount) || other.studentsCount == studentsCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lessonId,groupId,groupName,lessonDate,isUnplanned,mentorName,studentsCount);
}

@override
String toString() {
    return 'UnmarkedLesson(lessonId: $lessonId, groupId: $groupId, groupName: $groupName, lessonDate: $lessonDate, isUnplanned: $isUnplanned, mentorName: $mentorName, studentsCount: $studentsCount)';
}


}

/// @nodoc
abstract mixin class _$UnmarkedLessonCopyWith<$Res> implements $UnmarkedLessonCopyWith<$Res> {
  factory _$UnmarkedLessonCopyWith(_UnmarkedLesson value, $Res Function(_UnmarkedLesson) _then) = __$UnmarkedLessonCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int lessonId,@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(fromJson: parseDate) DateTime? lessonDate, bool isUnplanned,@JsonKey(fromJson: nonEmptyString) String? mentorName, int studentsCount
});




}
/// @nodoc
class __$UnmarkedLessonCopyWithImpl<$Res>
    implements _$UnmarkedLessonCopyWith<$Res> {
  __$UnmarkedLessonCopyWithImpl(this._self, this._then);

  final _UnmarkedLesson _self;
  final $Res Function(_UnmarkedLesson) _then;

/// Create a copy of UnmarkedLesson
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lessonId = null,Object? groupId = null,Object? groupName = null,Object? lessonDate = freezed,Object? isUnplanned = null,Object? mentorName = freezed,Object? studentsCount = null,}) {
  return _then(_UnmarkedLesson(
lessonId: null == lessonId ? _self.lessonId : lessonId // ignore: cast_nullable_to_non_nullable
as int,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,lessonDate: freezed == lessonDate ? _self.lessonDate : lessonDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isUnplanned: null == isUnplanned ? _self.isUnplanned : isUnplanned // ignore: cast_nullable_to_non_nullable
as bool,mentorName: freezed == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String?,studentsCount: null == studentsCount ? _self.studentsCount : studentsCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

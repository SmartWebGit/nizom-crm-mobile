// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_recent_lesson.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudentRecentLesson {

@JsonKey(fromJson: parseDate) DateTime? get date;@JsonKey(fromJson: nonEmptyString) String? get startTime;@JsonKey(defaultValue: 0) int get groupId;@JsonKey(defaultValue: '') String get groupName;@JsonKey(fromJson: nonEmptyString) String? get subjectName;@JsonKey(fromJson: nonEmptyString) String? get topic;@JsonKey(fromJson: nonEmptyString) String? get homework;/// `null`: the teacher has not marked the student yet.
@JsonKey(fromJson: AttendanceStatus.fromValue) AttendanceStatus? get attendanceStatus; num? get grade; num? get bonusPoints;
/// Create a copy of StudentRecentLesson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentRecentLessonCopyWith<StudentRecentLesson> get copyWith => _$StudentRecentLessonCopyWithImpl<StudentRecentLesson>(this as StudentRecentLesson, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudentRecentLesson;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentRecentLesson&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.subjectName, _this.subjectName) || other.subjectName == _this.subjectName)&&(identical(other.topic, _this.topic) || other.topic == _this.topic)&&(identical(other.homework, _this.homework) || other.homework == _this.homework)&&(identical(other.attendanceStatus, _this.attendanceStatus) || other.attendanceStatus == _this.attendanceStatus)&&(identical(other.grade, _this.grade) || other.grade == _this.grade)&&(identical(other.bonusPoints, _this.bonusPoints) || other.bonusPoints == _this.bonusPoints));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudentRecentLesson;
  return Object.hash(runtimeType,_this.date,_this.startTime,_this.groupId,_this.groupName,_this.subjectName,_this.topic,_this.homework,_this.attendanceStatus,_this.grade,_this.bonusPoints);
}

@override
String toString() {
  final _this = this as StudentRecentLesson;
  return 'StudentRecentLesson(date: ${_this.date}, startTime: ${_this.startTime}, groupId: ${_this.groupId}, groupName: ${_this.groupName}, subjectName: ${_this.subjectName}, topic: ${_this.topic}, homework: ${_this.homework}, attendanceStatus: ${_this.attendanceStatus}, grade: ${_this.grade}, bonusPoints: ${_this.bonusPoints})';
}


}

/// @nodoc
abstract mixin class $StudentRecentLessonCopyWith<$Res>  {
  factory $StudentRecentLessonCopyWith(StudentRecentLesson value, $Res Function(StudentRecentLesson) _then) = _$StudentRecentLessonCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? date,@JsonKey(fromJson: nonEmptyString) String? startTime,@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(fromJson: nonEmptyString) String? subjectName,@JsonKey(fromJson: nonEmptyString) String? topic,@JsonKey(fromJson: nonEmptyString) String? homework,@JsonKey(fromJson: AttendanceStatus.fromValue) AttendanceStatus? attendanceStatus, num? grade, num? bonusPoints
});




}
/// @nodoc
class _$StudentRecentLessonCopyWithImpl<$Res>
    implements $StudentRecentLessonCopyWith<$Res> {
  _$StudentRecentLessonCopyWithImpl(this._self, this._then);

  final StudentRecentLesson _self;
  final $Res Function(StudentRecentLesson) _then;

/// Create a copy of StudentRecentLesson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = freezed,Object? startTime = freezed,Object? groupId = null,Object? groupName = null,Object? subjectName = freezed,Object? topic = freezed,Object? homework = freezed,Object? attendanceStatus = freezed,Object? grade = freezed,Object? bonusPoints = freezed,}) {
  return _then(StudentRecentLesson(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,subjectName: freezed == subjectName ? _self.subjectName : subjectName // ignore: cast_nullable_to_non_nullable
as String?,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String?,homework: freezed == homework ? _self.homework : homework // ignore: cast_nullable_to_non_nullable
as String?,attendanceStatus: freezed == attendanceStatus ? _self.attendanceStatus : attendanceStatus // ignore: cast_nullable_to_non_nullable
as AttendanceStatus?,grade: freezed == grade ? _self.grade : grade // ignore: cast_nullable_to_non_nullable
as num?,bonusPoints: freezed == bonusPoints ? _self.bonusPoints : bonusPoints // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentRecentLesson].
extension StudentRecentLessonPatterns on StudentRecentLesson {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentRecentLesson value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentRecentLesson() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentRecentLesson value)  $default,){
final _that = this;
switch (_that) {
case _StudentRecentLesson():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentRecentLesson value)?  $default,){
final _that = this;
switch (_that) {
case _StudentRecentLesson() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? date, @JsonKey(fromJson: nonEmptyString)  String? startTime, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(fromJson: nonEmptyString)  String? subjectName, @JsonKey(fromJson: nonEmptyString)  String? topic, @JsonKey(fromJson: nonEmptyString)  String? homework, @JsonKey(fromJson: AttendanceStatus.fromValue)  AttendanceStatus? attendanceStatus,  num? grade,  num? bonusPoints)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentRecentLesson() when $default != null:
return $default(_that.date,_that.startTime,_that.groupId,_that.groupName,_that.subjectName,_that.topic,_that.homework,_that.attendanceStatus,_that.grade,_that.bonusPoints);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? date, @JsonKey(fromJson: nonEmptyString)  String? startTime, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(fromJson: nonEmptyString)  String? subjectName, @JsonKey(fromJson: nonEmptyString)  String? topic, @JsonKey(fromJson: nonEmptyString)  String? homework, @JsonKey(fromJson: AttendanceStatus.fromValue)  AttendanceStatus? attendanceStatus,  num? grade,  num? bonusPoints)  $default,) {final _that = this;
switch (_that) {
case _StudentRecentLesson():
return $default(_that.date,_that.startTime,_that.groupId,_that.groupName,_that.subjectName,_that.topic,_that.homework,_that.attendanceStatus,_that.grade,_that.bonusPoints);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: parseDate)  DateTime? date, @JsonKey(fromJson: nonEmptyString)  String? startTime, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(fromJson: nonEmptyString)  String? subjectName, @JsonKey(fromJson: nonEmptyString)  String? topic, @JsonKey(fromJson: nonEmptyString)  String? homework, @JsonKey(fromJson: AttendanceStatus.fromValue)  AttendanceStatus? attendanceStatus,  num? grade,  num? bonusPoints)?  $default,) {final _that = this;
switch (_that) {
case _StudentRecentLesson() when $default != null:
return $default(_that.date,_that.startTime,_that.groupId,_that.groupName,_that.subjectName,_that.topic,_that.homework,_that.attendanceStatus,_that.grade,_that.bonusPoints);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StudentRecentLesson extends StudentRecentLesson {
  const _StudentRecentLesson({@JsonKey(fromJson: parseDate) this.date, @JsonKey(fromJson: nonEmptyString) this.startTime, @JsonKey(defaultValue: 0) required this.groupId, @JsonKey(defaultValue: '') required this.groupName, @JsonKey(fromJson: nonEmptyString) this.subjectName, @JsonKey(fromJson: nonEmptyString) this.topic, @JsonKey(fromJson: nonEmptyString) this.homework, @JsonKey(fromJson: AttendanceStatus.fromValue) this.attendanceStatus, this.grade, this.bonusPoints}): super._();
  factory _StudentRecentLesson.fromJson(Map<String, dynamic> json) => _$StudentRecentLessonFromJson(json);

@override@JsonKey(fromJson: parseDate) final  DateTime? date;
@override@JsonKey(fromJson: nonEmptyString) final  String? startTime;
@override@JsonKey(defaultValue: 0) final  int groupId;
@override@JsonKey(defaultValue: '') final  String groupName;
@override@JsonKey(fromJson: nonEmptyString) final  String? subjectName;
@override@JsonKey(fromJson: nonEmptyString) final  String? topic;
@override@JsonKey(fromJson: nonEmptyString) final  String? homework;
/// `null`: the teacher has not marked the student yet.
@override@JsonKey(fromJson: AttendanceStatus.fromValue) final  AttendanceStatus? attendanceStatus;
@override final  num? grade;
@override final  num? bonusPoints;

/// Create a copy of StudentRecentLesson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentRecentLessonCopyWith<_StudentRecentLesson> get copyWith => __$StudentRecentLessonCopyWithImpl<_StudentRecentLesson>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentRecentLesson&&(identical(other.date, date) || other.date == date)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.subjectName, subjectName) || other.subjectName == subjectName)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.homework, homework) || other.homework == homework)&&(identical(other.attendanceStatus, attendanceStatus) || other.attendanceStatus == attendanceStatus)&&(identical(other.grade, grade) || other.grade == grade)&&(identical(other.bonusPoints, bonusPoints) || other.bonusPoints == bonusPoints));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,startTime,groupId,groupName,subjectName,topic,homework,attendanceStatus,grade,bonusPoints);
}

@override
String toString() {
    return 'StudentRecentLesson(date: $date, startTime: $startTime, groupId: $groupId, groupName: $groupName, subjectName: $subjectName, topic: $topic, homework: $homework, attendanceStatus: $attendanceStatus, grade: $grade, bonusPoints: $bonusPoints)';
}


}

/// @nodoc
abstract mixin class _$StudentRecentLessonCopyWith<$Res> implements $StudentRecentLessonCopyWith<$Res> {
  factory _$StudentRecentLessonCopyWith(_StudentRecentLesson value, $Res Function(_StudentRecentLesson) _then) = __$StudentRecentLessonCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? date,@JsonKey(fromJson: nonEmptyString) String? startTime,@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(fromJson: nonEmptyString) String? subjectName,@JsonKey(fromJson: nonEmptyString) String? topic,@JsonKey(fromJson: nonEmptyString) String? homework,@JsonKey(fromJson: AttendanceStatus.fromValue) AttendanceStatus? attendanceStatus, num? grade, num? bonusPoints
});




}
/// @nodoc
class __$StudentRecentLessonCopyWithImpl<$Res>
    implements _$StudentRecentLessonCopyWith<$Res> {
  __$StudentRecentLessonCopyWithImpl(this._self, this._then);

  final _StudentRecentLesson _self;
  final $Res Function(_StudentRecentLesson) _then;

/// Create a copy of StudentRecentLesson
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = freezed,Object? startTime = freezed,Object? groupId = null,Object? groupName = null,Object? subjectName = freezed,Object? topic = freezed,Object? homework = freezed,Object? attendanceStatus = freezed,Object? grade = freezed,Object? bonusPoints = freezed,}) {
  return _then(_StudentRecentLesson(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,subjectName: freezed == subjectName ? _self.subjectName : subjectName // ignore: cast_nullable_to_non_nullable
as String?,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String?,homework: freezed == homework ? _self.homework : homework // ignore: cast_nullable_to_non_nullable
as String?,attendanceStatus: freezed == attendanceStatus ? _self.attendanceStatus : attendanceStatus // ignore: cast_nullable_to_non_nullable
as AttendanceStatus?,grade: freezed == grade ? _self.grade : grade // ignore: cast_nullable_to_non_nullable
as num?,bonusPoints: freezed == bonusPoints ? _self.bonusPoints : bonusPoints // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on

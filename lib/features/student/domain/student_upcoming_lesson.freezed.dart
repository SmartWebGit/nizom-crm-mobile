// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_upcoming_lesson.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudentUpcomingLesson {

@JsonKey(fromJson: parseDate) DateTime? get date;/// `HH:mm:ss` wall clock of the center; `null` when the group has no time.
@JsonKey(fromJson: nonEmptyString) String? get startTime;@JsonKey(fromJson: nonEmptyString) String? get endTime;@JsonKey(defaultValue: 0) int get groupId;@JsonKey(defaultValue: '') String get groupName;@JsonKey(defaultValue: false) bool get isCluster; int? get clusterGroupId;@JsonKey(fromJson: nonEmptyString) String? get clusterGroupName;/// The subject of a cluster subgroup.
@JsonKey(fromJson: nonEmptyString) String? get subjectName;@JsonKey(fromJson: nonEmptyString) String? get classroomName;/// Who teaches it, a substitute included.
@JsonKey(fromJson: nonEmptyString) String? get mentorName;@JsonKey(fromJson: nonEmptyString) String? get topic;@JsonKey(defaultValue: false) bool get isPlanned;
/// Create a copy of StudentUpcomingLesson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentUpcomingLessonCopyWith<StudentUpcomingLesson> get copyWith => _$StudentUpcomingLessonCopyWithImpl<StudentUpcomingLesson>(this as StudentUpcomingLesson, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudentUpcomingLesson;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentUpcomingLesson&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.isCluster, _this.isCluster) || other.isCluster == _this.isCluster)&&(identical(other.clusterGroupId, _this.clusterGroupId) || other.clusterGroupId == _this.clusterGroupId)&&(identical(other.clusterGroupName, _this.clusterGroupName) || other.clusterGroupName == _this.clusterGroupName)&&(identical(other.subjectName, _this.subjectName) || other.subjectName == _this.subjectName)&&(identical(other.classroomName, _this.classroomName) || other.classroomName == _this.classroomName)&&(identical(other.mentorName, _this.mentorName) || other.mentorName == _this.mentorName)&&(identical(other.topic, _this.topic) || other.topic == _this.topic)&&(identical(other.isPlanned, _this.isPlanned) || other.isPlanned == _this.isPlanned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudentUpcomingLesson;
  return Object.hash(runtimeType,_this.date,_this.startTime,_this.endTime,_this.groupId,_this.groupName,_this.isCluster,_this.clusterGroupId,_this.clusterGroupName,_this.subjectName,_this.classroomName,_this.mentorName,_this.topic,_this.isPlanned);
}

@override
String toString() {
  final _this = this as StudentUpcomingLesson;
  return 'StudentUpcomingLesson(date: ${_this.date}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, groupId: ${_this.groupId}, groupName: ${_this.groupName}, isCluster: ${_this.isCluster}, clusterGroupId: ${_this.clusterGroupId}, clusterGroupName: ${_this.clusterGroupName}, subjectName: ${_this.subjectName}, classroomName: ${_this.classroomName}, mentorName: ${_this.mentorName}, topic: ${_this.topic}, isPlanned: ${_this.isPlanned})';
}


}

/// @nodoc
abstract mixin class $StudentUpcomingLessonCopyWith<$Res>  {
  factory $StudentUpcomingLessonCopyWith(StudentUpcomingLesson value, $Res Function(StudentUpcomingLesson) _then) = _$StudentUpcomingLessonCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? date,@JsonKey(fromJson: nonEmptyString) String? startTime,@JsonKey(fromJson: nonEmptyString) String? endTime,@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: false) bool isCluster, int? clusterGroupId,@JsonKey(fromJson: nonEmptyString) String? clusterGroupName,@JsonKey(fromJson: nonEmptyString) String? subjectName,@JsonKey(fromJson: nonEmptyString) String? classroomName,@JsonKey(fromJson: nonEmptyString) String? mentorName,@JsonKey(fromJson: nonEmptyString) String? topic,@JsonKey(defaultValue: false) bool isPlanned
});




}
/// @nodoc
class _$StudentUpcomingLessonCopyWithImpl<$Res>
    implements $StudentUpcomingLessonCopyWith<$Res> {
  _$StudentUpcomingLessonCopyWithImpl(this._self, this._then);

  final StudentUpcomingLesson _self;
  final $Res Function(StudentUpcomingLesson) _then;

/// Create a copy of StudentUpcomingLesson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = freezed,Object? startTime = freezed,Object? endTime = freezed,Object? groupId = null,Object? groupName = null,Object? isCluster = null,Object? clusterGroupId = freezed,Object? clusterGroupName = freezed,Object? subjectName = freezed,Object? classroomName = freezed,Object? mentorName = freezed,Object? topic = freezed,Object? isPlanned = null,}) {
  return _then(StudentUpcomingLesson(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,isCluster: null == isCluster ? _self.isCluster : isCluster // ignore: cast_nullable_to_non_nullable
as bool,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupName: freezed == clusterGroupName ? _self.clusterGroupName : clusterGroupName // ignore: cast_nullable_to_non_nullable
as String?,subjectName: freezed == subjectName ? _self.subjectName : subjectName // ignore: cast_nullable_to_non_nullable
as String?,classroomName: freezed == classroomName ? _self.classroomName : classroomName // ignore: cast_nullable_to_non_nullable
as String?,mentorName: freezed == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String?,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String?,isPlanned: null == isPlanned ? _self.isPlanned : isPlanned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentUpcomingLesson].
extension StudentUpcomingLessonPatterns on StudentUpcomingLesson {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentUpcomingLesson value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentUpcomingLesson() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentUpcomingLesson value)  $default,){
final _that = this;
switch (_that) {
case _StudentUpcomingLesson():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentUpcomingLesson value)?  $default,){
final _that = this;
switch (_that) {
case _StudentUpcomingLesson() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? date, @JsonKey(fromJson: nonEmptyString)  String? startTime, @JsonKey(fromJson: nonEmptyString)  String? endTime, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: false)  bool isCluster,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? clusterGroupName, @JsonKey(fromJson: nonEmptyString)  String? subjectName, @JsonKey(fromJson: nonEmptyString)  String? classroomName, @JsonKey(fromJson: nonEmptyString)  String? mentorName, @JsonKey(fromJson: nonEmptyString)  String? topic, @JsonKey(defaultValue: false)  bool isPlanned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentUpcomingLesson() when $default != null:
return $default(_that.date,_that.startTime,_that.endTime,_that.groupId,_that.groupName,_that.isCluster,_that.clusterGroupId,_that.clusterGroupName,_that.subjectName,_that.classroomName,_that.mentorName,_that.topic,_that.isPlanned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? date, @JsonKey(fromJson: nonEmptyString)  String? startTime, @JsonKey(fromJson: nonEmptyString)  String? endTime, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: false)  bool isCluster,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? clusterGroupName, @JsonKey(fromJson: nonEmptyString)  String? subjectName, @JsonKey(fromJson: nonEmptyString)  String? classroomName, @JsonKey(fromJson: nonEmptyString)  String? mentorName, @JsonKey(fromJson: nonEmptyString)  String? topic, @JsonKey(defaultValue: false)  bool isPlanned)  $default,) {final _that = this;
switch (_that) {
case _StudentUpcomingLesson():
return $default(_that.date,_that.startTime,_that.endTime,_that.groupId,_that.groupName,_that.isCluster,_that.clusterGroupId,_that.clusterGroupName,_that.subjectName,_that.classroomName,_that.mentorName,_that.topic,_that.isPlanned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: parseDate)  DateTime? date, @JsonKey(fromJson: nonEmptyString)  String? startTime, @JsonKey(fromJson: nonEmptyString)  String? endTime, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: false)  bool isCluster,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? clusterGroupName, @JsonKey(fromJson: nonEmptyString)  String? subjectName, @JsonKey(fromJson: nonEmptyString)  String? classroomName, @JsonKey(fromJson: nonEmptyString)  String? mentorName, @JsonKey(fromJson: nonEmptyString)  String? topic, @JsonKey(defaultValue: false)  bool isPlanned)?  $default,) {final _that = this;
switch (_that) {
case _StudentUpcomingLesson() when $default != null:
return $default(_that.date,_that.startTime,_that.endTime,_that.groupId,_that.groupName,_that.isCluster,_that.clusterGroupId,_that.clusterGroupName,_that.subjectName,_that.classroomName,_that.mentorName,_that.topic,_that.isPlanned);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StudentUpcomingLesson extends StudentUpcomingLesson {
  const _StudentUpcomingLesson({@JsonKey(fromJson: parseDate) this.date, @JsonKey(fromJson: nonEmptyString) this.startTime, @JsonKey(fromJson: nonEmptyString) this.endTime, @JsonKey(defaultValue: 0) required this.groupId, @JsonKey(defaultValue: '') required this.groupName, @JsonKey(defaultValue: false) required this.isCluster, this.clusterGroupId, @JsonKey(fromJson: nonEmptyString) this.clusterGroupName, @JsonKey(fromJson: nonEmptyString) this.subjectName, @JsonKey(fromJson: nonEmptyString) this.classroomName, @JsonKey(fromJson: nonEmptyString) this.mentorName, @JsonKey(fromJson: nonEmptyString) this.topic, @JsonKey(defaultValue: false) required this.isPlanned}): super._();
  factory _StudentUpcomingLesson.fromJson(Map<String, dynamic> json) => _$StudentUpcomingLessonFromJson(json);

@override@JsonKey(fromJson: parseDate) final  DateTime? date;
/// `HH:mm:ss` wall clock of the center; `null` when the group has no time.
@override@JsonKey(fromJson: nonEmptyString) final  String? startTime;
@override@JsonKey(fromJson: nonEmptyString) final  String? endTime;
@override@JsonKey(defaultValue: 0) final  int groupId;
@override@JsonKey(defaultValue: '') final  String groupName;
@override@JsonKey(defaultValue: false) final  bool isCluster;
@override final  int? clusterGroupId;
@override@JsonKey(fromJson: nonEmptyString) final  String? clusterGroupName;
/// The subject of a cluster subgroup.
@override@JsonKey(fromJson: nonEmptyString) final  String? subjectName;
@override@JsonKey(fromJson: nonEmptyString) final  String? classroomName;
/// Who teaches it, a substitute included.
@override@JsonKey(fromJson: nonEmptyString) final  String? mentorName;
@override@JsonKey(fromJson: nonEmptyString) final  String? topic;
@override@JsonKey(defaultValue: false) final  bool isPlanned;

/// Create a copy of StudentUpcomingLesson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentUpcomingLessonCopyWith<_StudentUpcomingLesson> get copyWith => __$StudentUpcomingLessonCopyWithImpl<_StudentUpcomingLesson>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentUpcomingLesson&&(identical(other.date, date) || other.date == date)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.isCluster, isCluster) || other.isCluster == isCluster)&&(identical(other.clusterGroupId, clusterGroupId) || other.clusterGroupId == clusterGroupId)&&(identical(other.clusterGroupName, clusterGroupName) || other.clusterGroupName == clusterGroupName)&&(identical(other.subjectName, subjectName) || other.subjectName == subjectName)&&(identical(other.classroomName, classroomName) || other.classroomName == classroomName)&&(identical(other.mentorName, mentorName) || other.mentorName == mentorName)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.isPlanned, isPlanned) || other.isPlanned == isPlanned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,startTime,endTime,groupId,groupName,isCluster,clusterGroupId,clusterGroupName,subjectName,classroomName,mentorName,topic,isPlanned);
}

@override
String toString() {
    return 'StudentUpcomingLesson(date: $date, startTime: $startTime, endTime: $endTime, groupId: $groupId, groupName: $groupName, isCluster: $isCluster, clusterGroupId: $clusterGroupId, clusterGroupName: $clusterGroupName, subjectName: $subjectName, classroomName: $classroomName, mentorName: $mentorName, topic: $topic, isPlanned: $isPlanned)';
}


}

/// @nodoc
abstract mixin class _$StudentUpcomingLessonCopyWith<$Res> implements $StudentUpcomingLessonCopyWith<$Res> {
  factory _$StudentUpcomingLessonCopyWith(_StudentUpcomingLesson value, $Res Function(_StudentUpcomingLesson) _then) = __$StudentUpcomingLessonCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? date,@JsonKey(fromJson: nonEmptyString) String? startTime,@JsonKey(fromJson: nonEmptyString) String? endTime,@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: false) bool isCluster, int? clusterGroupId,@JsonKey(fromJson: nonEmptyString) String? clusterGroupName,@JsonKey(fromJson: nonEmptyString) String? subjectName,@JsonKey(fromJson: nonEmptyString) String? classroomName,@JsonKey(fromJson: nonEmptyString) String? mentorName,@JsonKey(fromJson: nonEmptyString) String? topic,@JsonKey(defaultValue: false) bool isPlanned
});




}
/// @nodoc
class __$StudentUpcomingLessonCopyWithImpl<$Res>
    implements _$StudentUpcomingLessonCopyWith<$Res> {
  __$StudentUpcomingLessonCopyWithImpl(this._self, this._then);

  final _StudentUpcomingLesson _self;
  final $Res Function(_StudentUpcomingLesson) _then;

/// Create a copy of StudentUpcomingLesson
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = freezed,Object? startTime = freezed,Object? endTime = freezed,Object? groupId = null,Object? groupName = null,Object? isCluster = null,Object? clusterGroupId = freezed,Object? clusterGroupName = freezed,Object? subjectName = freezed,Object? classroomName = freezed,Object? mentorName = freezed,Object? topic = freezed,Object? isPlanned = null,}) {
  return _then(_StudentUpcomingLesson(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,isCluster: null == isCluster ? _self.isCluster : isCluster // ignore: cast_nullable_to_non_nullable
as bool,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupName: freezed == clusterGroupName ? _self.clusterGroupName : clusterGroupName // ignore: cast_nullable_to_non_nullable
as String?,subjectName: freezed == subjectName ? _self.subjectName : subjectName // ignore: cast_nullable_to_non_nullable
as String?,classroomName: freezed == classroomName ? _self.classroomName : classroomName // ignore: cast_nullable_to_non_nullable
as String?,mentorName: freezed == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String?,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String?,isPlanned: null == isPlanned ? _self.isPlanned : isPlanned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

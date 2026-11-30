// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mentor_dashboard.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MentorDashboardStats {

 int get totalStudents; int get activeGroups; int get completedLessons; double? get averageRating;
/// Create a copy of MentorDashboardStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentorDashboardStatsCopyWith<MentorDashboardStats> get copyWith => _$MentorDashboardStatsCopyWithImpl<MentorDashboardStats>(this as MentorDashboardStats, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MentorDashboardStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentorDashboardStats&&(identical(other.totalStudents, _this.totalStudents) || other.totalStudents == _this.totalStudents)&&(identical(other.activeGroups, _this.activeGroups) || other.activeGroups == _this.activeGroups)&&(identical(other.completedLessons, _this.completedLessons) || other.completedLessons == _this.completedLessons)&&(identical(other.averageRating, _this.averageRating) || other.averageRating == _this.averageRating));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentorDashboardStats;
  return Object.hash(runtimeType,_this.totalStudents,_this.activeGroups,_this.completedLessons,_this.averageRating);
}

@override
String toString() {
  final _this = this as MentorDashboardStats;
  return 'MentorDashboardStats(totalStudents: ${_this.totalStudents}, activeGroups: ${_this.activeGroups}, completedLessons: ${_this.completedLessons}, averageRating: ${_this.averageRating})';
}


}

/// @nodoc
abstract mixin class $MentorDashboardStatsCopyWith<$Res>  {
  factory $MentorDashboardStatsCopyWith(MentorDashboardStats value, $Res Function(MentorDashboardStats) _then) = _$MentorDashboardStatsCopyWithImpl;
@useResult
$Res call({
 int totalStudents, int activeGroups, int completedLessons, double? averageRating
});




}
/// @nodoc
class _$MentorDashboardStatsCopyWithImpl<$Res>
    implements $MentorDashboardStatsCopyWith<$Res> {
  _$MentorDashboardStatsCopyWithImpl(this._self, this._then);

  final MentorDashboardStats _self;
  final $Res Function(MentorDashboardStats) _then;

/// Create a copy of MentorDashboardStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalStudents = null,Object? activeGroups = null,Object? completedLessons = null,Object? averageRating = freezed,}) {
  return _then(MentorDashboardStats(
totalStudents: null == totalStudents ? _self.totalStudents : totalStudents // ignore: cast_nullable_to_non_nullable
as int,activeGroups: null == activeGroups ? _self.activeGroups : activeGroups // ignore: cast_nullable_to_non_nullable
as int,completedLessons: null == completedLessons ? _self.completedLessons : completedLessons // ignore: cast_nullable_to_non_nullable
as int,averageRating: freezed == averageRating ? _self.averageRating : averageRating // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [MentorDashboardStats].
extension MentorDashboardStatsPatterns on MentorDashboardStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentorDashboardStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentorDashboardStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentorDashboardStats value)  $default,){
final _that = this;
switch (_that) {
case _MentorDashboardStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentorDashboardStats value)?  $default,){
final _that = this;
switch (_that) {
case _MentorDashboardStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalStudents,  int activeGroups,  int completedLessons,  double? averageRating)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentorDashboardStats() when $default != null:
return $default(_that.totalStudents,_that.activeGroups,_that.completedLessons,_that.averageRating);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalStudents,  int activeGroups,  int completedLessons,  double? averageRating)  $default,) {final _that = this;
switch (_that) {
case _MentorDashboardStats():
return $default(_that.totalStudents,_that.activeGroups,_that.completedLessons,_that.averageRating);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalStudents,  int activeGroups,  int completedLessons,  double? averageRating)?  $default,) {final _that = this;
switch (_that) {
case _MentorDashboardStats() when $default != null:
return $default(_that.totalStudents,_that.activeGroups,_that.completedLessons,_that.averageRating);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MentorDashboardStats implements MentorDashboardStats {
  const _MentorDashboardStats({this.totalStudents = 0, this.activeGroups = 0, this.completedLessons = 0, this.averageRating});
  factory _MentorDashboardStats.fromJson(Map<String, dynamic> json) => _$MentorDashboardStatsFromJson(json);

@override@JsonKey() final  int totalStudents;
@override@JsonKey() final  int activeGroups;
@override@JsonKey() final  int completedLessons;
@override final  double? averageRating;

/// Create a copy of MentorDashboardStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentorDashboardStatsCopyWith<_MentorDashboardStats> get copyWith => __$MentorDashboardStatsCopyWithImpl<_MentorDashboardStats>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentorDashboardStats&&(identical(other.totalStudents, totalStudents) || other.totalStudents == totalStudents)&&(identical(other.activeGroups, activeGroups) || other.activeGroups == activeGroups)&&(identical(other.completedLessons, completedLessons) || other.completedLessons == completedLessons)&&(identical(other.averageRating, averageRating) || other.averageRating == averageRating));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,totalStudents,activeGroups,completedLessons,averageRating);
}

@override
String toString() {
    return 'MentorDashboardStats(totalStudents: $totalStudents, activeGroups: $activeGroups, completedLessons: $completedLessons, averageRating: $averageRating)';
}


}

/// @nodoc
abstract mixin class _$MentorDashboardStatsCopyWith<$Res> implements $MentorDashboardStatsCopyWith<$Res> {
  factory _$MentorDashboardStatsCopyWith(_MentorDashboardStats value, $Res Function(_MentorDashboardStats) _then) = __$MentorDashboardStatsCopyWithImpl;
@override @useResult
$Res call({
 int totalStudents, int activeGroups, int completedLessons, double? averageRating
});




}
/// @nodoc
class __$MentorDashboardStatsCopyWithImpl<$Res>
    implements _$MentorDashboardStatsCopyWith<$Res> {
  __$MentorDashboardStatsCopyWithImpl(this._self, this._then);

  final _MentorDashboardStats _self;
  final $Res Function(_MentorDashboardStats) _then;

/// Create a copy of MentorDashboardStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalStudents = null,Object? activeGroups = null,Object? completedLessons = null,Object? averageRating = freezed,}) {
  return _then(_MentorDashboardStats(
totalStudents: null == totalStudents ? _self.totalStudents : totalStudents // ignore: cast_nullable_to_non_nullable
as int,activeGroups: null == activeGroups ? _self.activeGroups : activeGroups // ignore: cast_nullable_to_non_nullable
as int,completedLessons: null == completedLessons ? _self.completedLessons : completedLessons // ignore: cast_nullable_to_non_nullable
as int,averageRating: freezed == averageRating ? _self.averageRating : averageRating // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$MentorDashboardGroup {

@JsonKey(defaultValue: 0) int get groupId;@JsonKey(defaultValue: '') String get groupName;@JsonKey(defaultValue: '') String get courseName;@JsonKey(defaultValue: '') String get lessonDays;@JsonKey(defaultValue: '') String get startTime;@JsonKey(defaultValue: '') String get endTime;@JsonKey(defaultValue: 0) int get studentCount;@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? get status;@JsonKey(fromJson: nonEmptyString) String? get classroomName;
/// Create a copy of MentorDashboardGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentorDashboardGroupCopyWith<MentorDashboardGroup> get copyWith => _$MentorDashboardGroupCopyWithImpl<MentorDashboardGroup>(this as MentorDashboardGroup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MentorDashboardGroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentorDashboardGroup&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.courseName, _this.courseName) || other.courseName == _this.courseName)&&(identical(other.lessonDays, _this.lessonDays) || other.lessonDays == _this.lessonDays)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.studentCount, _this.studentCount) || other.studentCount == _this.studentCount)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.classroomName, _this.classroomName) || other.classroomName == _this.classroomName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentorDashboardGroup;
  return Object.hash(runtimeType,_this.groupId,_this.groupName,_this.courseName,_this.lessonDays,_this.startTime,_this.endTime,_this.studentCount,_this.status,_this.classroomName);
}

@override
String toString() {
  final _this = this as MentorDashboardGroup;
  return 'MentorDashboardGroup(groupId: ${_this.groupId}, groupName: ${_this.groupName}, courseName: ${_this.courseName}, lessonDays: ${_this.lessonDays}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, studentCount: ${_this.studentCount}, status: ${_this.status}, classroomName: ${_this.classroomName})';
}


}

/// @nodoc
abstract mixin class $MentorDashboardGroupCopyWith<$Res>  {
  factory $MentorDashboardGroupCopyWith(MentorDashboardGroup value, $Res Function(MentorDashboardGroup) _then) = _$MentorDashboardGroupCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: '') String courseName,@JsonKey(defaultValue: '') String lessonDays,@JsonKey(defaultValue: '') String startTime,@JsonKey(defaultValue: '') String endTime,@JsonKey(defaultValue: 0) int studentCount,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,@JsonKey(fromJson: nonEmptyString) String? classroomName
});




}
/// @nodoc
class _$MentorDashboardGroupCopyWithImpl<$Res>
    implements $MentorDashboardGroupCopyWith<$Res> {
  _$MentorDashboardGroupCopyWithImpl(this._self, this._then);

  final MentorDashboardGroup _self;
  final $Res Function(MentorDashboardGroup) _then;

/// Create a copy of MentorDashboardGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groupId = null,Object? groupName = null,Object? courseName = null,Object? lessonDays = null,Object? startTime = null,Object? endTime = null,Object? studentCount = null,Object? status = freezed,Object? classroomName = freezed,}) {
  return _then(MentorDashboardGroup(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,courseName: null == courseName ? _self.courseName : courseName // ignore: cast_nullable_to_non_nullable
as String,lessonDays: null == lessonDays ? _self.lessonDays : lessonDays // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,studentCount: null == studentCount ? _self.studentCount : studentCount // ignore: cast_nullable_to_non_nullable
as int,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupStatus?,classroomName: freezed == classroomName ? _self.classroomName : classroomName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MentorDashboardGroup].
extension MentorDashboardGroupPatterns on MentorDashboardGroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentorDashboardGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentorDashboardGroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentorDashboardGroup value)  $default,){
final _that = this;
switch (_that) {
case _MentorDashboardGroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentorDashboardGroup value)?  $default,){
final _that = this;
switch (_that) {
case _MentorDashboardGroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: '')  String courseName, @JsonKey(defaultValue: '')  String lessonDays, @JsonKey(defaultValue: '')  String startTime, @JsonKey(defaultValue: '')  String endTime, @JsonKey(defaultValue: 0)  int studentCount, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(fromJson: nonEmptyString)  String? classroomName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentorDashboardGroup() when $default != null:
return $default(_that.groupId,_that.groupName,_that.courseName,_that.lessonDays,_that.startTime,_that.endTime,_that.studentCount,_that.status,_that.classroomName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: '')  String courseName, @JsonKey(defaultValue: '')  String lessonDays, @JsonKey(defaultValue: '')  String startTime, @JsonKey(defaultValue: '')  String endTime, @JsonKey(defaultValue: 0)  int studentCount, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(fromJson: nonEmptyString)  String? classroomName)  $default,) {final _that = this;
switch (_that) {
case _MentorDashboardGroup():
return $default(_that.groupId,_that.groupName,_that.courseName,_that.lessonDays,_that.startTime,_that.endTime,_that.studentCount,_that.status,_that.classroomName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: '')  String courseName, @JsonKey(defaultValue: '')  String lessonDays, @JsonKey(defaultValue: '')  String startTime, @JsonKey(defaultValue: '')  String endTime, @JsonKey(defaultValue: 0)  int studentCount, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(fromJson: nonEmptyString)  String? classroomName)?  $default,) {final _that = this;
switch (_that) {
case _MentorDashboardGroup() when $default != null:
return $default(_that.groupId,_that.groupName,_that.courseName,_that.lessonDays,_that.startTime,_that.endTime,_that.studentCount,_that.status,_that.classroomName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MentorDashboardGroup implements MentorDashboardGroup {
  const _MentorDashboardGroup({@JsonKey(defaultValue: 0) required this.groupId, @JsonKey(defaultValue: '') required this.groupName, @JsonKey(defaultValue: '') required this.courseName, @JsonKey(defaultValue: '') required this.lessonDays, @JsonKey(defaultValue: '') required this.startTime, @JsonKey(defaultValue: '') required this.endTime, @JsonKey(defaultValue: 0) required this.studentCount, @JsonKey(fromJson: GroupStatus.fromValue) this.status, @JsonKey(fromJson: nonEmptyString) this.classroomName});
  factory _MentorDashboardGroup.fromJson(Map<String, dynamic> json) => _$MentorDashboardGroupFromJson(json);

@override@JsonKey(defaultValue: 0) final  int groupId;
@override@JsonKey(defaultValue: '') final  String groupName;
@override@JsonKey(defaultValue: '') final  String courseName;
@override@JsonKey(defaultValue: '') final  String lessonDays;
@override@JsonKey(defaultValue: '') final  String startTime;
@override@JsonKey(defaultValue: '') final  String endTime;
@override@JsonKey(defaultValue: 0) final  int studentCount;
@override@JsonKey(fromJson: GroupStatus.fromValue) final  GroupStatus? status;
@override@JsonKey(fromJson: nonEmptyString) final  String? classroomName;

/// Create a copy of MentorDashboardGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentorDashboardGroupCopyWith<_MentorDashboardGroup> get copyWith => __$MentorDashboardGroupCopyWithImpl<_MentorDashboardGroup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentorDashboardGroup&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.courseName, courseName) || other.courseName == courseName)&&(identical(other.lessonDays, lessonDays) || other.lessonDays == lessonDays)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.studentCount, studentCount) || other.studentCount == studentCount)&&(identical(other.status, status) || other.status == status)&&(identical(other.classroomName, classroomName) || other.classroomName == classroomName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,groupId,groupName,courseName,lessonDays,startTime,endTime,studentCount,status,classroomName);
}

@override
String toString() {
    return 'MentorDashboardGroup(groupId: $groupId, groupName: $groupName, courseName: $courseName, lessonDays: $lessonDays, startTime: $startTime, endTime: $endTime, studentCount: $studentCount, status: $status, classroomName: $classroomName)';
}


}

/// @nodoc
abstract mixin class _$MentorDashboardGroupCopyWith<$Res> implements $MentorDashboardGroupCopyWith<$Res> {
  factory _$MentorDashboardGroupCopyWith(_MentorDashboardGroup value, $Res Function(_MentorDashboardGroup) _then) = __$MentorDashboardGroupCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: '') String courseName,@JsonKey(defaultValue: '') String lessonDays,@JsonKey(defaultValue: '') String startTime,@JsonKey(defaultValue: '') String endTime,@JsonKey(defaultValue: 0) int studentCount,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,@JsonKey(fromJson: nonEmptyString) String? classroomName
});




}
/// @nodoc
class __$MentorDashboardGroupCopyWithImpl<$Res>
    implements _$MentorDashboardGroupCopyWith<$Res> {
  __$MentorDashboardGroupCopyWithImpl(this._self, this._then);

  final _MentorDashboardGroup _self;
  final $Res Function(_MentorDashboardGroup) _then;

/// Create a copy of MentorDashboardGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groupId = null,Object? groupName = null,Object? courseName = null,Object? lessonDays = null,Object? startTime = null,Object? endTime = null,Object? studentCount = null,Object? status = freezed,Object? classroomName = freezed,}) {
  return _then(_MentorDashboardGroup(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,courseName: null == courseName ? _self.courseName : courseName // ignore: cast_nullable_to_non_nullable
as String,lessonDays: null == lessonDays ? _self.lessonDays : lessonDays // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,studentCount: null == studentCount ? _self.studentCount : studentCount // ignore: cast_nullable_to_non_nullable
as int,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupStatus?,classroomName: freezed == classroomName ? _self.classroomName : classroomName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MentorDashboardLesson {

@JsonKey(defaultValue: 0) int get lessonId;@JsonKey(defaultValue: 0) int get groupId;@JsonKey(defaultValue: '') String get groupName;@JsonKey(defaultValue: 0) int get presentCount;@JsonKey(defaultValue: 0) int get absentCount;@JsonKey(fromJson: nonEmptyString) String? get topic;@JsonKey(fromJson: parseDate) DateTime? get lessonDate;
/// Create a copy of MentorDashboardLesson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentorDashboardLessonCopyWith<MentorDashboardLesson> get copyWith => _$MentorDashboardLessonCopyWithImpl<MentorDashboardLesson>(this as MentorDashboardLesson, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MentorDashboardLesson;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentorDashboardLesson&&(identical(other.lessonId, _this.lessonId) || other.lessonId == _this.lessonId)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.presentCount, _this.presentCount) || other.presentCount == _this.presentCount)&&(identical(other.absentCount, _this.absentCount) || other.absentCount == _this.absentCount)&&(identical(other.topic, _this.topic) || other.topic == _this.topic)&&(identical(other.lessonDate, _this.lessonDate) || other.lessonDate == _this.lessonDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentorDashboardLesson;
  return Object.hash(runtimeType,_this.lessonId,_this.groupId,_this.groupName,_this.presentCount,_this.absentCount,_this.topic,_this.lessonDate);
}

@override
String toString() {
  final _this = this as MentorDashboardLesson;
  return 'MentorDashboardLesson(lessonId: ${_this.lessonId}, groupId: ${_this.groupId}, groupName: ${_this.groupName}, presentCount: ${_this.presentCount}, absentCount: ${_this.absentCount}, topic: ${_this.topic}, lessonDate: ${_this.lessonDate})';
}


}

/// @nodoc
abstract mixin class $MentorDashboardLessonCopyWith<$Res>  {
  factory $MentorDashboardLessonCopyWith(MentorDashboardLesson value, $Res Function(MentorDashboardLesson) _then) = _$MentorDashboardLessonCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int lessonId,@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: 0) int presentCount,@JsonKey(defaultValue: 0) int absentCount,@JsonKey(fromJson: nonEmptyString) String? topic,@JsonKey(fromJson: parseDate) DateTime? lessonDate
});




}
/// @nodoc
class _$MentorDashboardLessonCopyWithImpl<$Res>
    implements $MentorDashboardLessonCopyWith<$Res> {
  _$MentorDashboardLessonCopyWithImpl(this._self, this._then);

  final MentorDashboardLesson _self;
  final $Res Function(MentorDashboardLesson) _then;

/// Create a copy of MentorDashboardLesson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lessonId = null,Object? groupId = null,Object? groupName = null,Object? presentCount = null,Object? absentCount = null,Object? topic = freezed,Object? lessonDate = freezed,}) {
  return _then(MentorDashboardLesson(
lessonId: null == lessonId ? _self.lessonId : lessonId // ignore: cast_nullable_to_non_nullable
as int,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,presentCount: null == presentCount ? _self.presentCount : presentCount // ignore: cast_nullable_to_non_nullable
as int,absentCount: null == absentCount ? _self.absentCount : absentCount // ignore: cast_nullable_to_non_nullable
as int,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String?,lessonDate: freezed == lessonDate ? _self.lessonDate : lessonDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [MentorDashboardLesson].
extension MentorDashboardLessonPatterns on MentorDashboardLesson {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentorDashboardLesson value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentorDashboardLesson() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentorDashboardLesson value)  $default,){
final _that = this;
switch (_that) {
case _MentorDashboardLesson():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentorDashboardLesson value)?  $default,){
final _that = this;
switch (_that) {
case _MentorDashboardLesson() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int lessonId, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: 0)  int presentCount, @JsonKey(defaultValue: 0)  int absentCount, @JsonKey(fromJson: nonEmptyString)  String? topic, @JsonKey(fromJson: parseDate)  DateTime? lessonDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentorDashboardLesson() when $default != null:
return $default(_that.lessonId,_that.groupId,_that.groupName,_that.presentCount,_that.absentCount,_that.topic,_that.lessonDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int lessonId, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: 0)  int presentCount, @JsonKey(defaultValue: 0)  int absentCount, @JsonKey(fromJson: nonEmptyString)  String? topic, @JsonKey(fromJson: parseDate)  DateTime? lessonDate)  $default,) {final _that = this;
switch (_that) {
case _MentorDashboardLesson():
return $default(_that.lessonId,_that.groupId,_that.groupName,_that.presentCount,_that.absentCount,_that.topic,_that.lessonDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int lessonId, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: 0)  int presentCount, @JsonKey(defaultValue: 0)  int absentCount, @JsonKey(fromJson: nonEmptyString)  String? topic, @JsonKey(fromJson: parseDate)  DateTime? lessonDate)?  $default,) {final _that = this;
switch (_that) {
case _MentorDashboardLesson() when $default != null:
return $default(_that.lessonId,_that.groupId,_that.groupName,_that.presentCount,_that.absentCount,_that.topic,_that.lessonDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MentorDashboardLesson implements MentorDashboardLesson {
  const _MentorDashboardLesson({@JsonKey(defaultValue: 0) required this.lessonId, @JsonKey(defaultValue: 0) required this.groupId, @JsonKey(defaultValue: '') required this.groupName, @JsonKey(defaultValue: 0) required this.presentCount, @JsonKey(defaultValue: 0) required this.absentCount, @JsonKey(fromJson: nonEmptyString) this.topic, @JsonKey(fromJson: parseDate) this.lessonDate});
  factory _MentorDashboardLesson.fromJson(Map<String, dynamic> json) => _$MentorDashboardLessonFromJson(json);

@override@JsonKey(defaultValue: 0) final  int lessonId;
@override@JsonKey(defaultValue: 0) final  int groupId;
@override@JsonKey(defaultValue: '') final  String groupName;
@override@JsonKey(defaultValue: 0) final  int presentCount;
@override@JsonKey(defaultValue: 0) final  int absentCount;
@override@JsonKey(fromJson: nonEmptyString) final  String? topic;
@override@JsonKey(fromJson: parseDate) final  DateTime? lessonDate;

/// Create a copy of MentorDashboardLesson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentorDashboardLessonCopyWith<_MentorDashboardLesson> get copyWith => __$MentorDashboardLessonCopyWithImpl<_MentorDashboardLesson>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentorDashboardLesson&&(identical(other.lessonId, lessonId) || other.lessonId == lessonId)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.presentCount, presentCount) || other.presentCount == presentCount)&&(identical(other.absentCount, absentCount) || other.absentCount == absentCount)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.lessonDate, lessonDate) || other.lessonDate == lessonDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lessonId,groupId,groupName,presentCount,absentCount,topic,lessonDate);
}

@override
String toString() {
    return 'MentorDashboardLesson(lessonId: $lessonId, groupId: $groupId, groupName: $groupName, presentCount: $presentCount, absentCount: $absentCount, topic: $topic, lessonDate: $lessonDate)';
}


}

/// @nodoc
abstract mixin class _$MentorDashboardLessonCopyWith<$Res> implements $MentorDashboardLessonCopyWith<$Res> {
  factory _$MentorDashboardLessonCopyWith(_MentorDashboardLesson value, $Res Function(_MentorDashboardLesson) _then) = __$MentorDashboardLessonCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int lessonId,@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: 0) int presentCount,@JsonKey(defaultValue: 0) int absentCount,@JsonKey(fromJson: nonEmptyString) String? topic,@JsonKey(fromJson: parseDate) DateTime? lessonDate
});




}
/// @nodoc
class __$MentorDashboardLessonCopyWithImpl<$Res>
    implements _$MentorDashboardLessonCopyWith<$Res> {
  __$MentorDashboardLessonCopyWithImpl(this._self, this._then);

  final _MentorDashboardLesson _self;
  final $Res Function(_MentorDashboardLesson) _then;

/// Create a copy of MentorDashboardLesson
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lessonId = null,Object? groupId = null,Object? groupName = null,Object? presentCount = null,Object? absentCount = null,Object? topic = freezed,Object? lessonDate = freezed,}) {
  return _then(_MentorDashboardLesson(
lessonId: null == lessonId ? _self.lessonId : lessonId // ignore: cast_nullable_to_non_nullable
as int,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,presentCount: null == presentCount ? _self.presentCount : presentCount // ignore: cast_nullable_to_non_nullable
as int,absentCount: null == absentCount ? _self.absentCount : absentCount // ignore: cast_nullable_to_non_nullable
as int,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String?,lessonDate: freezed == lessonDate ? _self.lessonDate : lessonDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$MentorSalaryItem {

/// `payrollRecordId`, or `id` in older responses.
@JsonKey(readValue: _readRecordId, defaultValue: 0) int get payrollRecordId;@JsonKey(defaultValue: 1) int get month;@JsonKey(defaultValue: 2026) int get year;/// `amount`, or `netAmount` in older responses.
@JsonKey(readValue: _readAmount, defaultValue: 0) num get amount;@JsonKey(fromJson: PayrollStatus.fromValue) PayrollStatus get status;@JsonKey(fromJson: parseDate) DateTime? get paidDate;@JsonKey(fromJson: nonEmptyString) String? get centerName;@JsonKey(fromJson: nonEmptyString) String? get summaryText;
/// Create a copy of MentorSalaryItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentorSalaryItemCopyWith<MentorSalaryItem> get copyWith => _$MentorSalaryItemCopyWithImpl<MentorSalaryItem>(this as MentorSalaryItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MentorSalaryItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentorSalaryItem&&(identical(other.payrollRecordId, _this.payrollRecordId) || other.payrollRecordId == _this.payrollRecordId)&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.paidDate, _this.paidDate) || other.paidDate == _this.paidDate)&&(identical(other.centerName, _this.centerName) || other.centerName == _this.centerName)&&(identical(other.summaryText, _this.summaryText) || other.summaryText == _this.summaryText));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentorSalaryItem;
  return Object.hash(runtimeType,_this.payrollRecordId,_this.month,_this.year,_this.amount,_this.status,_this.paidDate,_this.centerName,_this.summaryText);
}

@override
String toString() {
  final _this = this as MentorSalaryItem;
  return 'MentorSalaryItem(payrollRecordId: ${_this.payrollRecordId}, month: ${_this.month}, year: ${_this.year}, amount: ${_this.amount}, status: ${_this.status}, paidDate: ${_this.paidDate}, centerName: ${_this.centerName}, summaryText: ${_this.summaryText})';
}


}

/// @nodoc
abstract mixin class $MentorSalaryItemCopyWith<$Res>  {
  factory $MentorSalaryItemCopyWith(MentorSalaryItem value, $Res Function(MentorSalaryItem) _then) = _$MentorSalaryItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: _readRecordId, defaultValue: 0) int payrollRecordId,@JsonKey(defaultValue: 1) int month,@JsonKey(defaultValue: 2026) int year,@JsonKey(readValue: _readAmount, defaultValue: 0) num amount,@JsonKey(fromJson: PayrollStatus.fromValue) PayrollStatus status,@JsonKey(fromJson: parseDate) DateTime? paidDate,@JsonKey(fromJson: nonEmptyString) String? centerName,@JsonKey(fromJson: nonEmptyString) String? summaryText
});




}
/// @nodoc
class _$MentorSalaryItemCopyWithImpl<$Res>
    implements $MentorSalaryItemCopyWith<$Res> {
  _$MentorSalaryItemCopyWithImpl(this._self, this._then);

  final MentorSalaryItem _self;
  final $Res Function(MentorSalaryItem) _then;

/// Create a copy of MentorSalaryItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? payrollRecordId = null,Object? month = null,Object? year = null,Object? amount = null,Object? status = null,Object? paidDate = freezed,Object? centerName = freezed,Object? summaryText = freezed,}) {
  return _then(MentorSalaryItem(
payrollRecordId: null == payrollRecordId ? _self.payrollRecordId : payrollRecordId // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PayrollStatus,paidDate: freezed == paidDate ? _self.paidDate : paidDate // ignore: cast_nullable_to_non_nullable
as DateTime?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,summaryText: freezed == summaryText ? _self.summaryText : summaryText // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MentorSalaryItem].
extension MentorSalaryItemPatterns on MentorSalaryItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentorSalaryItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentorSalaryItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentorSalaryItem value)  $default,){
final _that = this;
switch (_that) {
case _MentorSalaryItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentorSalaryItem value)?  $default,){
final _that = this;
switch (_that) {
case _MentorSalaryItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readRecordId, defaultValue: 0)  int payrollRecordId, @JsonKey(defaultValue: 1)  int month, @JsonKey(defaultValue: 2026)  int year, @JsonKey(readValue: _readAmount, defaultValue: 0)  num amount, @JsonKey(fromJson: PayrollStatus.fromValue)  PayrollStatus status, @JsonKey(fromJson: parseDate)  DateTime? paidDate, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: nonEmptyString)  String? summaryText)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentorSalaryItem() when $default != null:
return $default(_that.payrollRecordId,_that.month,_that.year,_that.amount,_that.status,_that.paidDate,_that.centerName,_that.summaryText);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readRecordId, defaultValue: 0)  int payrollRecordId, @JsonKey(defaultValue: 1)  int month, @JsonKey(defaultValue: 2026)  int year, @JsonKey(readValue: _readAmount, defaultValue: 0)  num amount, @JsonKey(fromJson: PayrollStatus.fromValue)  PayrollStatus status, @JsonKey(fromJson: parseDate)  DateTime? paidDate, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: nonEmptyString)  String? summaryText)  $default,) {final _that = this;
switch (_that) {
case _MentorSalaryItem():
return $default(_that.payrollRecordId,_that.month,_that.year,_that.amount,_that.status,_that.paidDate,_that.centerName,_that.summaryText);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: _readRecordId, defaultValue: 0)  int payrollRecordId, @JsonKey(defaultValue: 1)  int month, @JsonKey(defaultValue: 2026)  int year, @JsonKey(readValue: _readAmount, defaultValue: 0)  num amount, @JsonKey(fromJson: PayrollStatus.fromValue)  PayrollStatus status, @JsonKey(fromJson: parseDate)  DateTime? paidDate, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: nonEmptyString)  String? summaryText)?  $default,) {final _that = this;
switch (_that) {
case _MentorSalaryItem() when $default != null:
return $default(_that.payrollRecordId,_that.month,_that.year,_that.amount,_that.status,_that.paidDate,_that.centerName,_that.summaryText);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MentorSalaryItem implements MentorSalaryItem {
  const _MentorSalaryItem({@JsonKey(readValue: _readRecordId, defaultValue: 0) required this.payrollRecordId, @JsonKey(defaultValue: 1) required this.month, @JsonKey(defaultValue: 2026) required this.year, @JsonKey(readValue: _readAmount, defaultValue: 0) required this.amount, @JsonKey(fromJson: PayrollStatus.fromValue) required this.status, @JsonKey(fromJson: parseDate) this.paidDate, @JsonKey(fromJson: nonEmptyString) this.centerName, @JsonKey(fromJson: nonEmptyString) this.summaryText});
  factory _MentorSalaryItem.fromJson(Map<String, dynamic> json) => _$MentorSalaryItemFromJson(json);

/// `payrollRecordId`, or `id` in older responses.
@override@JsonKey(readValue: _readRecordId, defaultValue: 0) final  int payrollRecordId;
@override@JsonKey(defaultValue: 1) final  int month;
@override@JsonKey(defaultValue: 2026) final  int year;
/// `amount`, or `netAmount` in older responses.
@override@JsonKey(readValue: _readAmount, defaultValue: 0) final  num amount;
@override@JsonKey(fromJson: PayrollStatus.fromValue) final  PayrollStatus status;
@override@JsonKey(fromJson: parseDate) final  DateTime? paidDate;
@override@JsonKey(fromJson: nonEmptyString) final  String? centerName;
@override@JsonKey(fromJson: nonEmptyString) final  String? summaryText;

/// Create a copy of MentorSalaryItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentorSalaryItemCopyWith<_MentorSalaryItem> get copyWith => __$MentorSalaryItemCopyWithImpl<_MentorSalaryItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentorSalaryItem&&(identical(other.payrollRecordId, payrollRecordId) || other.payrollRecordId == payrollRecordId)&&(identical(other.month, month) || other.month == month)&&(identical(other.year, year) || other.year == year)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.status, status) || other.status == status)&&(identical(other.paidDate, paidDate) || other.paidDate == paidDate)&&(identical(other.centerName, centerName) || other.centerName == centerName)&&(identical(other.summaryText, summaryText) || other.summaryText == summaryText));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,payrollRecordId,month,year,amount,status,paidDate,centerName,summaryText);
}

@override
String toString() {
    return 'MentorSalaryItem(payrollRecordId: $payrollRecordId, month: $month, year: $year, amount: $amount, status: $status, paidDate: $paidDate, centerName: $centerName, summaryText: $summaryText)';
}


}

/// @nodoc
abstract mixin class _$MentorSalaryItemCopyWith<$Res> implements $MentorSalaryItemCopyWith<$Res> {
  factory _$MentorSalaryItemCopyWith(_MentorSalaryItem value, $Res Function(_MentorSalaryItem) _then) = __$MentorSalaryItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: _readRecordId, defaultValue: 0) int payrollRecordId,@JsonKey(defaultValue: 1) int month,@JsonKey(defaultValue: 2026) int year,@JsonKey(readValue: _readAmount, defaultValue: 0) num amount,@JsonKey(fromJson: PayrollStatus.fromValue) PayrollStatus status,@JsonKey(fromJson: parseDate) DateTime? paidDate,@JsonKey(fromJson: nonEmptyString) String? centerName,@JsonKey(fromJson: nonEmptyString) String? summaryText
});




}
/// @nodoc
class __$MentorSalaryItemCopyWithImpl<$Res>
    implements _$MentorSalaryItemCopyWith<$Res> {
  __$MentorSalaryItemCopyWithImpl(this._self, this._then);

  final _MentorSalaryItem _self;
  final $Res Function(_MentorSalaryItem) _then;

/// Create a copy of MentorSalaryItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? payrollRecordId = null,Object? month = null,Object? year = null,Object? amount = null,Object? status = null,Object? paidDate = freezed,Object? centerName = freezed,Object? summaryText = freezed,}) {
  return _then(_MentorSalaryItem(
payrollRecordId: null == payrollRecordId ? _self.payrollRecordId : payrollRecordId // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PayrollStatus,paidDate: freezed == paidDate ? _self.paidDate : paidDate // ignore: cast_nullable_to_non_nullable
as DateTime?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,summaryText: freezed == summaryText ? _self.summaryText : summaryText // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MentorScheduleItem {

@JsonKey(defaultValue: 1) int get dayOfWeek;@JsonKey(defaultValue: '') String get startTime;@JsonKey(defaultValue: '') String get endTime;@JsonKey(defaultValue: 0) int get groupId;@JsonKey(defaultValue: '') String get groupName;@JsonKey(fromJson: nonEmptyString) String? get classroomName;
/// Create a copy of MentorScheduleItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentorScheduleItemCopyWith<MentorScheduleItem> get copyWith => _$MentorScheduleItemCopyWithImpl<MentorScheduleItem>(this as MentorScheduleItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MentorScheduleItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentorScheduleItem&&(identical(other.dayOfWeek, _this.dayOfWeek) || other.dayOfWeek == _this.dayOfWeek)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.classroomName, _this.classroomName) || other.classroomName == _this.classroomName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentorScheduleItem;
  return Object.hash(runtimeType,_this.dayOfWeek,_this.startTime,_this.endTime,_this.groupId,_this.groupName,_this.classroomName);
}

@override
String toString() {
  final _this = this as MentorScheduleItem;
  return 'MentorScheduleItem(dayOfWeek: ${_this.dayOfWeek}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, groupId: ${_this.groupId}, groupName: ${_this.groupName}, classroomName: ${_this.classroomName})';
}


}

/// @nodoc
abstract mixin class $MentorScheduleItemCopyWith<$Res>  {
  factory $MentorScheduleItemCopyWith(MentorScheduleItem value, $Res Function(MentorScheduleItem) _then) = _$MentorScheduleItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 1) int dayOfWeek,@JsonKey(defaultValue: '') String startTime,@JsonKey(defaultValue: '') String endTime,@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(fromJson: nonEmptyString) String? classroomName
});




}
/// @nodoc
class _$MentorScheduleItemCopyWithImpl<$Res>
    implements $MentorScheduleItemCopyWith<$Res> {
  _$MentorScheduleItemCopyWithImpl(this._self, this._then);

  final MentorScheduleItem _self;
  final $Res Function(MentorScheduleItem) _then;

/// Create a copy of MentorScheduleItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dayOfWeek = null,Object? startTime = null,Object? endTime = null,Object? groupId = null,Object? groupName = null,Object? classroomName = freezed,}) {
  return _then(MentorScheduleItem(
dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,classroomName: freezed == classroomName ? _self.classroomName : classroomName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MentorScheduleItem].
extension MentorScheduleItemPatterns on MentorScheduleItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentorScheduleItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentorScheduleItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentorScheduleItem value)  $default,){
final _that = this;
switch (_that) {
case _MentorScheduleItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentorScheduleItem value)?  $default,){
final _that = this;
switch (_that) {
case _MentorScheduleItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 1)  int dayOfWeek, @JsonKey(defaultValue: '')  String startTime, @JsonKey(defaultValue: '')  String endTime, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(fromJson: nonEmptyString)  String? classroomName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentorScheduleItem() when $default != null:
return $default(_that.dayOfWeek,_that.startTime,_that.endTime,_that.groupId,_that.groupName,_that.classroomName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 1)  int dayOfWeek, @JsonKey(defaultValue: '')  String startTime, @JsonKey(defaultValue: '')  String endTime, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(fromJson: nonEmptyString)  String? classroomName)  $default,) {final _that = this;
switch (_that) {
case _MentorScheduleItem():
return $default(_that.dayOfWeek,_that.startTime,_that.endTime,_that.groupId,_that.groupName,_that.classroomName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 1)  int dayOfWeek, @JsonKey(defaultValue: '')  String startTime, @JsonKey(defaultValue: '')  String endTime, @JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(fromJson: nonEmptyString)  String? classroomName)?  $default,) {final _that = this;
switch (_that) {
case _MentorScheduleItem() when $default != null:
return $default(_that.dayOfWeek,_that.startTime,_that.endTime,_that.groupId,_that.groupName,_that.classroomName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MentorScheduleItem implements MentorScheduleItem {
  const _MentorScheduleItem({@JsonKey(defaultValue: 1) required this.dayOfWeek, @JsonKey(defaultValue: '') required this.startTime, @JsonKey(defaultValue: '') required this.endTime, @JsonKey(defaultValue: 0) required this.groupId, @JsonKey(defaultValue: '') required this.groupName, @JsonKey(fromJson: nonEmptyString) this.classroomName});
  factory _MentorScheduleItem.fromJson(Map<String, dynamic> json) => _$MentorScheduleItemFromJson(json);

@override@JsonKey(defaultValue: 1) final  int dayOfWeek;
@override@JsonKey(defaultValue: '') final  String startTime;
@override@JsonKey(defaultValue: '') final  String endTime;
@override@JsonKey(defaultValue: 0) final  int groupId;
@override@JsonKey(defaultValue: '') final  String groupName;
@override@JsonKey(fromJson: nonEmptyString) final  String? classroomName;

/// Create a copy of MentorScheduleItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentorScheduleItemCopyWith<_MentorScheduleItem> get copyWith => __$MentorScheduleItemCopyWithImpl<_MentorScheduleItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentorScheduleItem&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.classroomName, classroomName) || other.classroomName == classroomName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dayOfWeek,startTime,endTime,groupId,groupName,classroomName);
}

@override
String toString() {
    return 'MentorScheduleItem(dayOfWeek: $dayOfWeek, startTime: $startTime, endTime: $endTime, groupId: $groupId, groupName: $groupName, classroomName: $classroomName)';
}


}

/// @nodoc
abstract mixin class _$MentorScheduleItemCopyWith<$Res> implements $MentorScheduleItemCopyWith<$Res> {
  factory _$MentorScheduleItemCopyWith(_MentorScheduleItem value, $Res Function(_MentorScheduleItem) _then) = __$MentorScheduleItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 1) int dayOfWeek,@JsonKey(defaultValue: '') String startTime,@JsonKey(defaultValue: '') String endTime,@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(fromJson: nonEmptyString) String? classroomName
});




}
/// @nodoc
class __$MentorScheduleItemCopyWithImpl<$Res>
    implements _$MentorScheduleItemCopyWith<$Res> {
  __$MentorScheduleItemCopyWithImpl(this._self, this._then);

  final _MentorScheduleItem _self;
  final $Res Function(_MentorScheduleItem) _then;

/// Create a copy of MentorScheduleItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dayOfWeek = null,Object? startTime = null,Object? endTime = null,Object? groupId = null,Object? groupName = null,Object? classroomName = freezed,}) {
  return _then(_MentorScheduleItem(
dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,classroomName: freezed == classroomName ? _self.classroomName : classroomName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MentorActivityItem {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get title; String get type;@JsonKey(fromJson: nonEmptyString) String? get description;@JsonKey(fromJson: parseDate) DateTime? get createdAt;@JsonKey(fromJson: nonEmptyString) String? get subjectType; int? get subjectId;@JsonKey(fromJson: nonEmptyString) String? get relatedEntityType; int? get relatedEntityId;
/// Create a copy of MentorActivityItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentorActivityItemCopyWith<MentorActivityItem> get copyWith => _$MentorActivityItemCopyWithImpl<MentorActivityItem>(this as MentorActivityItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MentorActivityItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentorActivityItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.subjectType, _this.subjectType) || other.subjectType == _this.subjectType)&&(identical(other.subjectId, _this.subjectId) || other.subjectId == _this.subjectId)&&(identical(other.relatedEntityType, _this.relatedEntityType) || other.relatedEntityType == _this.relatedEntityType)&&(identical(other.relatedEntityId, _this.relatedEntityId) || other.relatedEntityId == _this.relatedEntityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentorActivityItem;
  return Object.hash(runtimeType,_this.id,_this.title,_this.type,_this.description,_this.createdAt,_this.subjectType,_this.subjectId,_this.relatedEntityType,_this.relatedEntityId);
}

@override
String toString() {
  final _this = this as MentorActivityItem;
  return 'MentorActivityItem(id: ${_this.id}, title: ${_this.title}, type: ${_this.type}, description: ${_this.description}, createdAt: ${_this.createdAt}, subjectType: ${_this.subjectType}, subjectId: ${_this.subjectId}, relatedEntityType: ${_this.relatedEntityType}, relatedEntityId: ${_this.relatedEntityId})';
}


}

/// @nodoc
abstract mixin class $MentorActivityItemCopyWith<$Res>  {
  factory $MentorActivityItemCopyWith(MentorActivityItem value, $Res Function(MentorActivityItem) _then) = _$MentorActivityItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String title, String type,@JsonKey(fromJson: nonEmptyString) String? description,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: nonEmptyString) String? subjectType, int? subjectId,@JsonKey(fromJson: nonEmptyString) String? relatedEntityType, int? relatedEntityId
});




}
/// @nodoc
class _$MentorActivityItemCopyWithImpl<$Res>
    implements $MentorActivityItemCopyWith<$Res> {
  _$MentorActivityItemCopyWithImpl(this._self, this._then);

  final MentorActivityItem _self;
  final $Res Function(MentorActivityItem) _then;

/// Create a copy of MentorActivityItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? type = null,Object? description = freezed,Object? createdAt = freezed,Object? subjectType = freezed,Object? subjectId = freezed,Object? relatedEntityType = freezed,Object? relatedEntityId = freezed,}) {
  return _then(MentorActivityItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,subjectType: freezed == subjectType ? _self.subjectType : subjectType // ignore: cast_nullable_to_non_nullable
as String?,subjectId: freezed == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as int?,relatedEntityType: freezed == relatedEntityType ? _self.relatedEntityType : relatedEntityType // ignore: cast_nullable_to_non_nullable
as String?,relatedEntityId: freezed == relatedEntityId ? _self.relatedEntityId : relatedEntityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [MentorActivityItem].
extension MentorActivityItemPatterns on MentorActivityItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentorActivityItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentorActivityItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentorActivityItem value)  $default,){
final _that = this;
switch (_that) {
case _MentorActivityItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentorActivityItem value)?  $default,){
final _that = this;
switch (_that) {
case _MentorActivityItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String title,  String type, @JsonKey(fromJson: nonEmptyString)  String? description, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: nonEmptyString)  String? subjectType,  int? subjectId, @JsonKey(fromJson: nonEmptyString)  String? relatedEntityType,  int? relatedEntityId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentorActivityItem() when $default != null:
return $default(_that.id,_that.title,_that.type,_that.description,_that.createdAt,_that.subjectType,_that.subjectId,_that.relatedEntityType,_that.relatedEntityId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String title,  String type, @JsonKey(fromJson: nonEmptyString)  String? description, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: nonEmptyString)  String? subjectType,  int? subjectId, @JsonKey(fromJson: nonEmptyString)  String? relatedEntityType,  int? relatedEntityId)  $default,) {final _that = this;
switch (_that) {
case _MentorActivityItem():
return $default(_that.id,_that.title,_that.type,_that.description,_that.createdAt,_that.subjectType,_that.subjectId,_that.relatedEntityType,_that.relatedEntityId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String title,  String type, @JsonKey(fromJson: nonEmptyString)  String? description, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: nonEmptyString)  String? subjectType,  int? subjectId, @JsonKey(fromJson: nonEmptyString)  String? relatedEntityType,  int? relatedEntityId)?  $default,) {final _that = this;
switch (_that) {
case _MentorActivityItem() when $default != null:
return $default(_that.id,_that.title,_that.type,_that.description,_that.createdAt,_that.subjectType,_that.subjectId,_that.relatedEntityType,_that.relatedEntityId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MentorActivityItem extends MentorActivityItem {
  const _MentorActivityItem({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.title, this.type = '', @JsonKey(fromJson: nonEmptyString) this.description, @JsonKey(fromJson: parseDate) this.createdAt, @JsonKey(fromJson: nonEmptyString) this.subjectType, this.subjectId, @JsonKey(fromJson: nonEmptyString) this.relatedEntityType, this.relatedEntityId}): super._();
  factory _MentorActivityItem.fromJson(Map<String, dynamic> json) => _$MentorActivityItemFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String title;
@override@JsonKey() final  String type;
@override@JsonKey(fromJson: nonEmptyString) final  String? description;
@override@JsonKey(fromJson: parseDate) final  DateTime? createdAt;
@override@JsonKey(fromJson: nonEmptyString) final  String? subjectType;
@override final  int? subjectId;
@override@JsonKey(fromJson: nonEmptyString) final  String? relatedEntityType;
@override final  int? relatedEntityId;

/// Create a copy of MentorActivityItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentorActivityItemCopyWith<_MentorActivityItem> get copyWith => __$MentorActivityItemCopyWithImpl<_MentorActivityItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentorActivityItem&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.type, type) || other.type == type)&&(identical(other.description, description) || other.description == description)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.subjectType, subjectType) || other.subjectType == subjectType)&&(identical(other.subjectId, subjectId) || other.subjectId == subjectId)&&(identical(other.relatedEntityType, relatedEntityType) || other.relatedEntityType == relatedEntityType)&&(identical(other.relatedEntityId, relatedEntityId) || other.relatedEntityId == relatedEntityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,type,description,createdAt,subjectType,subjectId,relatedEntityType,relatedEntityId);
}

@override
String toString() {
    return 'MentorActivityItem(id: $id, title: $title, type: $type, description: $description, createdAt: $createdAt, subjectType: $subjectType, subjectId: $subjectId, relatedEntityType: $relatedEntityType, relatedEntityId: $relatedEntityId)';
}


}

/// @nodoc
abstract mixin class _$MentorActivityItemCopyWith<$Res> implements $MentorActivityItemCopyWith<$Res> {
  factory _$MentorActivityItemCopyWith(_MentorActivityItem value, $Res Function(_MentorActivityItem) _then) = __$MentorActivityItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String title, String type,@JsonKey(fromJson: nonEmptyString) String? description,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: nonEmptyString) String? subjectType, int? subjectId,@JsonKey(fromJson: nonEmptyString) String? relatedEntityType, int? relatedEntityId
});




}
/// @nodoc
class __$MentorActivityItemCopyWithImpl<$Res>
    implements _$MentorActivityItemCopyWith<$Res> {
  __$MentorActivityItemCopyWithImpl(this._self, this._then);

  final _MentorActivityItem _self;
  final $Res Function(_MentorActivityItem) _then;

/// Create a copy of MentorActivityItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? type = null,Object? description = freezed,Object? createdAt = freezed,Object? subjectType = freezed,Object? subjectId = freezed,Object? relatedEntityType = freezed,Object? relatedEntityId = freezed,}) {
  return _then(_MentorActivityItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,subjectType: freezed == subjectType ? _self.subjectType : subjectType // ignore: cast_nullable_to_non_nullable
as String?,subjectId: freezed == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as int?,relatedEntityType: freezed == relatedEntityType ? _self.relatedEntityType : relatedEntityType // ignore: cast_nullable_to_non_nullable
as String?,relatedEntityId: freezed == relatedEntityId ? _self.relatedEntityId : relatedEntityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$MentorDashboard {

@JsonKey(readValue: _readObject) MentorDashboardStats get stats;@JsonKey(readValue: objectList) List<MentorDashboardGroup> get groups;@JsonKey(readValue: objectList) List<MentorDashboardLesson> get recentLessons;@JsonKey(readValue: objectList) List<MentorSalaryItem> get salaryHistory; num get totalPaid;@JsonKey(readValue: objectList) List<MentorScheduleItem> get weeklySchedule;@JsonKey(readValue: objectList) List<MentorActivityItem> get recentActivities;
/// Create a copy of MentorDashboard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentorDashboardCopyWith<MentorDashboard> get copyWith => _$MentorDashboardCopyWithImpl<MentorDashboard>(this as MentorDashboard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MentorDashboard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentorDashboard&&(identical(other.stats, _this.stats) || other.stats == _this.stats)&&const DeepCollectionEquality().equals(other.groups, _this.groups)&&const DeepCollectionEquality().equals(other.recentLessons, _this.recentLessons)&&const DeepCollectionEquality().equals(other.salaryHistory, _this.salaryHistory)&&(identical(other.totalPaid, _this.totalPaid) || other.totalPaid == _this.totalPaid)&&const DeepCollectionEquality().equals(other.weeklySchedule, _this.weeklySchedule)&&const DeepCollectionEquality().equals(other.recentActivities, _this.recentActivities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentorDashboard;
  return Object.hash(runtimeType,_this.stats,const DeepCollectionEquality().hash(_this.groups),const DeepCollectionEquality().hash(_this.recentLessons),const DeepCollectionEquality().hash(_this.salaryHistory),_this.totalPaid,const DeepCollectionEquality().hash(_this.weeklySchedule),const DeepCollectionEquality().hash(_this.recentActivities));
}

@override
String toString() {
  final _this = this as MentorDashboard;
  return 'MentorDashboard(stats: ${_this.stats}, groups: ${_this.groups}, recentLessons: ${_this.recentLessons}, salaryHistory: ${_this.salaryHistory}, totalPaid: ${_this.totalPaid}, weeklySchedule: ${_this.weeklySchedule}, recentActivities: ${_this.recentActivities})';
}


}

/// @nodoc
abstract mixin class $MentorDashboardCopyWith<$Res>  {
  factory $MentorDashboardCopyWith(MentorDashboard value, $Res Function(MentorDashboard) _then) = _$MentorDashboardCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: _readObject) MentorDashboardStats stats,@JsonKey(readValue: objectList) List<MentorDashboardGroup> groups,@JsonKey(readValue: objectList) List<MentorDashboardLesson> recentLessons,@JsonKey(readValue: objectList) List<MentorSalaryItem> salaryHistory, num totalPaid,@JsonKey(readValue: objectList) List<MentorScheduleItem> weeklySchedule,@JsonKey(readValue: objectList) List<MentorActivityItem> recentActivities
});


$MentorDashboardStatsCopyWith<$Res> get stats;

}
/// @nodoc
class _$MentorDashboardCopyWithImpl<$Res>
    implements $MentorDashboardCopyWith<$Res> {
  _$MentorDashboardCopyWithImpl(this._self, this._then);

  final MentorDashboard _self;
  final $Res Function(MentorDashboard) _then;

/// Create a copy of MentorDashboard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stats = null,Object? groups = null,Object? recentLessons = null,Object? salaryHistory = null,Object? totalPaid = null,Object? weeklySchedule = null,Object? recentActivities = null,}) {
  return _then(MentorDashboard(
stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as MentorDashboardStats,groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<MentorDashboardGroup>,recentLessons: null == recentLessons ? _self.recentLessons : recentLessons // ignore: cast_nullable_to_non_nullable
as List<MentorDashboardLesson>,salaryHistory: null == salaryHistory ? _self.salaryHistory : salaryHistory // ignore: cast_nullable_to_non_nullable
as List<MentorSalaryItem>,totalPaid: null == totalPaid ? _self.totalPaid : totalPaid // ignore: cast_nullable_to_non_nullable
as num,weeklySchedule: null == weeklySchedule ? _self.weeklySchedule : weeklySchedule // ignore: cast_nullable_to_non_nullable
as List<MentorScheduleItem>,recentActivities: null == recentActivities ? _self.recentActivities : recentActivities // ignore: cast_nullable_to_non_nullable
as List<MentorActivityItem>,
  ));
}
/// Create a copy of MentorDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MentorDashboardStatsCopyWith<$Res> get stats {
  
  return $MentorDashboardStatsCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}


/// Adds pattern-matching-related methods to [MentorDashboard].
extension MentorDashboardPatterns on MentorDashboard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentorDashboard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentorDashboard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentorDashboard value)  $default,){
final _that = this;
switch (_that) {
case _MentorDashboard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentorDashboard value)?  $default,){
final _that = this;
switch (_that) {
case _MentorDashboard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readObject)  MentorDashboardStats stats, @JsonKey(readValue: objectList)  List<MentorDashboardGroup> groups, @JsonKey(readValue: objectList)  List<MentorDashboardLesson> recentLessons, @JsonKey(readValue: objectList)  List<MentorSalaryItem> salaryHistory,  num totalPaid, @JsonKey(readValue: objectList)  List<MentorScheduleItem> weeklySchedule, @JsonKey(readValue: objectList)  List<MentorActivityItem> recentActivities)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentorDashboard() when $default != null:
return $default(_that.stats,_that.groups,_that.recentLessons,_that.salaryHistory,_that.totalPaid,_that.weeklySchedule,_that.recentActivities);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readObject)  MentorDashboardStats stats, @JsonKey(readValue: objectList)  List<MentorDashboardGroup> groups, @JsonKey(readValue: objectList)  List<MentorDashboardLesson> recentLessons, @JsonKey(readValue: objectList)  List<MentorSalaryItem> salaryHistory,  num totalPaid, @JsonKey(readValue: objectList)  List<MentorScheduleItem> weeklySchedule, @JsonKey(readValue: objectList)  List<MentorActivityItem> recentActivities)  $default,) {final _that = this;
switch (_that) {
case _MentorDashboard():
return $default(_that.stats,_that.groups,_that.recentLessons,_that.salaryHistory,_that.totalPaid,_that.weeklySchedule,_that.recentActivities);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: _readObject)  MentorDashboardStats stats, @JsonKey(readValue: objectList)  List<MentorDashboardGroup> groups, @JsonKey(readValue: objectList)  List<MentorDashboardLesson> recentLessons, @JsonKey(readValue: objectList)  List<MentorSalaryItem> salaryHistory,  num totalPaid, @JsonKey(readValue: objectList)  List<MentorScheduleItem> weeklySchedule, @JsonKey(readValue: objectList)  List<MentorActivityItem> recentActivities)?  $default,) {final _that = this;
switch (_that) {
case _MentorDashboard() when $default != null:
return $default(_that.stats,_that.groups,_that.recentLessons,_that.salaryHistory,_that.totalPaid,_that.weeklySchedule,_that.recentActivities);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MentorDashboard implements MentorDashboard {
  const _MentorDashboard({@JsonKey(readValue: _readObject) this.stats = const MentorDashboardStats(), @JsonKey(readValue: objectList)  List<MentorDashboardGroup> groups = const [], @JsonKey(readValue: objectList)  List<MentorDashboardLesson> recentLessons = const [], @JsonKey(readValue: objectList)  List<MentorSalaryItem> salaryHistory = const [], this.totalPaid = 0, @JsonKey(readValue: objectList)  List<MentorScheduleItem> weeklySchedule = const [], @JsonKey(readValue: objectList)  List<MentorActivityItem> recentActivities = const []}): _groups = groups,_recentLessons = recentLessons,_salaryHistory = salaryHistory,_weeklySchedule = weeklySchedule,_recentActivities = recentActivities;
  factory _MentorDashboard.fromJson(Map<String, dynamic> json) => _$MentorDashboardFromJson(json);

@override@JsonKey(readValue: _readObject) final  MentorDashboardStats stats;
 final  List<MentorDashboardGroup> _groups;
@override@JsonKey(readValue: objectList) List<MentorDashboardGroup> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}

 final  List<MentorDashboardLesson> _recentLessons;
@override@JsonKey(readValue: objectList) List<MentorDashboardLesson> get recentLessons {
  if (_recentLessons is EqualUnmodifiableListView) return _recentLessons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentLessons);
}

 final  List<MentorSalaryItem> _salaryHistory;
@override@JsonKey(readValue: objectList) List<MentorSalaryItem> get salaryHistory {
  if (_salaryHistory is EqualUnmodifiableListView) return _salaryHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_salaryHistory);
}

@override@JsonKey() final  num totalPaid;
 final  List<MentorScheduleItem> _weeklySchedule;
@override@JsonKey(readValue: objectList) List<MentorScheduleItem> get weeklySchedule {
  if (_weeklySchedule is EqualUnmodifiableListView) return _weeklySchedule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weeklySchedule);
}

 final  List<MentorActivityItem> _recentActivities;
@override@JsonKey(readValue: objectList) List<MentorActivityItem> get recentActivities {
  if (_recentActivities is EqualUnmodifiableListView) return _recentActivities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentActivities);
}


/// Create a copy of MentorDashboard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentorDashboardCopyWith<_MentorDashboard> get copyWith => __$MentorDashboardCopyWithImpl<_MentorDashboard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentorDashboard&&(identical(other.stats, stats) || other.stats == stats)&&const DeepCollectionEquality().equals(other.groups, _groups)&&const DeepCollectionEquality().equals(other.recentLessons, _recentLessons)&&const DeepCollectionEquality().equals(other.salaryHistory, _salaryHistory)&&(identical(other.totalPaid, totalPaid) || other.totalPaid == totalPaid)&&const DeepCollectionEquality().equals(other.weeklySchedule, _weeklySchedule)&&const DeepCollectionEquality().equals(other.recentActivities, _recentActivities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,stats,const DeepCollectionEquality().hash(_groups),const DeepCollectionEquality().hash(_recentLessons),const DeepCollectionEquality().hash(_salaryHistory),totalPaid,const DeepCollectionEquality().hash(_weeklySchedule),const DeepCollectionEquality().hash(_recentActivities));
}

@override
String toString() {
    return 'MentorDashboard(stats: $stats, groups: $groups, recentLessons: $recentLessons, salaryHistory: $salaryHistory, totalPaid: $totalPaid, weeklySchedule: $weeklySchedule, recentActivities: $recentActivities)';
}


}

/// @nodoc
abstract mixin class _$MentorDashboardCopyWith<$Res> implements $MentorDashboardCopyWith<$Res> {
  factory _$MentorDashboardCopyWith(_MentorDashboard value, $Res Function(_MentorDashboard) _then) = __$MentorDashboardCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: _readObject) MentorDashboardStats stats,@JsonKey(readValue: objectList) List<MentorDashboardGroup> groups,@JsonKey(readValue: objectList) List<MentorDashboardLesson> recentLessons,@JsonKey(readValue: objectList) List<MentorSalaryItem> salaryHistory, num totalPaid,@JsonKey(readValue: objectList) List<MentorScheduleItem> weeklySchedule,@JsonKey(readValue: objectList) List<MentorActivityItem> recentActivities
});


@override $MentorDashboardStatsCopyWith<$Res> get stats;

}
/// @nodoc
class __$MentorDashboardCopyWithImpl<$Res>
    implements _$MentorDashboardCopyWith<$Res> {
  __$MentorDashboardCopyWithImpl(this._self, this._then);

  final _MentorDashboard _self;
  final $Res Function(_MentorDashboard) _then;

/// Create a copy of MentorDashboard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stats = null,Object? groups = null,Object? recentLessons = null,Object? salaryHistory = null,Object? totalPaid = null,Object? weeklySchedule = null,Object? recentActivities = null,}) {
  return _then(_MentorDashboard(
stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as MentorDashboardStats,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<MentorDashboardGroup>,recentLessons: null == recentLessons ? _self._recentLessons : recentLessons // ignore: cast_nullable_to_non_nullable
as List<MentorDashboardLesson>,salaryHistory: null == salaryHistory ? _self._salaryHistory : salaryHistory // ignore: cast_nullable_to_non_nullable
as List<MentorSalaryItem>,totalPaid: null == totalPaid ? _self.totalPaid : totalPaid // ignore: cast_nullable_to_non_nullable
as num,weeklySchedule: null == weeklySchedule ? _self._weeklySchedule : weeklySchedule // ignore: cast_nullable_to_non_nullable
as List<MentorScheduleItem>,recentActivities: null == recentActivities ? _self._recentActivities : recentActivities // ignore: cast_nullable_to_non_nullable
as List<MentorActivityItem>,
  ));
}

/// Create a copy of MentorDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MentorDashboardStatsCopyWith<$Res> get stats {
  
  return $MentorDashboardStatsCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}

// dart format on

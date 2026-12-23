// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cluster_subgroup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClusterSubgroup {

/// The group's id: the same as in `/api/Group/{id}` and `/api/Journal/{id}`.
@JsonKey(defaultValue: 0) int get groupId;@JsonKey(defaultValue: '') String get name;@JsonKey(defaultValue: '') String get subjectName;@JsonKey(defaultValue: 0) int get subjectId;/// All the teachers, the main one first (`nizom-docs/api/clusters.md` §11).
@JsonKey(readValue: _readMentors) List<GroupMentor> get mentors; int? get classroomId; String? get classroomName;/// Kept by the staff's edit form, which would clear it if not sent back.
 String? get description;@JsonKey(fromJson: _parseLessonDays) Set<Weekday> get lessonDays;/// As the server sends it, `HH:mm:ss`.
 String? get lessonStartTime; String? get lessonEndTime;/// The lessons stand on picked dates, not on days of the week.
@JsonKey(name: 'useExplicitLessonDates') bool get byDates;/// The dates of the block are over and no new ones are set. The server says so of a group that
/// was never activated as well, so look at [blockOver].
 bool get scheduleExpired;@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? get status;/// The term of the subgroup, inside the cluster group's one; by dates: the first and the last
/// of them.
@JsonKey(fromJson: parseDate) DateTime? get startDate;@JsonKey(fromJson: parseDate) DateTime? get endDate;@JsonKey(name: 'photoPath', fromJson: fileUrl) String? get imageUrl;
/// Create a copy of ClusterSubgroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClusterSubgroupCopyWith<ClusterSubgroup> get copyWith => _$ClusterSubgroupCopyWithImpl<ClusterSubgroup>(this as ClusterSubgroup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClusterSubgroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClusterSubgroup&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.subjectName, _this.subjectName) || other.subjectName == _this.subjectName)&&(identical(other.subjectId, _this.subjectId) || other.subjectId == _this.subjectId)&&const DeepCollectionEquality().equals(other.mentors, _this.mentors)&&(identical(other.classroomId, _this.classroomId) || other.classroomId == _this.classroomId)&&(identical(other.classroomName, _this.classroomName) || other.classroomName == _this.classroomName)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.lessonDays, _this.lessonDays)&&(identical(other.lessonStartTime, _this.lessonStartTime) || other.lessonStartTime == _this.lessonStartTime)&&(identical(other.lessonEndTime, _this.lessonEndTime) || other.lessonEndTime == _this.lessonEndTime)&&(identical(other.byDates, _this.byDates) || other.byDates == _this.byDates)&&(identical(other.scheduleExpired, _this.scheduleExpired) || other.scheduleExpired == _this.scheduleExpired)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClusterSubgroup;
  return Object.hash(runtimeType,_this.groupId,_this.name,_this.subjectName,_this.subjectId,const DeepCollectionEquality().hash(_this.mentors),_this.classroomId,_this.classroomName,_this.description,const DeepCollectionEquality().hash(_this.lessonDays),_this.lessonStartTime,_this.lessonEndTime,_this.byDates,_this.scheduleExpired,_this.status,_this.startDate,_this.endDate,_this.imageUrl);
}

@override
String toString() {
  final _this = this as ClusterSubgroup;
  return 'ClusterSubgroup(groupId: ${_this.groupId}, name: ${_this.name}, subjectName: ${_this.subjectName}, subjectId: ${_this.subjectId}, mentors: ${_this.mentors}, classroomId: ${_this.classroomId}, classroomName: ${_this.classroomName}, description: ${_this.description}, lessonDays: ${_this.lessonDays}, lessonStartTime: ${_this.lessonStartTime}, lessonEndTime: ${_this.lessonEndTime}, byDates: ${_this.byDates}, scheduleExpired: ${_this.scheduleExpired}, status: ${_this.status}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $ClusterSubgroupCopyWith<$Res>  {
  factory $ClusterSubgroupCopyWith(ClusterSubgroup value, $Res Function(ClusterSubgroup) _then) = _$ClusterSubgroupCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String name,@JsonKey(defaultValue: '') String subjectName,@JsonKey(defaultValue: 0) int subjectId,@JsonKey(readValue: _readMentors) List<GroupMentor> mentors, int? classroomId, String? classroomName, String? description,@JsonKey(fromJson: _parseLessonDays) Set<Weekday> lessonDays, String? lessonStartTime, String? lessonEndTime,@JsonKey(name: 'useExplicitLessonDates') bool byDates, bool scheduleExpired,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,@JsonKey(fromJson: parseDate) DateTime? startDate,@JsonKey(fromJson: parseDate) DateTime? endDate,@JsonKey(name: 'photoPath', fromJson: fileUrl) String? imageUrl
});




}
/// @nodoc
class _$ClusterSubgroupCopyWithImpl<$Res>
    implements $ClusterSubgroupCopyWith<$Res> {
  _$ClusterSubgroupCopyWithImpl(this._self, this._then);

  final ClusterSubgroup _self;
  final $Res Function(ClusterSubgroup) _then;

/// Create a copy of ClusterSubgroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groupId = null,Object? name = null,Object? subjectName = null,Object? subjectId = null,Object? mentors = null,Object? classroomId = freezed,Object? classroomName = freezed,Object? description = freezed,Object? lessonDays = null,Object? lessonStartTime = freezed,Object? lessonEndTime = freezed,Object? byDates = null,Object? scheduleExpired = null,Object? status = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? imageUrl = freezed,}) {
  return _then(ClusterSubgroup(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,subjectName: null == subjectName ? _self.subjectName : subjectName // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as int,mentors: null == mentors ? _self.mentors : mentors // ignore: cast_nullable_to_non_nullable
as List<GroupMentor>,classroomId: freezed == classroomId ? _self.classroomId : classroomId // ignore: cast_nullable_to_non_nullable
as int?,classroomName: freezed == classroomName ? _self.classroomName : classroomName // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,lessonDays: null == lessonDays ? _self.lessonDays : lessonDays // ignore: cast_nullable_to_non_nullable
as Set<Weekday>,lessonStartTime: freezed == lessonStartTime ? _self.lessonStartTime : lessonStartTime // ignore: cast_nullable_to_non_nullable
as String?,lessonEndTime: freezed == lessonEndTime ? _self.lessonEndTime : lessonEndTime // ignore: cast_nullable_to_non_nullable
as String?,byDates: null == byDates ? _self.byDates : byDates // ignore: cast_nullable_to_non_nullable
as bool,scheduleExpired: null == scheduleExpired ? _self.scheduleExpired : scheduleExpired // ignore: cast_nullable_to_non_nullable
as bool,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupStatus?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClusterSubgroup].
extension ClusterSubgroupPatterns on ClusterSubgroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClusterSubgroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClusterSubgroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClusterSubgroup value)  $default,){
final _that = this;
switch (_that) {
case _ClusterSubgroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClusterSubgroup value)?  $default,){
final _that = this;
switch (_that) {
case _ClusterSubgroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String name, @JsonKey(defaultValue: '')  String subjectName, @JsonKey(defaultValue: 0)  int subjectId, @JsonKey(readValue: _readMentors)  List<GroupMentor> mentors,  int? classroomId,  String? classroomName,  String? description, @JsonKey(fromJson: _parseLessonDays)  Set<Weekday> lessonDays,  String? lessonStartTime,  String? lessonEndTime, @JsonKey(name: 'useExplicitLessonDates')  bool byDates,  bool scheduleExpired, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(fromJson: parseDate)  DateTime? startDate, @JsonKey(fromJson: parseDate)  DateTime? endDate, @JsonKey(name: 'photoPath', fromJson: fileUrl)  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClusterSubgroup() when $default != null:
return $default(_that.groupId,_that.name,_that.subjectName,_that.subjectId,_that.mentors,_that.classroomId,_that.classroomName,_that.description,_that.lessonDays,_that.lessonStartTime,_that.lessonEndTime,_that.byDates,_that.scheduleExpired,_that.status,_that.startDate,_that.endDate,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String name, @JsonKey(defaultValue: '')  String subjectName, @JsonKey(defaultValue: 0)  int subjectId, @JsonKey(readValue: _readMentors)  List<GroupMentor> mentors,  int? classroomId,  String? classroomName,  String? description, @JsonKey(fromJson: _parseLessonDays)  Set<Weekday> lessonDays,  String? lessonStartTime,  String? lessonEndTime, @JsonKey(name: 'useExplicitLessonDates')  bool byDates,  bool scheduleExpired, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(fromJson: parseDate)  DateTime? startDate, @JsonKey(fromJson: parseDate)  DateTime? endDate, @JsonKey(name: 'photoPath', fromJson: fileUrl)  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _ClusterSubgroup():
return $default(_that.groupId,_that.name,_that.subjectName,_that.subjectId,_that.mentors,_that.classroomId,_that.classroomName,_that.description,_that.lessonDays,_that.lessonStartTime,_that.lessonEndTime,_that.byDates,_that.scheduleExpired,_that.status,_that.startDate,_that.endDate,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String name, @JsonKey(defaultValue: '')  String subjectName, @JsonKey(defaultValue: 0)  int subjectId, @JsonKey(readValue: _readMentors)  List<GroupMentor> mentors,  int? classroomId,  String? classroomName,  String? description, @JsonKey(fromJson: _parseLessonDays)  Set<Weekday> lessonDays,  String? lessonStartTime,  String? lessonEndTime, @JsonKey(name: 'useExplicitLessonDates')  bool byDates,  bool scheduleExpired, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(fromJson: parseDate)  DateTime? startDate, @JsonKey(fromJson: parseDate)  DateTime? endDate, @JsonKey(name: 'photoPath', fromJson: fileUrl)  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _ClusterSubgroup() when $default != null:
return $default(_that.groupId,_that.name,_that.subjectName,_that.subjectId,_that.mentors,_that.classroomId,_that.classroomName,_that.description,_that.lessonDays,_that.lessonStartTime,_that.lessonEndTime,_that.byDates,_that.scheduleExpired,_that.status,_that.startDate,_that.endDate,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ClusterSubgroup extends ClusterSubgroup {
  const _ClusterSubgroup({@JsonKey(defaultValue: 0) required this.groupId, @JsonKey(defaultValue: '') required this.name, @JsonKey(defaultValue: '') required this.subjectName, @JsonKey(defaultValue: 0) required this.subjectId, @JsonKey(readValue: _readMentors)  List<GroupMentor> mentors = const [], this.classroomId, this.classroomName, this.description, @JsonKey(fromJson: _parseLessonDays)  Set<Weekday> lessonDays = const {}, this.lessonStartTime, this.lessonEndTime, @JsonKey(name: 'useExplicitLessonDates') this.byDates = false, this.scheduleExpired = false, @JsonKey(fromJson: GroupStatus.fromValue) this.status, @JsonKey(fromJson: parseDate) this.startDate, @JsonKey(fromJson: parseDate) this.endDate, @JsonKey(name: 'photoPath', fromJson: fileUrl) this.imageUrl}): _mentors = mentors,_lessonDays = lessonDays,super._();
  factory _ClusterSubgroup.fromJson(Map<String, dynamic> json) => _$ClusterSubgroupFromJson(json);

/// The group's id: the same as in `/api/Group/{id}` and `/api/Journal/{id}`.
@override@JsonKey(defaultValue: 0) final  int groupId;
@override@JsonKey(defaultValue: '') final  String name;
@override@JsonKey(defaultValue: '') final  String subjectName;
@override@JsonKey(defaultValue: 0) final  int subjectId;
/// All the teachers, the main one first (`nizom-docs/api/clusters.md` §11).
 final  List<GroupMentor> _mentors;
/// All the teachers, the main one first (`nizom-docs/api/clusters.md` §11).
@override@JsonKey(readValue: _readMentors) List<GroupMentor> get mentors {
  if (_mentors is EqualUnmodifiableListView) return _mentors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mentors);
}

@override final  int? classroomId;
@override final  String? classroomName;
/// Kept by the staff's edit form, which would clear it if not sent back.
@override final  String? description;
 final  Set<Weekday> _lessonDays;
@override@JsonKey(fromJson: _parseLessonDays) Set<Weekday> get lessonDays {
  if (_lessonDays is EqualUnmodifiableSetView) return _lessonDays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_lessonDays);
}

/// As the server sends it, `HH:mm:ss`.
@override final  String? lessonStartTime;
@override final  String? lessonEndTime;
/// The lessons stand on picked dates, not on days of the week.
@override@JsonKey(name: 'useExplicitLessonDates') final  bool byDates;
/// The dates of the block are over and no new ones are set. The server says so of a group that
/// was never activated as well, so look at [blockOver].
@override@JsonKey() final  bool scheduleExpired;
@override@JsonKey(fromJson: GroupStatus.fromValue) final  GroupStatus? status;
/// The term of the subgroup, inside the cluster group's one; by dates: the first and the last
/// of them.
@override@JsonKey(fromJson: parseDate) final  DateTime? startDate;
@override@JsonKey(fromJson: parseDate) final  DateTime? endDate;
@override@JsonKey(name: 'photoPath', fromJson: fileUrl) final  String? imageUrl;

/// Create a copy of ClusterSubgroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClusterSubgroupCopyWith<_ClusterSubgroup> get copyWith => __$ClusterSubgroupCopyWithImpl<_ClusterSubgroup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClusterSubgroup&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.name, name) || other.name == name)&&(identical(other.subjectName, subjectName) || other.subjectName == subjectName)&&(identical(other.subjectId, subjectId) || other.subjectId == subjectId)&&const DeepCollectionEquality().equals(other.mentors, _mentors)&&(identical(other.classroomId, classroomId) || other.classroomId == classroomId)&&(identical(other.classroomName, classroomName) || other.classroomName == classroomName)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.lessonDays, _lessonDays)&&(identical(other.lessonStartTime, lessonStartTime) || other.lessonStartTime == lessonStartTime)&&(identical(other.lessonEndTime, lessonEndTime) || other.lessonEndTime == lessonEndTime)&&(identical(other.byDates, byDates) || other.byDates == byDates)&&(identical(other.scheduleExpired, scheduleExpired) || other.scheduleExpired == scheduleExpired)&&(identical(other.status, status) || other.status == status)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,groupId,name,subjectName,subjectId,const DeepCollectionEquality().hash(_mentors),classroomId,classroomName,description,const DeepCollectionEquality().hash(_lessonDays),lessonStartTime,lessonEndTime,byDates,scheduleExpired,status,startDate,endDate,imageUrl);
}

@override
String toString() {
    return 'ClusterSubgroup(groupId: $groupId, name: $name, subjectName: $subjectName, subjectId: $subjectId, mentors: $mentors, classroomId: $classroomId, classroomName: $classroomName, description: $description, lessonDays: $lessonDays, lessonStartTime: $lessonStartTime, lessonEndTime: $lessonEndTime, byDates: $byDates, scheduleExpired: $scheduleExpired, status: $status, startDate: $startDate, endDate: $endDate, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$ClusterSubgroupCopyWith<$Res> implements $ClusterSubgroupCopyWith<$Res> {
  factory _$ClusterSubgroupCopyWith(_ClusterSubgroup value, $Res Function(_ClusterSubgroup) _then) = __$ClusterSubgroupCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String name,@JsonKey(defaultValue: '') String subjectName,@JsonKey(defaultValue: 0) int subjectId,@JsonKey(readValue: _readMentors) List<GroupMentor> mentors, int? classroomId, String? classroomName, String? description,@JsonKey(fromJson: _parseLessonDays) Set<Weekday> lessonDays, String? lessonStartTime, String? lessonEndTime,@JsonKey(name: 'useExplicitLessonDates') bool byDates, bool scheduleExpired,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,@JsonKey(fromJson: parseDate) DateTime? startDate,@JsonKey(fromJson: parseDate) DateTime? endDate,@JsonKey(name: 'photoPath', fromJson: fileUrl) String? imageUrl
});




}
/// @nodoc
class __$ClusterSubgroupCopyWithImpl<$Res>
    implements _$ClusterSubgroupCopyWith<$Res> {
  __$ClusterSubgroupCopyWithImpl(this._self, this._then);

  final _ClusterSubgroup _self;
  final $Res Function(_ClusterSubgroup) _then;

/// Create a copy of ClusterSubgroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groupId = null,Object? name = null,Object? subjectName = null,Object? subjectId = null,Object? mentors = null,Object? classroomId = freezed,Object? classroomName = freezed,Object? description = freezed,Object? lessonDays = null,Object? lessonStartTime = freezed,Object? lessonEndTime = freezed,Object? byDates = null,Object? scheduleExpired = null,Object? status = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? imageUrl = freezed,}) {
  return _then(_ClusterSubgroup(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,subjectName: null == subjectName ? _self.subjectName : subjectName // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as int,mentors: null == mentors ? _self._mentors : mentors // ignore: cast_nullable_to_non_nullable
as List<GroupMentor>,classroomId: freezed == classroomId ? _self.classroomId : classroomId // ignore: cast_nullable_to_non_nullable
as int?,classroomName: freezed == classroomName ? _self.classroomName : classroomName // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,lessonDays: null == lessonDays ? _self._lessonDays : lessonDays // ignore: cast_nullable_to_non_nullable
as Set<Weekday>,lessonStartTime: freezed == lessonStartTime ? _self.lessonStartTime : lessonStartTime // ignore: cast_nullable_to_non_nullable
as String?,lessonEndTime: freezed == lessonEndTime ? _self.lessonEndTime : lessonEndTime // ignore: cast_nullable_to_non_nullable
as String?,byDates: null == byDates ? _self.byDates : byDates // ignore: cast_nullable_to_non_nullable
as bool,scheduleExpired: null == scheduleExpired ? _self.scheduleExpired : scheduleExpired // ignore: cast_nullable_to_non_nullable
as bool,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupStatus?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GroupMentor {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get fullName;
/// Create a copy of GroupMentor
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupMentorCopyWith<GroupMentor> get copyWith => _$GroupMentorCopyWithImpl<GroupMentor>(this as GroupMentor, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupMentor;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupMentor&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GroupMentor;
  return Object.hash(runtimeType,_this.id,_this.fullName);
}

@override
String toString() {
  final _this = this as GroupMentor;
  return 'GroupMentor(id: ${_this.id}, fullName: ${_this.fullName})';
}


}

/// @nodoc
abstract mixin class $GroupMentorCopyWith<$Res>  {
  factory $GroupMentorCopyWith(GroupMentor value, $Res Function(GroupMentor) _then) = _$GroupMentorCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName
});




}
/// @nodoc
class _$GroupMentorCopyWithImpl<$Res>
    implements $GroupMentorCopyWith<$Res> {
  _$GroupMentorCopyWithImpl(this._self, this._then);

  final GroupMentor _self;
  final $Res Function(GroupMentor) _then;

/// Create a copy of GroupMentor
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,}) {
  return _then(GroupMentor(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupMentor].
extension GroupMentorPatterns on GroupMentor {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupMentor value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupMentor() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupMentor value)  $default,){
final _that = this;
switch (_that) {
case _GroupMentor():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupMentor value)?  $default,){
final _that = this;
switch (_that) {
case _GroupMentor() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupMentor() when $default != null:
return $default(_that.id,_that.fullName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName)  $default,) {final _that = this;
switch (_that) {
case _GroupMentor():
return $default(_that.id,_that.fullName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName)?  $default,) {final _that = this;
switch (_that) {
case _GroupMentor() when $default != null:
return $default(_that.id,_that.fullName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _GroupMentor implements GroupMentor {
  const _GroupMentor({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.fullName});
  factory _GroupMentor.fromJson(Map<String, dynamic> json) => _$GroupMentorFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String fullName;

/// Create a copy of GroupMentor
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupMentorCopyWith<_GroupMentor> get copyWith => __$GroupMentorCopyWithImpl<_GroupMentor>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupMentor&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName);
}

@override
String toString() {
    return 'GroupMentor(id: $id, fullName: $fullName)';
}


}

/// @nodoc
abstract mixin class _$GroupMentorCopyWith<$Res> implements $GroupMentorCopyWith<$Res> {
  factory _$GroupMentorCopyWith(_GroupMentor value, $Res Function(_GroupMentor) _then) = __$GroupMentorCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName
});




}
/// @nodoc
class __$GroupMentorCopyWithImpl<$Res>
    implements _$GroupMentorCopyWith<$Res> {
  __$GroupMentorCopyWithImpl(this._self, this._then);

  final _GroupMentor _self;
  final $Res Function(_GroupMentor) _then;

/// Create a copy of GroupMentor
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,}) {
  return _then(_GroupMentor(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$GroupClassroom {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get name;@JsonKey(defaultValue: 0) int get capacity;
/// Create a copy of GroupClassroom
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupClassroomCopyWith<GroupClassroom> get copyWith => _$GroupClassroomCopyWithImpl<GroupClassroom>(this as GroupClassroom, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupClassroom;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupClassroom&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.capacity, _this.capacity) || other.capacity == _this.capacity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GroupClassroom;
  return Object.hash(runtimeType,_this.id,_this.name,_this.capacity);
}

@override
String toString() {
  final _this = this as GroupClassroom;
  return 'GroupClassroom(id: ${_this.id}, name: ${_this.name}, capacity: ${_this.capacity})';
}


}

/// @nodoc
abstract mixin class $GroupClassroomCopyWith<$Res>  {
  factory $GroupClassroomCopyWith(GroupClassroom value, $Res Function(GroupClassroom) _then) = _$GroupClassroomCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String name,@JsonKey(defaultValue: 0) int capacity
});




}
/// @nodoc
class _$GroupClassroomCopyWithImpl<$Res>
    implements $GroupClassroomCopyWith<$Res> {
  _$GroupClassroomCopyWithImpl(this._self, this._then);

  final GroupClassroom _self;
  final $Res Function(GroupClassroom) _then;

/// Create a copy of GroupClassroom
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? capacity = null,}) {
  return _then(GroupClassroom(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupClassroom].
extension GroupClassroomPatterns on GroupClassroom {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupClassroom value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupClassroom() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupClassroom value)  $default,){
final _that = this;
switch (_that) {
case _GroupClassroom():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupClassroom value)?  $default,){
final _that = this;
switch (_that) {
case _GroupClassroom() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(defaultValue: 0)  int capacity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupClassroom() when $default != null:
return $default(_that.id,_that.name,_that.capacity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(defaultValue: 0)  int capacity)  $default,) {final _that = this;
switch (_that) {
case _GroupClassroom():
return $default(_that.id,_that.name,_that.capacity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(defaultValue: 0)  int capacity)?  $default,) {final _that = this;
switch (_that) {
case _GroupClassroom() when $default != null:
return $default(_that.id,_that.name,_that.capacity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _GroupClassroom implements GroupClassroom {
  const _GroupClassroom({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.name, @JsonKey(defaultValue: 0) required this.capacity});
  factory _GroupClassroom.fromJson(Map<String, dynamic> json) => _$GroupClassroomFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String name;
@override@JsonKey(defaultValue: 0) final  int capacity;

/// Create a copy of GroupClassroom
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupClassroomCopyWith<_GroupClassroom> get copyWith => __$GroupClassroomCopyWithImpl<_GroupClassroom>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupClassroom&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.capacity, capacity) || other.capacity == capacity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,capacity);
}

@override
String toString() {
    return 'GroupClassroom(id: $id, name: $name, capacity: $capacity)';
}


}

/// @nodoc
abstract mixin class _$GroupClassroomCopyWith<$Res> implements $GroupClassroomCopyWith<$Res> {
  factory _$GroupClassroomCopyWith(_GroupClassroom value, $Res Function(_GroupClassroom) _then) = __$GroupClassroomCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String name,@JsonKey(defaultValue: 0) int capacity
});




}
/// @nodoc
class __$GroupClassroomCopyWithImpl<$Res>
    implements _$GroupClassroomCopyWith<$Res> {
  __$GroupClassroomCopyWithImpl(this._self, this._then);

  final _GroupClassroom _self;
  final $Res Function(_GroupClassroom) _then;

/// Create a copy of GroupClassroom
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? capacity = null,}) {
  return _then(_GroupClassroom(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Group {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get name;@JsonKey(fromJson: _parseMentor) GroupMentor get mentor;@JsonKey(fromJson: _parseLessonDays) Set<Weekday> get lessonDays;@JsonKey(fromJson: shortTime) String get lessonStartTime;@JsonKey(fromJson: shortTime) String get lessonEndTime;@JsonKey(defaultValue: 0) int get currentWeek;@JsonKey(defaultValue: 0) int get totalWeeks;/// For a cluster subgroup this is the whole cluster group's roster.
@JsonKey(defaultValue: 0) int get currentStudentsCount;@JsonKey(defaultValue: false) bool get isCluster;@JsonKey(fromJson: nonEmptyString) String? get description;@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? get status;@JsonKey(fromJson: parseDate) DateTime? get startDate;@JsonKey(fromJson: parseDate) DateTime? get endDate;/// The group was activated (lessons and payments run). A new group is not.
 bool get started;/// The day payment periods count from (`group-activation.md` §8); `null` — from the activation.
@JsonKey(fromJson: parseDate) DateTime? get billingStartDate;/// What the group pays for now and when the next payment is; only `GET /api/Group/{id}` sends it.
@JsonKey(fromJson: _parseBilling) GroupBilling? get billingPeriod;/// The term in whole months (`group-activation.md` §9).
@JsonKey(fromJson: looseInt) int? get durationMonth;/// `null` for a cluster subgroup (it hangs off a cluster, not a course).
@JsonKey(readValue: _readCourseName) String? get courseName;/// `course.id`; `null` for a cluster subgroup. The edit form starts from it.
@JsonKey(readValue: _readCourseId, fromJson: looseInt) int? get courseId; String? get clusterGroupName;/// The cluster group (cohort) of a subgroup; `null` for a course group.
 int? get clusterGroupId;@JsonKey(name: 'imagePath', fromJson: fileUrl) String? get imageUrl;@JsonKey(fromJson: _parseClassroom) GroupClassroom? get classroom;
/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupCopyWith<Group> get copyWith => _$GroupCopyWithImpl<Group>(this as Group, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Group;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Group&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.mentor, _this.mentor) || other.mentor == _this.mentor)&&const DeepCollectionEquality().equals(other.lessonDays, _this.lessonDays)&&(identical(other.lessonStartTime, _this.lessonStartTime) || other.lessonStartTime == _this.lessonStartTime)&&(identical(other.lessonEndTime, _this.lessonEndTime) || other.lessonEndTime == _this.lessonEndTime)&&(identical(other.currentWeek, _this.currentWeek) || other.currentWeek == _this.currentWeek)&&(identical(other.totalWeeks, _this.totalWeeks) || other.totalWeeks == _this.totalWeeks)&&(identical(other.currentStudentsCount, _this.currentStudentsCount) || other.currentStudentsCount == _this.currentStudentsCount)&&(identical(other.isCluster, _this.isCluster) || other.isCluster == _this.isCluster)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.started, _this.started) || other.started == _this.started)&&(identical(other.billingStartDate, _this.billingStartDate) || other.billingStartDate == _this.billingStartDate)&&(identical(other.billingPeriod, _this.billingPeriod) || other.billingPeriod == _this.billingPeriod)&&(identical(other.durationMonth, _this.durationMonth) || other.durationMonth == _this.durationMonth)&&(identical(other.courseName, _this.courseName) || other.courseName == _this.courseName)&&(identical(other.courseId, _this.courseId) || other.courseId == _this.courseId)&&(identical(other.clusterGroupName, _this.clusterGroupName) || other.clusterGroupName == _this.clusterGroupName)&&(identical(other.clusterGroupId, _this.clusterGroupId) || other.clusterGroupId == _this.clusterGroupId)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.classroom, _this.classroom) || other.classroom == _this.classroom));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Group;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.mentor,const DeepCollectionEquality().hash(_this.lessonDays),_this.lessonStartTime,_this.lessonEndTime,_this.currentWeek,_this.totalWeeks,_this.currentStudentsCount,_this.isCluster,_this.description,_this.status,_this.startDate,_this.endDate,_this.started,_this.billingStartDate,_this.billingPeriod,_this.durationMonth,_this.courseName,_this.courseId,_this.clusterGroupName,_this.clusterGroupId,_this.imageUrl,_this.classroom]);
}

@override
String toString() {
  final _this = this as Group;
  return 'Group(id: ${_this.id}, name: ${_this.name}, mentor: ${_this.mentor}, lessonDays: ${_this.lessonDays}, lessonStartTime: ${_this.lessonStartTime}, lessonEndTime: ${_this.lessonEndTime}, currentWeek: ${_this.currentWeek}, totalWeeks: ${_this.totalWeeks}, currentStudentsCount: ${_this.currentStudentsCount}, isCluster: ${_this.isCluster}, description: ${_this.description}, status: ${_this.status}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, started: ${_this.started}, billingStartDate: ${_this.billingStartDate}, billingPeriod: ${_this.billingPeriod}, durationMonth: ${_this.durationMonth}, courseName: ${_this.courseName}, courseId: ${_this.courseId}, clusterGroupName: ${_this.clusterGroupName}, clusterGroupId: ${_this.clusterGroupId}, imageUrl: ${_this.imageUrl}, classroom: ${_this.classroom})';
}


}

/// @nodoc
abstract mixin class $GroupCopyWith<$Res>  {
  factory $GroupCopyWith(Group value, $Res Function(Group) _then) = _$GroupCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String name,@JsonKey(fromJson: _parseMentor) GroupMentor mentor,@JsonKey(fromJson: _parseLessonDays) Set<Weekday> lessonDays,@JsonKey(fromJson: shortTime) String lessonStartTime,@JsonKey(fromJson: shortTime) String lessonEndTime,@JsonKey(defaultValue: 0) int currentWeek,@JsonKey(defaultValue: 0) int totalWeeks,@JsonKey(defaultValue: 0) int currentStudentsCount,@JsonKey(defaultValue: false) bool isCluster,@JsonKey(fromJson: nonEmptyString) String? description,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,@JsonKey(fromJson: parseDate) DateTime? startDate,@JsonKey(fromJson: parseDate) DateTime? endDate, bool started,@JsonKey(fromJson: parseDate) DateTime? billingStartDate,@JsonKey(fromJson: _parseBilling) GroupBilling? billingPeriod,@JsonKey(fromJson: looseInt) int? durationMonth,@JsonKey(readValue: _readCourseName) String? courseName,@JsonKey(readValue: _readCourseId, fromJson: looseInt) int? courseId, String? clusterGroupName, int? clusterGroupId,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(fromJson: _parseClassroom) GroupClassroom? classroom
});


$GroupMentorCopyWith<$Res> get mentor;$GroupBillingCopyWith<$Res>? get billingPeriod;$GroupClassroomCopyWith<$Res>? get classroom;

}
/// @nodoc
class _$GroupCopyWithImpl<$Res>
    implements $GroupCopyWith<$Res> {
  _$GroupCopyWithImpl(this._self, this._then);

  final Group _self;
  final $Res Function(Group) _then;

/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? mentor = null,Object? lessonDays = null,Object? lessonStartTime = null,Object? lessonEndTime = null,Object? currentWeek = null,Object? totalWeeks = null,Object? currentStudentsCount = null,Object? isCluster = null,Object? description = freezed,Object? status = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? started = null,Object? billingStartDate = freezed,Object? billingPeriod = freezed,Object? durationMonth = freezed,Object? courseName = freezed,Object? courseId = freezed,Object? clusterGroupName = freezed,Object? clusterGroupId = freezed,Object? imageUrl = freezed,Object? classroom = freezed,}) {
  return _then(Group(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mentor: null == mentor ? _self.mentor : mentor // ignore: cast_nullable_to_non_nullable
as GroupMentor,lessonDays: null == lessonDays ? _self.lessonDays : lessonDays // ignore: cast_nullable_to_non_nullable
as Set<Weekday>,lessonStartTime: null == lessonStartTime ? _self.lessonStartTime : lessonStartTime // ignore: cast_nullable_to_non_nullable
as String,lessonEndTime: null == lessonEndTime ? _self.lessonEndTime : lessonEndTime // ignore: cast_nullable_to_non_nullable
as String,currentWeek: null == currentWeek ? _self.currentWeek : currentWeek // ignore: cast_nullable_to_non_nullable
as int,totalWeeks: null == totalWeeks ? _self.totalWeeks : totalWeeks // ignore: cast_nullable_to_non_nullable
as int,currentStudentsCount: null == currentStudentsCount ? _self.currentStudentsCount : currentStudentsCount // ignore: cast_nullable_to_non_nullable
as int,isCluster: null == isCluster ? _self.isCluster : isCluster // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupStatus?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,started: null == started ? _self.started : started // ignore: cast_nullable_to_non_nullable
as bool,billingStartDate: freezed == billingStartDate ? _self.billingStartDate : billingStartDate // ignore: cast_nullable_to_non_nullable
as DateTime?,billingPeriod: freezed == billingPeriod ? _self.billingPeriod : billingPeriod // ignore: cast_nullable_to_non_nullable
as GroupBilling?,durationMonth: freezed == durationMonth ? _self.durationMonth : durationMonth // ignore: cast_nullable_to_non_nullable
as int?,courseName: freezed == courseName ? _self.courseName : courseName // ignore: cast_nullable_to_non_nullable
as String?,courseId: freezed == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupName: freezed == clusterGroupName ? _self.clusterGroupName : clusterGroupName // ignore: cast_nullable_to_non_nullable
as String?,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,classroom: freezed == classroom ? _self.classroom : classroom // ignore: cast_nullable_to_non_nullable
as GroupClassroom?,
  ));
}
/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupMentorCopyWith<$Res> get mentor {
  
  return $GroupMentorCopyWith<$Res>(_self.mentor, (value) {
    return _then(_self.copyWith(mentor: value));
  });
}/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupBillingCopyWith<$Res>? get billingPeriod {
    if (_self.billingPeriod == null) {
    return null;
  }

  return $GroupBillingCopyWith<$Res>(_self.billingPeriod!, (value) {
    return _then(_self.copyWith(billingPeriod: value));
  });
}/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupClassroomCopyWith<$Res>? get classroom {
    if (_self.classroom == null) {
    return null;
  }

  return $GroupClassroomCopyWith<$Res>(_self.classroom!, (value) {
    return _then(_self.copyWith(classroom: value));
  });
}
}


/// Adds pattern-matching-related methods to [Group].
extension GroupPatterns on Group {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Group value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Group() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Group value)  $default,){
final _that = this;
switch (_that) {
case _Group():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Group value)?  $default,){
final _that = this;
switch (_that) {
case _Group() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(fromJson: _parseMentor)  GroupMentor mentor, @JsonKey(fromJson: _parseLessonDays)  Set<Weekday> lessonDays, @JsonKey(fromJson: shortTime)  String lessonStartTime, @JsonKey(fromJson: shortTime)  String lessonEndTime, @JsonKey(defaultValue: 0)  int currentWeek, @JsonKey(defaultValue: 0)  int totalWeeks, @JsonKey(defaultValue: 0)  int currentStudentsCount, @JsonKey(defaultValue: false)  bool isCluster, @JsonKey(fromJson: nonEmptyString)  String? description, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(fromJson: parseDate)  DateTime? startDate, @JsonKey(fromJson: parseDate)  DateTime? endDate,  bool started, @JsonKey(fromJson: parseDate)  DateTime? billingStartDate, @JsonKey(fromJson: _parseBilling)  GroupBilling? billingPeriod, @JsonKey(fromJson: looseInt)  int? durationMonth, @JsonKey(readValue: _readCourseName)  String? courseName, @JsonKey(readValue: _readCourseId, fromJson: looseInt)  int? courseId,  String? clusterGroupName,  int? clusterGroupId, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: _parseClassroom)  GroupClassroom? classroom)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Group() when $default != null:
return $default(_that.id,_that.name,_that.mentor,_that.lessonDays,_that.lessonStartTime,_that.lessonEndTime,_that.currentWeek,_that.totalWeeks,_that.currentStudentsCount,_that.isCluster,_that.description,_that.status,_that.startDate,_that.endDate,_that.started,_that.billingStartDate,_that.billingPeriod,_that.durationMonth,_that.courseName,_that.courseId,_that.clusterGroupName,_that.clusterGroupId,_that.imageUrl,_that.classroom);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(fromJson: _parseMentor)  GroupMentor mentor, @JsonKey(fromJson: _parseLessonDays)  Set<Weekday> lessonDays, @JsonKey(fromJson: shortTime)  String lessonStartTime, @JsonKey(fromJson: shortTime)  String lessonEndTime, @JsonKey(defaultValue: 0)  int currentWeek, @JsonKey(defaultValue: 0)  int totalWeeks, @JsonKey(defaultValue: 0)  int currentStudentsCount, @JsonKey(defaultValue: false)  bool isCluster, @JsonKey(fromJson: nonEmptyString)  String? description, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(fromJson: parseDate)  DateTime? startDate, @JsonKey(fromJson: parseDate)  DateTime? endDate,  bool started, @JsonKey(fromJson: parseDate)  DateTime? billingStartDate, @JsonKey(fromJson: _parseBilling)  GroupBilling? billingPeriod, @JsonKey(fromJson: looseInt)  int? durationMonth, @JsonKey(readValue: _readCourseName)  String? courseName, @JsonKey(readValue: _readCourseId, fromJson: looseInt)  int? courseId,  String? clusterGroupName,  int? clusterGroupId, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: _parseClassroom)  GroupClassroom? classroom)  $default,) {final _that = this;
switch (_that) {
case _Group():
return $default(_that.id,_that.name,_that.mentor,_that.lessonDays,_that.lessonStartTime,_that.lessonEndTime,_that.currentWeek,_that.totalWeeks,_that.currentStudentsCount,_that.isCluster,_that.description,_that.status,_that.startDate,_that.endDate,_that.started,_that.billingStartDate,_that.billingPeriod,_that.durationMonth,_that.courseName,_that.courseId,_that.clusterGroupName,_that.clusterGroupId,_that.imageUrl,_that.classroom);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(fromJson: _parseMentor)  GroupMentor mentor, @JsonKey(fromJson: _parseLessonDays)  Set<Weekday> lessonDays, @JsonKey(fromJson: shortTime)  String lessonStartTime, @JsonKey(fromJson: shortTime)  String lessonEndTime, @JsonKey(defaultValue: 0)  int currentWeek, @JsonKey(defaultValue: 0)  int totalWeeks, @JsonKey(defaultValue: 0)  int currentStudentsCount, @JsonKey(defaultValue: false)  bool isCluster, @JsonKey(fromJson: nonEmptyString)  String? description, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(fromJson: parseDate)  DateTime? startDate, @JsonKey(fromJson: parseDate)  DateTime? endDate,  bool started, @JsonKey(fromJson: parseDate)  DateTime? billingStartDate, @JsonKey(fromJson: _parseBilling)  GroupBilling? billingPeriod, @JsonKey(fromJson: looseInt)  int? durationMonth, @JsonKey(readValue: _readCourseName)  String? courseName, @JsonKey(readValue: _readCourseId, fromJson: looseInt)  int? courseId,  String? clusterGroupName,  int? clusterGroupId, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: _parseClassroom)  GroupClassroom? classroom)?  $default,) {final _that = this;
switch (_that) {
case _Group() when $default != null:
return $default(_that.id,_that.name,_that.mentor,_that.lessonDays,_that.lessonStartTime,_that.lessonEndTime,_that.currentWeek,_that.totalWeeks,_that.currentStudentsCount,_that.isCluster,_that.description,_that.status,_that.startDate,_that.endDate,_that.started,_that.billingStartDate,_that.billingPeriod,_that.durationMonth,_that.courseName,_that.courseId,_that.clusterGroupName,_that.clusterGroupId,_that.imageUrl,_that.classroom);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _Group extends Group {
  const _Group({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.name, @JsonKey(fromJson: _parseMentor) required this.mentor, @JsonKey(fromJson: _parseLessonDays) required  Set<Weekday> lessonDays, @JsonKey(fromJson: shortTime) required this.lessonStartTime, @JsonKey(fromJson: shortTime) required this.lessonEndTime, @JsonKey(defaultValue: 0) required this.currentWeek, @JsonKey(defaultValue: 0) required this.totalWeeks, @JsonKey(defaultValue: 0) required this.currentStudentsCount, @JsonKey(defaultValue: false) required this.isCluster, @JsonKey(fromJson: nonEmptyString) this.description, @JsonKey(fromJson: GroupStatus.fromValue) this.status, @JsonKey(fromJson: parseDate) this.startDate, @JsonKey(fromJson: parseDate) this.endDate, this.started = false, @JsonKey(fromJson: parseDate) this.billingStartDate, @JsonKey(fromJson: _parseBilling) this.billingPeriod, @JsonKey(fromJson: looseInt) this.durationMonth, @JsonKey(readValue: _readCourseName) this.courseName, @JsonKey(readValue: _readCourseId, fromJson: looseInt) this.courseId, this.clusterGroupName, this.clusterGroupId, @JsonKey(name: 'imagePath', fromJson: fileUrl) this.imageUrl, @JsonKey(fromJson: _parseClassroom) this.classroom}): _lessonDays = lessonDays,super._();
  factory _Group.fromJson(Map<String, dynamic> json) => _$GroupFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String name;
@override@JsonKey(fromJson: _parseMentor) final  GroupMentor mentor;
 final  Set<Weekday> _lessonDays;
@override@JsonKey(fromJson: _parseLessonDays) Set<Weekday> get lessonDays {
  if (_lessonDays is EqualUnmodifiableSetView) return _lessonDays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_lessonDays);
}

@override@JsonKey(fromJson: shortTime) final  String lessonStartTime;
@override@JsonKey(fromJson: shortTime) final  String lessonEndTime;
@override@JsonKey(defaultValue: 0) final  int currentWeek;
@override@JsonKey(defaultValue: 0) final  int totalWeeks;
/// For a cluster subgroup this is the whole cluster group's roster.
@override@JsonKey(defaultValue: 0) final  int currentStudentsCount;
@override@JsonKey(defaultValue: false) final  bool isCluster;
@override@JsonKey(fromJson: nonEmptyString) final  String? description;
@override@JsonKey(fromJson: GroupStatus.fromValue) final  GroupStatus? status;
@override@JsonKey(fromJson: parseDate) final  DateTime? startDate;
@override@JsonKey(fromJson: parseDate) final  DateTime? endDate;
/// The group was activated (lessons and payments run). A new group is not.
@override@JsonKey() final  bool started;
/// The day payment periods count from (`group-activation.md` §8); `null` — from the activation.
@override@JsonKey(fromJson: parseDate) final  DateTime? billingStartDate;
/// What the group pays for now and when the next payment is; only `GET /api/Group/{id}` sends it.
@override@JsonKey(fromJson: _parseBilling) final  GroupBilling? billingPeriod;
/// The term in whole months (`group-activation.md` §9).
@override@JsonKey(fromJson: looseInt) final  int? durationMonth;
/// `null` for a cluster subgroup (it hangs off a cluster, not a course).
@override@JsonKey(readValue: _readCourseName) final  String? courseName;
/// `course.id`; `null` for a cluster subgroup. The edit form starts from it.
@override@JsonKey(readValue: _readCourseId, fromJson: looseInt) final  int? courseId;
@override final  String? clusterGroupName;
/// The cluster group (cohort) of a subgroup; `null` for a course group.
@override final  int? clusterGroupId;
@override@JsonKey(name: 'imagePath', fromJson: fileUrl) final  String? imageUrl;
@override@JsonKey(fromJson: _parseClassroom) final  GroupClassroom? classroom;

/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupCopyWith<_Group> get copyWith => __$GroupCopyWithImpl<_Group>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Group&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.mentor, mentor) || other.mentor == mentor)&&const DeepCollectionEquality().equals(other.lessonDays, _lessonDays)&&(identical(other.lessonStartTime, lessonStartTime) || other.lessonStartTime == lessonStartTime)&&(identical(other.lessonEndTime, lessonEndTime) || other.lessonEndTime == lessonEndTime)&&(identical(other.currentWeek, currentWeek) || other.currentWeek == currentWeek)&&(identical(other.totalWeeks, totalWeeks) || other.totalWeeks == totalWeeks)&&(identical(other.currentStudentsCount, currentStudentsCount) || other.currentStudentsCount == currentStudentsCount)&&(identical(other.isCluster, isCluster) || other.isCluster == isCluster)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.started, started) || other.started == started)&&(identical(other.billingStartDate, billingStartDate) || other.billingStartDate == billingStartDate)&&(identical(other.billingPeriod, billingPeriod) || other.billingPeriod == billingPeriod)&&(identical(other.durationMonth, durationMonth) || other.durationMonth == durationMonth)&&(identical(other.courseName, courseName) || other.courseName == courseName)&&(identical(other.courseId, courseId) || other.courseId == courseId)&&(identical(other.clusterGroupName, clusterGroupName) || other.clusterGroupName == clusterGroupName)&&(identical(other.clusterGroupId, clusterGroupId) || other.clusterGroupId == clusterGroupId)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.classroom, classroom) || other.classroom == classroom));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,mentor,const DeepCollectionEquality().hash(_lessonDays),lessonStartTime,lessonEndTime,currentWeek,totalWeeks,currentStudentsCount,isCluster,description,status,startDate,endDate,started,billingStartDate,billingPeriod,durationMonth,courseName,courseId,clusterGroupName,clusterGroupId,imageUrl,classroom]);
}

@override
String toString() {
    return 'Group(id: $id, name: $name, mentor: $mentor, lessonDays: $lessonDays, lessonStartTime: $lessonStartTime, lessonEndTime: $lessonEndTime, currentWeek: $currentWeek, totalWeeks: $totalWeeks, currentStudentsCount: $currentStudentsCount, isCluster: $isCluster, description: $description, status: $status, startDate: $startDate, endDate: $endDate, started: $started, billingStartDate: $billingStartDate, billingPeriod: $billingPeriod, durationMonth: $durationMonth, courseName: $courseName, courseId: $courseId, clusterGroupName: $clusterGroupName, clusterGroupId: $clusterGroupId, imageUrl: $imageUrl, classroom: $classroom)';
}


}

/// @nodoc
abstract mixin class _$GroupCopyWith<$Res> implements $GroupCopyWith<$Res> {
  factory _$GroupCopyWith(_Group value, $Res Function(_Group) _then) = __$GroupCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String name,@JsonKey(fromJson: _parseMentor) GroupMentor mentor,@JsonKey(fromJson: _parseLessonDays) Set<Weekday> lessonDays,@JsonKey(fromJson: shortTime) String lessonStartTime,@JsonKey(fromJson: shortTime) String lessonEndTime,@JsonKey(defaultValue: 0) int currentWeek,@JsonKey(defaultValue: 0) int totalWeeks,@JsonKey(defaultValue: 0) int currentStudentsCount,@JsonKey(defaultValue: false) bool isCluster,@JsonKey(fromJson: nonEmptyString) String? description,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,@JsonKey(fromJson: parseDate) DateTime? startDate,@JsonKey(fromJson: parseDate) DateTime? endDate, bool started,@JsonKey(fromJson: parseDate) DateTime? billingStartDate,@JsonKey(fromJson: _parseBilling) GroupBilling? billingPeriod,@JsonKey(fromJson: looseInt) int? durationMonth,@JsonKey(readValue: _readCourseName) String? courseName,@JsonKey(readValue: _readCourseId, fromJson: looseInt) int? courseId, String? clusterGroupName, int? clusterGroupId,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(fromJson: _parseClassroom) GroupClassroom? classroom
});


@override $GroupMentorCopyWith<$Res> get mentor;@override $GroupBillingCopyWith<$Res>? get billingPeriod;@override $GroupClassroomCopyWith<$Res>? get classroom;

}
/// @nodoc
class __$GroupCopyWithImpl<$Res>
    implements _$GroupCopyWith<$Res> {
  __$GroupCopyWithImpl(this._self, this._then);

  final _Group _self;
  final $Res Function(_Group) _then;

/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? mentor = null,Object? lessonDays = null,Object? lessonStartTime = null,Object? lessonEndTime = null,Object? currentWeek = null,Object? totalWeeks = null,Object? currentStudentsCount = null,Object? isCluster = null,Object? description = freezed,Object? status = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? started = null,Object? billingStartDate = freezed,Object? billingPeriod = freezed,Object? durationMonth = freezed,Object? courseName = freezed,Object? courseId = freezed,Object? clusterGroupName = freezed,Object? clusterGroupId = freezed,Object? imageUrl = freezed,Object? classroom = freezed,}) {
  return _then(_Group(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mentor: null == mentor ? _self.mentor : mentor // ignore: cast_nullable_to_non_nullable
as GroupMentor,lessonDays: null == lessonDays ? _self._lessonDays : lessonDays // ignore: cast_nullable_to_non_nullable
as Set<Weekday>,lessonStartTime: null == lessonStartTime ? _self.lessonStartTime : lessonStartTime // ignore: cast_nullable_to_non_nullable
as String,lessonEndTime: null == lessonEndTime ? _self.lessonEndTime : lessonEndTime // ignore: cast_nullable_to_non_nullable
as String,currentWeek: null == currentWeek ? _self.currentWeek : currentWeek // ignore: cast_nullable_to_non_nullable
as int,totalWeeks: null == totalWeeks ? _self.totalWeeks : totalWeeks // ignore: cast_nullable_to_non_nullable
as int,currentStudentsCount: null == currentStudentsCount ? _self.currentStudentsCount : currentStudentsCount // ignore: cast_nullable_to_non_nullable
as int,isCluster: null == isCluster ? _self.isCluster : isCluster // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupStatus?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,started: null == started ? _self.started : started // ignore: cast_nullable_to_non_nullable
as bool,billingStartDate: freezed == billingStartDate ? _self.billingStartDate : billingStartDate // ignore: cast_nullable_to_non_nullable
as DateTime?,billingPeriod: freezed == billingPeriod ? _self.billingPeriod : billingPeriod // ignore: cast_nullable_to_non_nullable
as GroupBilling?,durationMonth: freezed == durationMonth ? _self.durationMonth : durationMonth // ignore: cast_nullable_to_non_nullable
as int?,courseName: freezed == courseName ? _self.courseName : courseName // ignore: cast_nullable_to_non_nullable
as String?,courseId: freezed == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupName: freezed == clusterGroupName ? _self.clusterGroupName : clusterGroupName // ignore: cast_nullable_to_non_nullable
as String?,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,classroom: freezed == classroom ? _self.classroom : classroom // ignore: cast_nullable_to_non_nullable
as GroupClassroom?,
  ));
}

/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupMentorCopyWith<$Res> get mentor {
  
  return $GroupMentorCopyWith<$Res>(_self.mentor, (value) {
    return _then(_self.copyWith(mentor: value));
  });
}/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupBillingCopyWith<$Res>? get billingPeriod {
    if (_self.billingPeriod == null) {
    return null;
  }

  return $GroupBillingCopyWith<$Res>(_self.billingPeriod!, (value) {
    return _then(_self.copyWith(billingPeriod: value));
  });
}/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupClassroomCopyWith<$Res>? get classroom {
    if (_self.classroom == null) {
    return null;
  }

  return $GroupClassroomCopyWith<$Res>(_self.classroom!, (value) {
    return _then(_self.copyWith(classroom: value));
  });
}
}

// dart format on

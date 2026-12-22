// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_option.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GroupOption {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get name;@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? get status;/// `course.id`; `null` when the list carries no course.
@JsonKey(readValue: _readCourseId, fromJson: looseInt) int? get courseId;/// `center.id`: a SuperAdmin's list holds the groups of every branch.
@JsonKey(readValue: _readCenterId, fromJson: looseInt) int? get centerId;
/// Create a copy of GroupOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupOptionCopyWith<GroupOption> get copyWith => _$GroupOptionCopyWithImpl<GroupOption>(this as GroupOption, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupOption&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.courseId, _this.courseId) || other.courseId == _this.courseId)&&(identical(other.centerId, _this.centerId) || other.centerId == _this.centerId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GroupOption;
  return Object.hash(runtimeType,_this.id,_this.name,_this.status,_this.courseId,_this.centerId);
}

@override
String toString() {
  final _this = this as GroupOption;
  return 'GroupOption(id: ${_this.id}, name: ${_this.name}, status: ${_this.status}, courseId: ${_this.courseId}, centerId: ${_this.centerId})';
}


}

/// @nodoc
abstract mixin class $GroupOptionCopyWith<$Res>  {
  factory $GroupOptionCopyWith(GroupOption value, $Res Function(GroupOption) _then) = _$GroupOptionCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String name,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,@JsonKey(readValue: _readCourseId, fromJson: looseInt) int? courseId,@JsonKey(readValue: _readCenterId, fromJson: looseInt) int? centerId
});




}
/// @nodoc
class _$GroupOptionCopyWithImpl<$Res>
    implements $GroupOptionCopyWith<$Res> {
  _$GroupOptionCopyWithImpl(this._self, this._then);

  final GroupOption _self;
  final $Res Function(GroupOption) _then;

/// Create a copy of GroupOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = freezed,Object? courseId = freezed,Object? centerId = freezed,}) {
  return _then(GroupOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupStatus?,courseId: freezed == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int?,centerId: freezed == centerId ? _self.centerId : centerId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupOption].
extension GroupOptionPatterns on GroupOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupOption value)  $default,){
final _that = this;
switch (_that) {
case _GroupOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupOption value)?  $default,){
final _that = this;
switch (_that) {
case _GroupOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(readValue: _readCourseId, fromJson: looseInt)  int? courseId, @JsonKey(readValue: _readCenterId, fromJson: looseInt)  int? centerId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupOption() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.courseId,_that.centerId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(readValue: _readCourseId, fromJson: looseInt)  int? courseId, @JsonKey(readValue: _readCenterId, fromJson: looseInt)  int? centerId)  $default,) {final _that = this;
switch (_that) {
case _GroupOption():
return $default(_that.id,_that.name,_that.status,_that.courseId,_that.centerId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(readValue: _readCourseId, fromJson: looseInt)  int? courseId, @JsonKey(readValue: _readCenterId, fromJson: looseInt)  int? centerId)?  $default,) {final _that = this;
switch (_that) {
case _GroupOption() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.courseId,_that.centerId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _GroupOption implements GroupOption {
  const _GroupOption({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.name, @JsonKey(fromJson: GroupStatus.fromValue) this.status, @JsonKey(readValue: _readCourseId, fromJson: looseInt) this.courseId, @JsonKey(readValue: _readCenterId, fromJson: looseInt) this.centerId});
  factory _GroupOption.fromJson(Map<String, dynamic> json) => _$GroupOptionFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String name;
@override@JsonKey(fromJson: GroupStatus.fromValue) final  GroupStatus? status;
/// `course.id`; `null` when the list carries no course.
@override@JsonKey(readValue: _readCourseId, fromJson: looseInt) final  int? courseId;
/// `center.id`: a SuperAdmin's list holds the groups of every branch.
@override@JsonKey(readValue: _readCenterId, fromJson: looseInt) final  int? centerId;

/// Create a copy of GroupOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupOptionCopyWith<_GroupOption> get copyWith => __$GroupOptionCopyWithImpl<_GroupOption>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupOption&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.courseId, courseId) || other.courseId == courseId)&&(identical(other.centerId, centerId) || other.centerId == centerId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,status,courseId,centerId);
}

@override
String toString() {
    return 'GroupOption(id: $id, name: $name, status: $status, courseId: $courseId, centerId: $centerId)';
}


}

/// @nodoc
abstract mixin class _$GroupOptionCopyWith<$Res> implements $GroupOptionCopyWith<$Res> {
  factory _$GroupOptionCopyWith(_GroupOption value, $Res Function(_GroupOption) _then) = __$GroupOptionCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String name,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,@JsonKey(readValue: _readCourseId, fromJson: looseInt) int? courseId,@JsonKey(readValue: _readCenterId, fromJson: looseInt) int? centerId
});




}
/// @nodoc
class __$GroupOptionCopyWithImpl<$Res>
    implements _$GroupOptionCopyWith<$Res> {
  __$GroupOptionCopyWithImpl(this._self, this._then);

  final _GroupOption _self;
  final $Res Function(_GroupOption) _then;

/// Create a copy of GroupOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = freezed,Object? courseId = freezed,Object? centerId = freezed,}) {
  return _then(_GroupOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupStatus?,courseId: freezed == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int?,centerId: freezed == centerId ? _self.centerId : centerId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mentor_assignment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MentorAssignment {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: 0) int get mentorId;@JsonKey(defaultValue: '') String get mentorName;@JsonKey(defaultValue: true) bool get isActive;
/// Create a copy of MentorAssignment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentorAssignmentCopyWith<MentorAssignment> get copyWith => _$MentorAssignmentCopyWithImpl<MentorAssignment>(this as MentorAssignment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MentorAssignment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentorAssignment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.mentorId, _this.mentorId) || other.mentorId == _this.mentorId)&&(identical(other.mentorName, _this.mentorName) || other.mentorName == _this.mentorName)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentorAssignment;
  return Object.hash(runtimeType,_this.id,_this.mentorId,_this.mentorName,_this.isActive);
}

@override
String toString() {
  final _this = this as MentorAssignment;
  return 'MentorAssignment(id: ${_this.id}, mentorId: ${_this.mentorId}, mentorName: ${_this.mentorName}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $MentorAssignmentCopyWith<$Res>  {
  factory $MentorAssignmentCopyWith(MentorAssignment value, $Res Function(MentorAssignment) _then) = _$MentorAssignmentCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: 0) int mentorId,@JsonKey(defaultValue: '') String mentorName,@JsonKey(defaultValue: true) bool isActive
});




}
/// @nodoc
class _$MentorAssignmentCopyWithImpl<$Res>
    implements $MentorAssignmentCopyWith<$Res> {
  _$MentorAssignmentCopyWithImpl(this._self, this._then);

  final MentorAssignment _self;
  final $Res Function(MentorAssignment) _then;

/// Create a copy of MentorAssignment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? mentorId = null,Object? mentorName = null,Object? isActive = null,}) {
  return _then(MentorAssignment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,mentorId: null == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int,mentorName: null == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MentorAssignment].
extension MentorAssignmentPatterns on MentorAssignment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentorAssignment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentorAssignment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentorAssignment value)  $default,){
final _that = this;
switch (_that) {
case _MentorAssignment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentorAssignment value)?  $default,){
final _that = this;
switch (_that) {
case _MentorAssignment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: 0)  int mentorId, @JsonKey(defaultValue: '')  String mentorName, @JsonKey(defaultValue: true)  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentorAssignment() when $default != null:
return $default(_that.id,_that.mentorId,_that.mentorName,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: 0)  int mentorId, @JsonKey(defaultValue: '')  String mentorName, @JsonKey(defaultValue: true)  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _MentorAssignment():
return $default(_that.id,_that.mentorId,_that.mentorName,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: 0)  int mentorId, @JsonKey(defaultValue: '')  String mentorName, @JsonKey(defaultValue: true)  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _MentorAssignment() when $default != null:
return $default(_that.id,_that.mentorId,_that.mentorName,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MentorAssignment implements MentorAssignment {
  const _MentorAssignment({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: 0) required this.mentorId, @JsonKey(defaultValue: '') required this.mentorName, @JsonKey(defaultValue: true) required this.isActive});
  factory _MentorAssignment.fromJson(Map<String, dynamic> json) => _$MentorAssignmentFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: 0) final  int mentorId;
@override@JsonKey(defaultValue: '') final  String mentorName;
@override@JsonKey(defaultValue: true) final  bool isActive;

/// Create a copy of MentorAssignment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentorAssignmentCopyWith<_MentorAssignment> get copyWith => __$MentorAssignmentCopyWithImpl<_MentorAssignment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentorAssignment&&(identical(other.id, id) || other.id == id)&&(identical(other.mentorId, mentorId) || other.mentorId == mentorId)&&(identical(other.mentorName, mentorName) || other.mentorName == mentorName)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,mentorId,mentorName,isActive);
}

@override
String toString() {
    return 'MentorAssignment(id: $id, mentorId: $mentorId, mentorName: $mentorName, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$MentorAssignmentCopyWith<$Res> implements $MentorAssignmentCopyWith<$Res> {
  factory _$MentorAssignmentCopyWith(_MentorAssignment value, $Res Function(_MentorAssignment) _then) = __$MentorAssignmentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: 0) int mentorId,@JsonKey(defaultValue: '') String mentorName,@JsonKey(defaultValue: true) bool isActive
});




}
/// @nodoc
class __$MentorAssignmentCopyWithImpl<$Res>
    implements _$MentorAssignmentCopyWith<$Res> {
  __$MentorAssignmentCopyWithImpl(this._self, this._then);

  final _MentorAssignment _self;
  final $Res Function(_MentorAssignment) _then;

/// Create a copy of MentorAssignment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? mentorId = null,Object? mentorName = null,Object? isActive = null,}) {
  return _then(_MentorAssignment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,mentorId: null == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int,mentorName: null == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mentor_option.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MentorOption {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get fullName;/// Missing in older answers: then the server is the one to say no.
@JsonKey(defaultValue: true) bool get hasActiveContract;/// `ActiveStatus`: 0 works here, 1 dismissed. Only in `GET /Mentor/paginated`; missing means
/// active.
 int get activeStatus;
/// Create a copy of MentorOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentorOptionCopyWith<MentorOption> get copyWith => _$MentorOptionCopyWithImpl<MentorOption>(this as MentorOption, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MentorOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentorOption&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.hasActiveContract, _this.hasActiveContract) || other.hasActiveContract == _this.hasActiveContract)&&(identical(other.activeStatus, _this.activeStatus) || other.activeStatus == _this.activeStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentorOption;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.hasActiveContract,_this.activeStatus);
}

@override
String toString() {
  final _this = this as MentorOption;
  return 'MentorOption(id: ${_this.id}, fullName: ${_this.fullName}, hasActiveContract: ${_this.hasActiveContract}, activeStatus: ${_this.activeStatus})';
}


}

/// @nodoc
abstract mixin class $MentorOptionCopyWith<$Res>  {
  factory $MentorOptionCopyWith(MentorOption value, $Res Function(MentorOption) _then) = _$MentorOptionCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName,@JsonKey(defaultValue: true) bool hasActiveContract, int activeStatus
});




}
/// @nodoc
class _$MentorOptionCopyWithImpl<$Res>
    implements $MentorOptionCopyWith<$Res> {
  _$MentorOptionCopyWithImpl(this._self, this._then);

  final MentorOption _self;
  final $Res Function(MentorOption) _then;

/// Create a copy of MentorOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? hasActiveContract = null,Object? activeStatus = null,}) {
  return _then(MentorOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,hasActiveContract: null == hasActiveContract ? _self.hasActiveContract : hasActiveContract // ignore: cast_nullable_to_non_nullable
as bool,activeStatus: null == activeStatus ? _self.activeStatus : activeStatus // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MentorOption].
extension MentorOptionPatterns on MentorOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentorOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentorOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentorOption value)  $default,){
final _that = this;
switch (_that) {
case _MentorOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentorOption value)?  $default,){
final _that = this;
switch (_that) {
case _MentorOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(defaultValue: true)  bool hasActiveContract,  int activeStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentorOption() when $default != null:
return $default(_that.id,_that.fullName,_that.hasActiveContract,_that.activeStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(defaultValue: true)  bool hasActiveContract,  int activeStatus)  $default,) {final _that = this;
switch (_that) {
case _MentorOption():
return $default(_that.id,_that.fullName,_that.hasActiveContract,_that.activeStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(defaultValue: true)  bool hasActiveContract,  int activeStatus)?  $default,) {final _that = this;
switch (_that) {
case _MentorOption() when $default != null:
return $default(_that.id,_that.fullName,_that.hasActiveContract,_that.activeStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MentorOption extends MentorOption {
  const _MentorOption({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.fullName, @JsonKey(defaultValue: true) required this.hasActiveContract, this.activeStatus = 0}): super._();
  factory _MentorOption.fromJson(Map<String, dynamic> json) => _$MentorOptionFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String fullName;
/// Missing in older answers: then the server is the one to say no.
@override@JsonKey(defaultValue: true) final  bool hasActiveContract;
/// `ActiveStatus`: 0 works here, 1 dismissed. Only in `GET /Mentor/paginated`; missing means
/// active.
@override@JsonKey() final  int activeStatus;

/// Create a copy of MentorOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentorOptionCopyWith<_MentorOption> get copyWith => __$MentorOptionCopyWithImpl<_MentorOption>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentorOption&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.hasActiveContract, hasActiveContract) || other.hasActiveContract == hasActiveContract)&&(identical(other.activeStatus, activeStatus) || other.activeStatus == activeStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,hasActiveContract,activeStatus);
}

@override
String toString() {
    return 'MentorOption(id: $id, fullName: $fullName, hasActiveContract: $hasActiveContract, activeStatus: $activeStatus)';
}


}

/// @nodoc
abstract mixin class _$MentorOptionCopyWith<$Res> implements $MentorOptionCopyWith<$Res> {
  factory _$MentorOptionCopyWith(_MentorOption value, $Res Function(_MentorOption) _then) = __$MentorOptionCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName,@JsonKey(defaultValue: true) bool hasActiveContract, int activeStatus
});




}
/// @nodoc
class __$MentorOptionCopyWithImpl<$Res>
    implements _$MentorOptionCopyWith<$Res> {
  __$MentorOptionCopyWithImpl(this._self, this._then);

  final _MentorOption _self;
  final $Res Function(_MentorOption) _then;

/// Create a copy of MentorOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? hasActiveContract = null,Object? activeStatus = null,}) {
  return _then(_MentorOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,hasActiveContract: null == hasActiveContract ? _self.hasActiveContract : hasActiveContract // ignore: cast_nullable_to_non_nullable
as bool,activeStatus: null == activeStatus ? _self.activeStatus : activeStatus // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'classroom_option.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClassroomOption {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get name;@JsonKey(defaultValue: true) bool get isActive;
/// Create a copy of ClassroomOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClassroomOptionCopyWith<ClassroomOption> get copyWith => _$ClassroomOptionCopyWithImpl<ClassroomOption>(this as ClassroomOption, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClassroomOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClassroomOption&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClassroomOption;
  return Object.hash(runtimeType,_this.id,_this.name,_this.isActive);
}

@override
String toString() {
  final _this = this as ClassroomOption;
  return 'ClassroomOption(id: ${_this.id}, name: ${_this.name}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $ClassroomOptionCopyWith<$Res>  {
  factory $ClassroomOptionCopyWith(ClassroomOption value, $Res Function(ClassroomOption) _then) = _$ClassroomOptionCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String name,@JsonKey(defaultValue: true) bool isActive
});




}
/// @nodoc
class _$ClassroomOptionCopyWithImpl<$Res>
    implements $ClassroomOptionCopyWith<$Res> {
  _$ClassroomOptionCopyWithImpl(this._self, this._then);

  final ClassroomOption _self;
  final $Res Function(ClassroomOption) _then;

/// Create a copy of ClassroomOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? isActive = null,}) {
  return _then(ClassroomOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ClassroomOption].
extension ClassroomOptionPatterns on ClassroomOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClassroomOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClassroomOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClassroomOption value)  $default,){
final _that = this;
switch (_that) {
case _ClassroomOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClassroomOption value)?  $default,){
final _that = this;
switch (_that) {
case _ClassroomOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(defaultValue: true)  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClassroomOption() when $default != null:
return $default(_that.id,_that.name,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(defaultValue: true)  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _ClassroomOption():
return $default(_that.id,_that.name,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(defaultValue: true)  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _ClassroomOption() when $default != null:
return $default(_that.id,_that.name,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ClassroomOption implements ClassroomOption {
  const _ClassroomOption({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.name, @JsonKey(defaultValue: true) required this.isActive});
  factory _ClassroomOption.fromJson(Map<String, dynamic> json) => _$ClassroomOptionFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String name;
@override@JsonKey(defaultValue: true) final  bool isActive;

/// Create a copy of ClassroomOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClassroomOptionCopyWith<_ClassroomOption> get copyWith => __$ClassroomOptionCopyWithImpl<_ClassroomOption>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClassroomOption&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,isActive);
}

@override
String toString() {
    return 'ClassroomOption(id: $id, name: $name, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$ClassroomOptionCopyWith<$Res> implements $ClassroomOptionCopyWith<$Res> {
  factory _$ClassroomOptionCopyWith(_ClassroomOption value, $Res Function(_ClassroomOption) _then) = __$ClassroomOptionCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String name,@JsonKey(defaultValue: true) bool isActive
});




}
/// @nodoc
class __$ClassroomOptionCopyWithImpl<$Res>
    implements _$ClassroomOptionCopyWith<$Res> {
  __$ClassroomOptionCopyWithImpl(this._self, this._then);

  final _ClassroomOption _self;
  final $Res Function(_ClassroomOption) _then;

/// Create a copy of ClassroomOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? isActive = null,}) {
  return _then(_ClassroomOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

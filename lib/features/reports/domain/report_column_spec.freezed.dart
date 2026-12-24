// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_column_spec.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReportColumnSpec {

@JsonKey(fromJson: trimmedString) String get key;@JsonKey(fromJson: trimmedString) String get title;@JsonKey(fromJson: ReportValueType.parse) ReportValueType get type;/// Shown until the person picks the columns.
@JsonKey(name: 'default', defaultValue: false) bool get byDefault;/// Always shown: it says whose row it is.
@JsonKey(name: 'required', defaultValue: false) bool get always;@JsonKey(defaultValue: false) bool get sortable;
/// Create a copy of ReportColumnSpec
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportColumnSpecCopyWith<ReportColumnSpec> get copyWith => _$ReportColumnSpecCopyWithImpl<ReportColumnSpec>(this as ReportColumnSpec, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportColumnSpec;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportColumnSpec&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.byDefault, _this.byDefault) || other.byDefault == _this.byDefault)&&(identical(other.always, _this.always) || other.always == _this.always)&&(identical(other.sortable, _this.sortable) || other.sortable == _this.sortable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReportColumnSpec;
  return Object.hash(runtimeType,_this.key,_this.title,_this.type,_this.byDefault,_this.always,_this.sortable);
}

@override
String toString() {
  final _this = this as ReportColumnSpec;
  return 'ReportColumnSpec(key: ${_this.key}, title: ${_this.title}, type: ${_this.type}, byDefault: ${_this.byDefault}, always: ${_this.always}, sortable: ${_this.sortable})';
}


}

/// @nodoc
abstract mixin class $ReportColumnSpecCopyWith<$Res>  {
  factory $ReportColumnSpecCopyWith(ReportColumnSpec value, $Res Function(ReportColumnSpec) _then) = _$ReportColumnSpecCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: trimmedString) String key,@JsonKey(fromJson: trimmedString) String title,@JsonKey(fromJson: ReportValueType.parse) ReportValueType type,@JsonKey(name: 'default', defaultValue: false) bool byDefault,@JsonKey(name: 'required', defaultValue: false) bool always,@JsonKey(defaultValue: false) bool sortable
});




}
/// @nodoc
class _$ReportColumnSpecCopyWithImpl<$Res>
    implements $ReportColumnSpecCopyWith<$Res> {
  _$ReportColumnSpecCopyWithImpl(this._self, this._then);

  final ReportColumnSpec _self;
  final $Res Function(ReportColumnSpec) _then;

/// Create a copy of ReportColumnSpec
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? title = null,Object? type = null,Object? byDefault = null,Object? always = null,Object? sortable = null,}) {
  return _then(ReportColumnSpec(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ReportValueType,byDefault: null == byDefault ? _self.byDefault : byDefault // ignore: cast_nullable_to_non_nullable
as bool,always: null == always ? _self.always : always // ignore: cast_nullable_to_non_nullable
as bool,sortable: null == sortable ? _self.sortable : sortable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportColumnSpec].
extension ReportColumnSpecPatterns on ReportColumnSpec {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportColumnSpec value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportColumnSpec() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportColumnSpec value)  $default,){
final _that = this;
switch (_that) {
case _ReportColumnSpec():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportColumnSpec value)?  $default,){
final _that = this;
switch (_that) {
case _ReportColumnSpec() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: trimmedString)  String key, @JsonKey(fromJson: trimmedString)  String title, @JsonKey(fromJson: ReportValueType.parse)  ReportValueType type, @JsonKey(name: 'default', defaultValue: false)  bool byDefault, @JsonKey(name: 'required', defaultValue: false)  bool always, @JsonKey(defaultValue: false)  bool sortable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportColumnSpec() when $default != null:
return $default(_that.key,_that.title,_that.type,_that.byDefault,_that.always,_that.sortable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: trimmedString)  String key, @JsonKey(fromJson: trimmedString)  String title, @JsonKey(fromJson: ReportValueType.parse)  ReportValueType type, @JsonKey(name: 'default', defaultValue: false)  bool byDefault, @JsonKey(name: 'required', defaultValue: false)  bool always, @JsonKey(defaultValue: false)  bool sortable)  $default,) {final _that = this;
switch (_that) {
case _ReportColumnSpec():
return $default(_that.key,_that.title,_that.type,_that.byDefault,_that.always,_that.sortable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: trimmedString)  String key, @JsonKey(fromJson: trimmedString)  String title, @JsonKey(fromJson: ReportValueType.parse)  ReportValueType type, @JsonKey(name: 'default', defaultValue: false)  bool byDefault, @JsonKey(name: 'required', defaultValue: false)  bool always, @JsonKey(defaultValue: false)  bool sortable)?  $default,) {final _that = this;
switch (_that) {
case _ReportColumnSpec() when $default != null:
return $default(_that.key,_that.title,_that.type,_that.byDefault,_that.always,_that.sortable);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ReportColumnSpec implements ReportColumnSpec {
  const _ReportColumnSpec({@JsonKey(fromJson: trimmedString) required this.key, @JsonKey(fromJson: trimmedString) required this.title, @JsonKey(fromJson: ReportValueType.parse) required this.type, @JsonKey(name: 'default', defaultValue: false) required this.byDefault, @JsonKey(name: 'required', defaultValue: false) required this.always, @JsonKey(defaultValue: false) required this.sortable});
  factory _ReportColumnSpec.fromJson(Map<String, dynamic> json) => _$ReportColumnSpecFromJson(json);

@override@JsonKey(fromJson: trimmedString) final  String key;
@override@JsonKey(fromJson: trimmedString) final  String title;
@override@JsonKey(fromJson: ReportValueType.parse) final  ReportValueType type;
/// Shown until the person picks the columns.
@override@JsonKey(name: 'default', defaultValue: false) final  bool byDefault;
/// Always shown: it says whose row it is.
@override@JsonKey(name: 'required', defaultValue: false) final  bool always;
@override@JsonKey(defaultValue: false) final  bool sortable;

/// Create a copy of ReportColumnSpec
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportColumnSpecCopyWith<_ReportColumnSpec> get copyWith => __$ReportColumnSpecCopyWithImpl<_ReportColumnSpec>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportColumnSpec&&(identical(other.key, key) || other.key == key)&&(identical(other.title, title) || other.title == title)&&(identical(other.type, type) || other.type == type)&&(identical(other.byDefault, byDefault) || other.byDefault == byDefault)&&(identical(other.always, always) || other.always == always)&&(identical(other.sortable, sortable) || other.sortable == sortable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,key,title,type,byDefault,always,sortable);
}

@override
String toString() {
    return 'ReportColumnSpec(key: $key, title: $title, type: $type, byDefault: $byDefault, always: $always, sortable: $sortable)';
}


}

/// @nodoc
abstract mixin class _$ReportColumnSpecCopyWith<$Res> implements $ReportColumnSpecCopyWith<$Res> {
  factory _$ReportColumnSpecCopyWith(_ReportColumnSpec value, $Res Function(_ReportColumnSpec) _then) = __$ReportColumnSpecCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: trimmedString) String key,@JsonKey(fromJson: trimmedString) String title,@JsonKey(fromJson: ReportValueType.parse) ReportValueType type,@JsonKey(name: 'default', defaultValue: false) bool byDefault,@JsonKey(name: 'required', defaultValue: false) bool always,@JsonKey(defaultValue: false) bool sortable
});




}
/// @nodoc
class __$ReportColumnSpecCopyWithImpl<$Res>
    implements _$ReportColumnSpecCopyWith<$Res> {
  __$ReportColumnSpecCopyWithImpl(this._self, this._then);

  final _ReportColumnSpec _self;
  final $Res Function(_ReportColumnSpec) _then;

/// Create a copy of ReportColumnSpec
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? title = null,Object? type = null,Object? byDefault = null,Object? always = null,Object? sortable = null,}) {
  return _then(_ReportColumnSpec(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ReportValueType,byDefault: null == byDefault ? _self.byDefault : byDefault // ignore: cast_nullable_to_non_nullable
as bool,always: null == always ? _self.always : always // ignore: cast_nullable_to_non_nullable
as bool,sortable: null == sortable ? _self.sortable : sortable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

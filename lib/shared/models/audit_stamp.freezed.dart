// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audit_stamp.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuditStamp {

/// Dushanbe wall-clock time; `null` when unknown.
@JsonKey(fromJson: parseDate) DateTime? get createdAt;@JsonKey(fromJson: _actorName) String? get createdBy;@JsonKey(name: 'createdBySource', fromJson: AuditSource.fromValue) AuditSource get createdSource;@JsonKey(fromJson: parseDate) DateTime? get updatedAt;@JsonKey(fromJson: _actorName) String? get updatedBy;@JsonKey(name: 'updatedBySource', fromJson: AuditSource.fromValue) AuditSource get updatedSource;
/// Create a copy of AuditStamp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditStampCopyWith<AuditStamp> get copyWith => _$AuditStampCopyWithImpl<AuditStamp>(this as AuditStamp, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuditStamp;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditStamp&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.createdSource, _this.createdSource) || other.createdSource == _this.createdSource)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.updatedBy, _this.updatedBy) || other.updatedBy == _this.updatedBy)&&(identical(other.updatedSource, _this.updatedSource) || other.updatedSource == _this.updatedSource));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuditStamp;
  return Object.hash(runtimeType,_this.createdAt,_this.createdBy,_this.createdSource,_this.updatedAt,_this.updatedBy,_this.updatedSource);
}

@override
String toString() {
  final _this = this as AuditStamp;
  return 'AuditStamp(createdAt: ${_this.createdAt}, createdBy: ${_this.createdBy}, createdSource: ${_this.createdSource}, updatedAt: ${_this.updatedAt}, updatedBy: ${_this.updatedBy}, updatedSource: ${_this.updatedSource})';
}


}

/// @nodoc
abstract mixin class $AuditStampCopyWith<$Res>  {
  factory $AuditStampCopyWith(AuditStamp value, $Res Function(AuditStamp) _then) = _$AuditStampCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: _actorName) String? createdBy,@JsonKey(name: 'createdBySource', fromJson: AuditSource.fromValue) AuditSource createdSource,@JsonKey(fromJson: parseDate) DateTime? updatedAt,@JsonKey(fromJson: _actorName) String? updatedBy,@JsonKey(name: 'updatedBySource', fromJson: AuditSource.fromValue) AuditSource updatedSource
});




}
/// @nodoc
class _$AuditStampCopyWithImpl<$Res>
    implements $AuditStampCopyWith<$Res> {
  _$AuditStampCopyWithImpl(this._self, this._then);

  final AuditStamp _self;
  final $Res Function(AuditStamp) _then;

/// Create a copy of AuditStamp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? createdAt = freezed,Object? createdBy = freezed,Object? createdSource = null,Object? updatedAt = freezed,Object? updatedBy = freezed,Object? updatedSource = null,}) {
  return _then(AuditStamp(
createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,createdSource: null == createdSource ? _self.createdSource : createdSource // ignore: cast_nullable_to_non_nullable
as AuditSource,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,updatedSource: null == updatedSource ? _self.updatedSource : updatedSource // ignore: cast_nullable_to_non_nullable
as AuditSource,
  ));
}

}


/// Adds pattern-matching-related methods to [AuditStamp].
extension AuditStampPatterns on AuditStamp {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuditStamp value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuditStamp() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuditStamp value)  $default,){
final _that = this;
switch (_that) {
case _AuditStamp():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuditStamp value)?  $default,){
final _that = this;
switch (_that) {
case _AuditStamp() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: _actorName)  String? createdBy, @JsonKey(name: 'createdBySource', fromJson: AuditSource.fromValue)  AuditSource createdSource, @JsonKey(fromJson: parseDate)  DateTime? updatedAt, @JsonKey(fromJson: _actorName)  String? updatedBy, @JsonKey(name: 'updatedBySource', fromJson: AuditSource.fromValue)  AuditSource updatedSource)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditStamp() when $default != null:
return $default(_that.createdAt,_that.createdBy,_that.createdSource,_that.updatedAt,_that.updatedBy,_that.updatedSource);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: _actorName)  String? createdBy, @JsonKey(name: 'createdBySource', fromJson: AuditSource.fromValue)  AuditSource createdSource, @JsonKey(fromJson: parseDate)  DateTime? updatedAt, @JsonKey(fromJson: _actorName)  String? updatedBy, @JsonKey(name: 'updatedBySource', fromJson: AuditSource.fromValue)  AuditSource updatedSource)  $default,) {final _that = this;
switch (_that) {
case _AuditStamp():
return $default(_that.createdAt,_that.createdBy,_that.createdSource,_that.updatedAt,_that.updatedBy,_that.updatedSource);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: _actorName)  String? createdBy, @JsonKey(name: 'createdBySource', fromJson: AuditSource.fromValue)  AuditSource createdSource, @JsonKey(fromJson: parseDate)  DateTime? updatedAt, @JsonKey(fromJson: _actorName)  String? updatedBy, @JsonKey(name: 'updatedBySource', fromJson: AuditSource.fromValue)  AuditSource updatedSource)?  $default,) {final _that = this;
switch (_that) {
case _AuditStamp() when $default != null:
return $default(_that.createdAt,_that.createdBy,_that.createdSource,_that.updatedAt,_that.updatedBy,_that.updatedSource);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _AuditStamp implements AuditStamp {
  const _AuditStamp({@JsonKey(fromJson: parseDate) this.createdAt, @JsonKey(fromJson: _actorName) this.createdBy, @JsonKey(name: 'createdBySource', fromJson: AuditSource.fromValue) this.createdSource = AuditSource.unknown, @JsonKey(fromJson: parseDate) this.updatedAt, @JsonKey(fromJson: _actorName) this.updatedBy, @JsonKey(name: 'updatedBySource', fromJson: AuditSource.fromValue) this.updatedSource = AuditSource.unknown});
  factory _AuditStamp.fromJson(Map<String, dynamic> json) => _$AuditStampFromJson(json);

/// Dushanbe wall-clock time; `null` when unknown.
@override@JsonKey(fromJson: parseDate) final  DateTime? createdAt;
@override@JsonKey(fromJson: _actorName) final  String? createdBy;
@override@JsonKey(name: 'createdBySource', fromJson: AuditSource.fromValue) final  AuditSource createdSource;
@override@JsonKey(fromJson: parseDate) final  DateTime? updatedAt;
@override@JsonKey(fromJson: _actorName) final  String? updatedBy;
@override@JsonKey(name: 'updatedBySource', fromJson: AuditSource.fromValue) final  AuditSource updatedSource;

/// Create a copy of AuditStamp
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuditStampCopyWith<_AuditStamp> get copyWith => __$AuditStampCopyWithImpl<_AuditStamp>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditStamp&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdSource, createdSource) || other.createdSource == createdSource)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy)&&(identical(other.updatedSource, updatedSource) || other.updatedSource == updatedSource));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,createdAt,createdBy,createdSource,updatedAt,updatedBy,updatedSource);
}

@override
String toString() {
    return 'AuditStamp(createdAt: $createdAt, createdBy: $createdBy, createdSource: $createdSource, updatedAt: $updatedAt, updatedBy: $updatedBy, updatedSource: $updatedSource)';
}


}

/// @nodoc
abstract mixin class _$AuditStampCopyWith<$Res> implements $AuditStampCopyWith<$Res> {
  factory _$AuditStampCopyWith(_AuditStamp value, $Res Function(_AuditStamp) _then) = __$AuditStampCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: _actorName) String? createdBy,@JsonKey(name: 'createdBySource', fromJson: AuditSource.fromValue) AuditSource createdSource,@JsonKey(fromJson: parseDate) DateTime? updatedAt,@JsonKey(fromJson: _actorName) String? updatedBy,@JsonKey(name: 'updatedBySource', fromJson: AuditSource.fromValue) AuditSource updatedSource
});




}
/// @nodoc
class __$AuditStampCopyWithImpl<$Res>
    implements _$AuditStampCopyWith<$Res> {
  __$AuditStampCopyWithImpl(this._self, this._then);

  final _AuditStamp _self;
  final $Res Function(_AuditStamp) _then;

/// Create a copy of AuditStamp
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? createdAt = freezed,Object? createdBy = freezed,Object? createdSource = null,Object? updatedAt = freezed,Object? updatedBy = freezed,Object? updatedSource = null,}) {
  return _then(_AuditStamp(
createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,createdSource: null == createdSource ? _self.createdSource : createdSource // ignore: cast_nullable_to_non_nullable
as AuditSource,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,updatedSource: null == updatedSource ? _self.updatedSource : updatedSource // ignore: cast_nullable_to_non_nullable
as AuditSource,
  ));
}


}

// dart format on

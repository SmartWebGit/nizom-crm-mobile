// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'center_card.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CenterCard {

@JsonKey(defaultValue: 0) int get id;/// `ru`, `tg` or `en`: SMS and letters to students, printed receipts.
@JsonKey(fromJson: nonEmptyString) String? get language;
/// Create a copy of CenterCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CenterCardCopyWith<CenterCard> get copyWith => _$CenterCardCopyWithImpl<CenterCard>(this as CenterCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CenterCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CenterCard&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.language, _this.language) || other.language == _this.language));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CenterCard;
  return Object.hash(runtimeType,_this.id,_this.language);
}

@override
String toString() {
  final _this = this as CenterCard;
  return 'CenterCard(id: ${_this.id}, language: ${_this.language})';
}


}

/// @nodoc
abstract mixin class $CenterCardCopyWith<$Res>  {
  factory $CenterCardCopyWith(CenterCard value, $Res Function(CenterCard) _then) = _$CenterCardCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(fromJson: nonEmptyString) String? language
});




}
/// @nodoc
class _$CenterCardCopyWithImpl<$Res>
    implements $CenterCardCopyWith<$Res> {
  _$CenterCardCopyWithImpl(this._self, this._then);

  final CenterCard _self;
  final $Res Function(CenterCard) _then;

/// Create a copy of CenterCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? language = freezed,}) {
  return _then(CenterCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CenterCard].
extension CenterCardPatterns on CenterCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CenterCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CenterCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CenterCard value)  $default,){
final _that = this;
switch (_that) {
case _CenterCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CenterCard value)?  $default,){
final _that = this;
switch (_that) {
case _CenterCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: nonEmptyString)  String? language)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CenterCard() when $default != null:
return $default(_that.id,_that.language);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: nonEmptyString)  String? language)  $default,) {final _that = this;
switch (_that) {
case _CenterCard():
return $default(_that.id,_that.language);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: nonEmptyString)  String? language)?  $default,) {final _that = this;
switch (_that) {
case _CenterCard() when $default != null:
return $default(_that.id,_that.language);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CenterCard implements CenterCard {
  const _CenterCard({@JsonKey(defaultValue: 0) required this.id, @JsonKey(fromJson: nonEmptyString) this.language});
  factory _CenterCard.fromJson(Map<String, dynamic> json) => _$CenterCardFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
/// `ru`, `tg` or `en`: SMS and letters to students, printed receipts.
@override@JsonKey(fromJson: nonEmptyString) final  String? language;

/// Create a copy of CenterCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CenterCardCopyWith<_CenterCard> get copyWith => __$CenterCardCopyWithImpl<_CenterCard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CenterCard&&(identical(other.id, id) || other.id == id)&&(identical(other.language, language) || other.language == language));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,language);
}

@override
String toString() {
    return 'CenterCard(id: $id, language: $language)';
}


}

/// @nodoc
abstract mixin class _$CenterCardCopyWith<$Res> implements $CenterCardCopyWith<$Res> {
  factory _$CenterCardCopyWith(_CenterCard value, $Res Function(_CenterCard) _then) = __$CenterCardCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(fromJson: nonEmptyString) String? language
});




}
/// @nodoc
class __$CenterCardCopyWithImpl<$Res>
    implements _$CenterCardCopyWith<$Res> {
  __$CenterCardCopyWithImpl(this._self, this._then);

  final _CenterCard _self;
  final $Res Function(_CenterCard) _then;

/// Create a copy of CenterCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? language = freezed,}) {
  return _then(_CenterCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

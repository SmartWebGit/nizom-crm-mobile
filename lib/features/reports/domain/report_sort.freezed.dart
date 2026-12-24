// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_sort.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportSort {

 String get key; bool get descending;
/// Create a copy of ReportSort
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportSortCopyWith<ReportSort> get copyWith => _$ReportSortCopyWithImpl<ReportSort>(this as ReportSort, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportSort;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportSort&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.descending, _this.descending) || other.descending == _this.descending));
}


@override
int get hashCode {
  final _this = this as ReportSort;
  return Object.hash(runtimeType,_this.key,_this.descending);
}

@override
String toString() {
  final _this = this as ReportSort;
  return 'ReportSort(key: ${_this.key}, descending: ${_this.descending})';
}


}

/// @nodoc
abstract mixin class $ReportSortCopyWith<$Res>  {
  factory $ReportSortCopyWith(ReportSort value, $Res Function(ReportSort) _then) = _$ReportSortCopyWithImpl;
@useResult
$Res call({
 String key, bool descending
});




}
/// @nodoc
class _$ReportSortCopyWithImpl<$Res>
    implements $ReportSortCopyWith<$Res> {
  _$ReportSortCopyWithImpl(this._self, this._then);

  final ReportSort _self;
  final $Res Function(ReportSort) _then;

/// Create a copy of ReportSort
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? descending = null,}) {
  return _then(ReportSort(
null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,descending: null == descending ? _self.descending : descending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportSort].
extension ReportSortPatterns on ReportSort {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportSort value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportSort() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportSort value)  $default,){
final _that = this;
switch (_that) {
case _ReportSort():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportSort value)?  $default,){
final _that = this;
switch (_that) {
case _ReportSort() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  bool descending)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportSort() when $default != null:
return $default(_that.key,_that.descending);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  bool descending)  $default,) {final _that = this;
switch (_that) {
case _ReportSort():
return $default(_that.key,_that.descending);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  bool descending)?  $default,) {final _that = this;
switch (_that) {
case _ReportSort() when $default != null:
return $default(_that.key,_that.descending);case _:
  return null;

}
}

}

/// @nodoc


class _ReportSort extends ReportSort {
  const _ReportSort(this.key, {this.descending = false}): super._();
  

@override final  String key;
@override@JsonKey() final  bool descending;

/// Create a copy of ReportSort
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportSortCopyWith<_ReportSort> get copyWith => __$ReportSortCopyWithImpl<_ReportSort>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportSort&&(identical(other.key, key) || other.key == key)&&(identical(other.descending, descending) || other.descending == descending));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,descending);
}

@override
String toString() {
    return 'ReportSort(key: $key, descending: $descending)';
}


}

/// @nodoc
abstract mixin class _$ReportSortCopyWith<$Res> implements $ReportSortCopyWith<$Res> {
  factory _$ReportSortCopyWith(_ReportSort value, $Res Function(_ReportSort) _then) = __$ReportSortCopyWithImpl;
@override @useResult
$Res call({
 String key, bool descending
});




}
/// @nodoc
class __$ReportSortCopyWithImpl<$Res>
    implements _$ReportSortCopyWith<$Res> {
  __$ReportSortCopyWithImpl(this._self, this._then);

  final _ReportSort _self;
  final $Res Function(_ReportSort) _then;

/// Create a copy of ReportSort
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? descending = null,}) {
  return _then(_ReportSort(
null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,descending: null == descending ? _self.descending : descending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

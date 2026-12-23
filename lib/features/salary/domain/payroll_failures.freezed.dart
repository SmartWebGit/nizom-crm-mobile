// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_failures.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollBulkResult {

 int get requested; int get succeeded;/// What went through, approved or paid.
 num get succeededNetAmount;@JsonKey(name: 'items', fromJson: _readFailures) List<PayrollFailure> get failures;
/// Create a copy of PayrollBulkResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollBulkResultCopyWith<PayrollBulkResult> get copyWith => _$PayrollBulkResultCopyWithImpl<PayrollBulkResult>(this as PayrollBulkResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollBulkResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollBulkResult&&(identical(other.requested, _this.requested) || other.requested == _this.requested)&&(identical(other.succeeded, _this.succeeded) || other.succeeded == _this.succeeded)&&(identical(other.succeededNetAmount, _this.succeededNetAmount) || other.succeededNetAmount == _this.succeededNetAmount)&&const DeepCollectionEquality().equals(other.failures, _this.failures));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollBulkResult;
  return Object.hash(runtimeType,_this.requested,_this.succeeded,_this.succeededNetAmount,const DeepCollectionEquality().hash(_this.failures));
}

@override
String toString() {
  final _this = this as PayrollBulkResult;
  return 'PayrollBulkResult(requested: ${_this.requested}, succeeded: ${_this.succeeded}, succeededNetAmount: ${_this.succeededNetAmount}, failures: ${_this.failures})';
}


}

/// @nodoc
abstract mixin class $PayrollBulkResultCopyWith<$Res>  {
  factory $PayrollBulkResultCopyWith(PayrollBulkResult value, $Res Function(PayrollBulkResult) _then) = _$PayrollBulkResultCopyWithImpl;
@useResult
$Res call({
 int requested, int succeeded, num succeededNetAmount,@JsonKey(name: 'items', fromJson: _readFailures) List<PayrollFailure> failures
});




}
/// @nodoc
class _$PayrollBulkResultCopyWithImpl<$Res>
    implements $PayrollBulkResultCopyWith<$Res> {
  _$PayrollBulkResultCopyWithImpl(this._self, this._then);

  final PayrollBulkResult _self;
  final $Res Function(PayrollBulkResult) _then;

/// Create a copy of PayrollBulkResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requested = null,Object? succeeded = null,Object? succeededNetAmount = null,Object? failures = null,}) {
  return _then(PayrollBulkResult(
requested: null == requested ? _self.requested : requested // ignore: cast_nullable_to_non_nullable
as int,succeeded: null == succeeded ? _self.succeeded : succeeded // ignore: cast_nullable_to_non_nullable
as int,succeededNetAmount: null == succeededNetAmount ? _self.succeededNetAmount : succeededNetAmount // ignore: cast_nullable_to_non_nullable
as num,failures: null == failures ? _self.failures : failures // ignore: cast_nullable_to_non_nullable
as List<PayrollFailure>,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollBulkResult].
extension PayrollBulkResultPatterns on PayrollBulkResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollBulkResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollBulkResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollBulkResult value)  $default,){
final _that = this;
switch (_that) {
case _PayrollBulkResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollBulkResult value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollBulkResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int requested,  int succeeded,  num succeededNetAmount, @JsonKey(name: 'items', fromJson: _readFailures)  List<PayrollFailure> failures)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollBulkResult() when $default != null:
return $default(_that.requested,_that.succeeded,_that.succeededNetAmount,_that.failures);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int requested,  int succeeded,  num succeededNetAmount, @JsonKey(name: 'items', fromJson: _readFailures)  List<PayrollFailure> failures)  $default,) {final _that = this;
switch (_that) {
case _PayrollBulkResult():
return $default(_that.requested,_that.succeeded,_that.succeededNetAmount,_that.failures);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int requested,  int succeeded,  num succeededNetAmount, @JsonKey(name: 'items', fromJson: _readFailures)  List<PayrollFailure> failures)?  $default,) {final _that = this;
switch (_that) {
case _PayrollBulkResult() when $default != null:
return $default(_that.requested,_that.succeeded,_that.succeededNetAmount,_that.failures);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollBulkResult extends PayrollBulkResult {
  const _PayrollBulkResult({this.requested = 0, this.succeeded = 0, this.succeededNetAmount = 0, @JsonKey(name: 'items', fromJson: _readFailures)  List<PayrollFailure> failures = const <PayrollFailure>[]}): _failures = failures,super._();
  factory _PayrollBulkResult.fromJson(Map<String, dynamic> json) => _$PayrollBulkResultFromJson(json);

@override@JsonKey() final  int requested;
@override@JsonKey() final  int succeeded;
/// What went through, approved or paid.
@override@JsonKey() final  num succeededNetAmount;
 final  List<PayrollFailure> _failures;
@override@JsonKey(name: 'items', fromJson: _readFailures) List<PayrollFailure> get failures {
  if (_failures is EqualUnmodifiableListView) return _failures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_failures);
}


/// Create a copy of PayrollBulkResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollBulkResultCopyWith<_PayrollBulkResult> get copyWith => __$PayrollBulkResultCopyWithImpl<_PayrollBulkResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollBulkResult&&(identical(other.requested, requested) || other.requested == requested)&&(identical(other.succeeded, succeeded) || other.succeeded == succeeded)&&(identical(other.succeededNetAmount, succeededNetAmount) || other.succeededNetAmount == succeededNetAmount)&&const DeepCollectionEquality().equals(other.failures, _failures));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,requested,succeeded,succeededNetAmount,const DeepCollectionEquality().hash(_failures));
}

@override
String toString() {
    return 'PayrollBulkResult(requested: $requested, succeeded: $succeeded, succeededNetAmount: $succeededNetAmount, failures: $failures)';
}


}

/// @nodoc
abstract mixin class _$PayrollBulkResultCopyWith<$Res> implements $PayrollBulkResultCopyWith<$Res> {
  factory _$PayrollBulkResultCopyWith(_PayrollBulkResult value, $Res Function(_PayrollBulkResult) _then) = __$PayrollBulkResultCopyWithImpl;
@override @useResult
$Res call({
 int requested, int succeeded, num succeededNetAmount,@JsonKey(name: 'items', fromJson: _readFailures) List<PayrollFailure> failures
});




}
/// @nodoc
class __$PayrollBulkResultCopyWithImpl<$Res>
    implements _$PayrollBulkResultCopyWith<$Res> {
  __$PayrollBulkResultCopyWithImpl(this._self, this._then);

  final _PayrollBulkResult _self;
  final $Res Function(_PayrollBulkResult) _then;

/// Create a copy of PayrollBulkResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requested = null,Object? succeeded = null,Object? succeededNetAmount = null,Object? failures = null,}) {
  return _then(_PayrollBulkResult(
requested: null == requested ? _self.requested : requested // ignore: cast_nullable_to_non_nullable
as int,succeeded: null == succeeded ? _self.succeeded : succeeded // ignore: cast_nullable_to_non_nullable
as int,succeededNetAmount: null == succeededNetAmount ? _self.succeededNetAmount : succeededNetAmount // ignore: cast_nullable_to_non_nullable
as num,failures: null == failures ? _self._failures : failures // ignore: cast_nullable_to_non_nullable
as List<PayrollFailure>,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_preview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TransferSource {

@JsonKey(fromJson: looseInt) int? get lessonsPassed;@JsonKey(fromJson: looseInt) int? get lessonsTotal;/// Stays with the old group, for the lessons before the transfer day.
@JsonKey(defaultValue: 0) num get keptAmount;/// Still owed to the old group for the lessons passed.
@JsonKey(defaultValue: 0) num get debtAmount;/// Goes back to the wallet.
@JsonKey(defaultValue: 0) num get movedAmount;/// What "don't charge for the lessons passed" would let go.
@JsonKey(defaultValue: 0) num get waivableAmount;
/// Create a copy of TransferSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferSourceCopyWith<TransferSource> get copyWith => _$TransferSourceCopyWithImpl<TransferSource>(this as TransferSource, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferSource;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferSource&&(identical(other.lessonsPassed, _this.lessonsPassed) || other.lessonsPassed == _this.lessonsPassed)&&(identical(other.lessonsTotal, _this.lessonsTotal) || other.lessonsTotal == _this.lessonsTotal)&&(identical(other.keptAmount, _this.keptAmount) || other.keptAmount == _this.keptAmount)&&(identical(other.debtAmount, _this.debtAmount) || other.debtAmount == _this.debtAmount)&&(identical(other.movedAmount, _this.movedAmount) || other.movedAmount == _this.movedAmount)&&(identical(other.waivableAmount, _this.waivableAmount) || other.waivableAmount == _this.waivableAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransferSource;
  return Object.hash(runtimeType,_this.lessonsPassed,_this.lessonsTotal,_this.keptAmount,_this.debtAmount,_this.movedAmount,_this.waivableAmount);
}

@override
String toString() {
  final _this = this as TransferSource;
  return 'TransferSource(lessonsPassed: ${_this.lessonsPassed}, lessonsTotal: ${_this.lessonsTotal}, keptAmount: ${_this.keptAmount}, debtAmount: ${_this.debtAmount}, movedAmount: ${_this.movedAmount}, waivableAmount: ${_this.waivableAmount})';
}


}

/// @nodoc
abstract mixin class $TransferSourceCopyWith<$Res>  {
  factory $TransferSourceCopyWith(TransferSource value, $Res Function(TransferSource) _then) = _$TransferSourceCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: looseInt) int? lessonsPassed,@JsonKey(fromJson: looseInt) int? lessonsTotal,@JsonKey(defaultValue: 0) num keptAmount,@JsonKey(defaultValue: 0) num debtAmount,@JsonKey(defaultValue: 0) num movedAmount,@JsonKey(defaultValue: 0) num waivableAmount
});




}
/// @nodoc
class _$TransferSourceCopyWithImpl<$Res>
    implements $TransferSourceCopyWith<$Res> {
  _$TransferSourceCopyWithImpl(this._self, this._then);

  final TransferSource _self;
  final $Res Function(TransferSource) _then;

/// Create a copy of TransferSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lessonsPassed = freezed,Object? lessonsTotal = freezed,Object? keptAmount = null,Object? debtAmount = null,Object? movedAmount = null,Object? waivableAmount = null,}) {
  return _then(TransferSource(
lessonsPassed: freezed == lessonsPassed ? _self.lessonsPassed : lessonsPassed // ignore: cast_nullable_to_non_nullable
as int?,lessonsTotal: freezed == lessonsTotal ? _self.lessonsTotal : lessonsTotal // ignore: cast_nullable_to_non_nullable
as int?,keptAmount: null == keptAmount ? _self.keptAmount : keptAmount // ignore: cast_nullable_to_non_nullable
as num,debtAmount: null == debtAmount ? _self.debtAmount : debtAmount // ignore: cast_nullable_to_non_nullable
as num,movedAmount: null == movedAmount ? _self.movedAmount : movedAmount // ignore: cast_nullable_to_non_nullable
as num,waivableAmount: null == waivableAmount ? _self.waivableAmount : waivableAmount // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [TransferSource].
extension TransferSourcePatterns on TransferSource {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferSource value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferSource() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferSource value)  $default,){
final _that = this;
switch (_that) {
case _TransferSource():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferSource value)?  $default,){
final _that = this;
switch (_that) {
case _TransferSource() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: looseInt)  int? lessonsPassed, @JsonKey(fromJson: looseInt)  int? lessonsTotal, @JsonKey(defaultValue: 0)  num keptAmount, @JsonKey(defaultValue: 0)  num debtAmount, @JsonKey(defaultValue: 0)  num movedAmount, @JsonKey(defaultValue: 0)  num waivableAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferSource() when $default != null:
return $default(_that.lessonsPassed,_that.lessonsTotal,_that.keptAmount,_that.debtAmount,_that.movedAmount,_that.waivableAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: looseInt)  int? lessonsPassed, @JsonKey(fromJson: looseInt)  int? lessonsTotal, @JsonKey(defaultValue: 0)  num keptAmount, @JsonKey(defaultValue: 0)  num debtAmount, @JsonKey(defaultValue: 0)  num movedAmount, @JsonKey(defaultValue: 0)  num waivableAmount)  $default,) {final _that = this;
switch (_that) {
case _TransferSource():
return $default(_that.lessonsPassed,_that.lessonsTotal,_that.keptAmount,_that.debtAmount,_that.movedAmount,_that.waivableAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: looseInt)  int? lessonsPassed, @JsonKey(fromJson: looseInt)  int? lessonsTotal, @JsonKey(defaultValue: 0)  num keptAmount, @JsonKey(defaultValue: 0)  num debtAmount, @JsonKey(defaultValue: 0)  num movedAmount, @JsonKey(defaultValue: 0)  num waivableAmount)?  $default,) {final _that = this;
switch (_that) {
case _TransferSource() when $default != null:
return $default(_that.lessonsPassed,_that.lessonsTotal,_that.keptAmount,_that.debtAmount,_that.movedAmount,_that.waivableAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _TransferSource implements TransferSource {
  const _TransferSource({@JsonKey(fromJson: looseInt) this.lessonsPassed, @JsonKey(fromJson: looseInt) this.lessonsTotal, @JsonKey(defaultValue: 0) required this.keptAmount, @JsonKey(defaultValue: 0) required this.debtAmount, @JsonKey(defaultValue: 0) required this.movedAmount, @JsonKey(defaultValue: 0) required this.waivableAmount});
  factory _TransferSource.fromJson(Map<String, dynamic> json) => _$TransferSourceFromJson(json);

@override@JsonKey(fromJson: looseInt) final  int? lessonsPassed;
@override@JsonKey(fromJson: looseInt) final  int? lessonsTotal;
/// Stays with the old group, for the lessons before the transfer day.
@override@JsonKey(defaultValue: 0) final  num keptAmount;
/// Still owed to the old group for the lessons passed.
@override@JsonKey(defaultValue: 0) final  num debtAmount;
/// Goes back to the wallet.
@override@JsonKey(defaultValue: 0) final  num movedAmount;
/// What "don't charge for the lessons passed" would let go.
@override@JsonKey(defaultValue: 0) final  num waivableAmount;

/// Create a copy of TransferSource
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferSourceCopyWith<_TransferSource> get copyWith => __$TransferSourceCopyWithImpl<_TransferSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferSource&&(identical(other.lessonsPassed, lessonsPassed) || other.lessonsPassed == lessonsPassed)&&(identical(other.lessonsTotal, lessonsTotal) || other.lessonsTotal == lessonsTotal)&&(identical(other.keptAmount, keptAmount) || other.keptAmount == keptAmount)&&(identical(other.debtAmount, debtAmount) || other.debtAmount == debtAmount)&&(identical(other.movedAmount, movedAmount) || other.movedAmount == movedAmount)&&(identical(other.waivableAmount, waivableAmount) || other.waivableAmount == waivableAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lessonsPassed,lessonsTotal,keptAmount,debtAmount,movedAmount,waivableAmount);
}

@override
String toString() {
    return 'TransferSource(lessonsPassed: $lessonsPassed, lessonsTotal: $lessonsTotal, keptAmount: $keptAmount, debtAmount: $debtAmount, movedAmount: $movedAmount, waivableAmount: $waivableAmount)';
}


}

/// @nodoc
abstract mixin class _$TransferSourceCopyWith<$Res> implements $TransferSourceCopyWith<$Res> {
  factory _$TransferSourceCopyWith(_TransferSource value, $Res Function(_TransferSource) _then) = __$TransferSourceCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: looseInt) int? lessonsPassed,@JsonKey(fromJson: looseInt) int? lessonsTotal,@JsonKey(defaultValue: 0) num keptAmount,@JsonKey(defaultValue: 0) num debtAmount,@JsonKey(defaultValue: 0) num movedAmount,@JsonKey(defaultValue: 0) num waivableAmount
});




}
/// @nodoc
class __$TransferSourceCopyWithImpl<$Res>
    implements _$TransferSourceCopyWith<$Res> {
  __$TransferSourceCopyWithImpl(this._self, this._then);

  final _TransferSource _self;
  final $Res Function(_TransferSource) _then;

/// Create a copy of TransferSource
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lessonsPassed = freezed,Object? lessonsTotal = freezed,Object? keptAmount = null,Object? debtAmount = null,Object? movedAmount = null,Object? waivableAmount = null,}) {
  return _then(_TransferSource(
lessonsPassed: freezed == lessonsPassed ? _self.lessonsPassed : lessonsPassed // ignore: cast_nullable_to_non_nullable
as int?,lessonsTotal: freezed == lessonsTotal ? _self.lessonsTotal : lessonsTotal // ignore: cast_nullable_to_non_nullable
as int?,keptAmount: null == keptAmount ? _self.keptAmount : keptAmount // ignore: cast_nullable_to_non_nullable
as num,debtAmount: null == debtAmount ? _self.debtAmount : debtAmount // ignore: cast_nullable_to_non_nullable
as num,movedAmount: null == movedAmount ? _self.movedAmount : movedAmount // ignore: cast_nullable_to_non_nullable
as num,waivableAmount: null == waivableAmount ? _self.waivableAmount : waivableAmount // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$TransferTarget {

@JsonKey(fromJson: looseInt) int? get lessonsLeft;@JsonKey(fromJson: looseInt) int? get lessonsTotal;/// What will be charged: the calculated or the manager's own amount.
@JsonKey(defaultValue: 0) num get amount;@JsonKey(defaultValue: 0) num get maxManualAmount;/// The same, also limited by the money there is.
 num? get maxAffordableManualAmount;/// Both sums of "in full / for the lessons left"; `null` when there is nothing to choose.
 num? get fullAmount; num? get lessonsAmount;
/// Create a copy of TransferTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferTargetCopyWith<TransferTarget> get copyWith => _$TransferTargetCopyWithImpl<TransferTarget>(this as TransferTarget, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferTarget&&(identical(other.lessonsLeft, _this.lessonsLeft) || other.lessonsLeft == _this.lessonsLeft)&&(identical(other.lessonsTotal, _this.lessonsTotal) || other.lessonsTotal == _this.lessonsTotal)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.maxManualAmount, _this.maxManualAmount) || other.maxManualAmount == _this.maxManualAmount)&&(identical(other.maxAffordableManualAmount, _this.maxAffordableManualAmount) || other.maxAffordableManualAmount == _this.maxAffordableManualAmount)&&(identical(other.fullAmount, _this.fullAmount) || other.fullAmount == _this.fullAmount)&&(identical(other.lessonsAmount, _this.lessonsAmount) || other.lessonsAmount == _this.lessonsAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransferTarget;
  return Object.hash(runtimeType,_this.lessonsLeft,_this.lessonsTotal,_this.amount,_this.maxManualAmount,_this.maxAffordableManualAmount,_this.fullAmount,_this.lessonsAmount);
}

@override
String toString() {
  final _this = this as TransferTarget;
  return 'TransferTarget(lessonsLeft: ${_this.lessonsLeft}, lessonsTotal: ${_this.lessonsTotal}, amount: ${_this.amount}, maxManualAmount: ${_this.maxManualAmount}, maxAffordableManualAmount: ${_this.maxAffordableManualAmount}, fullAmount: ${_this.fullAmount}, lessonsAmount: ${_this.lessonsAmount})';
}


}

/// @nodoc
abstract mixin class $TransferTargetCopyWith<$Res>  {
  factory $TransferTargetCopyWith(TransferTarget value, $Res Function(TransferTarget) _then) = _$TransferTargetCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: looseInt) int? lessonsLeft,@JsonKey(fromJson: looseInt) int? lessonsTotal,@JsonKey(defaultValue: 0) num amount,@JsonKey(defaultValue: 0) num maxManualAmount, num? maxAffordableManualAmount, num? fullAmount, num? lessonsAmount
});




}
/// @nodoc
class _$TransferTargetCopyWithImpl<$Res>
    implements $TransferTargetCopyWith<$Res> {
  _$TransferTargetCopyWithImpl(this._self, this._then);

  final TransferTarget _self;
  final $Res Function(TransferTarget) _then;

/// Create a copy of TransferTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lessonsLeft = freezed,Object? lessonsTotal = freezed,Object? amount = null,Object? maxManualAmount = null,Object? maxAffordableManualAmount = freezed,Object? fullAmount = freezed,Object? lessonsAmount = freezed,}) {
  return _then(TransferTarget(
lessonsLeft: freezed == lessonsLeft ? _self.lessonsLeft : lessonsLeft // ignore: cast_nullable_to_non_nullable
as int?,lessonsTotal: freezed == lessonsTotal ? _self.lessonsTotal : lessonsTotal // ignore: cast_nullable_to_non_nullable
as int?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,maxManualAmount: null == maxManualAmount ? _self.maxManualAmount : maxManualAmount // ignore: cast_nullable_to_non_nullable
as num,maxAffordableManualAmount: freezed == maxAffordableManualAmount ? _self.maxAffordableManualAmount : maxAffordableManualAmount // ignore: cast_nullable_to_non_nullable
as num?,fullAmount: freezed == fullAmount ? _self.fullAmount : fullAmount // ignore: cast_nullable_to_non_nullable
as num?,lessonsAmount: freezed == lessonsAmount ? _self.lessonsAmount : lessonsAmount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [TransferTarget].
extension TransferTargetPatterns on TransferTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferTarget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferTarget value)  $default,){
final _that = this;
switch (_that) {
case _TransferTarget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferTarget value)?  $default,){
final _that = this;
switch (_that) {
case _TransferTarget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: looseInt)  int? lessonsLeft, @JsonKey(fromJson: looseInt)  int? lessonsTotal, @JsonKey(defaultValue: 0)  num amount, @JsonKey(defaultValue: 0)  num maxManualAmount,  num? maxAffordableManualAmount,  num? fullAmount,  num? lessonsAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferTarget() when $default != null:
return $default(_that.lessonsLeft,_that.lessonsTotal,_that.amount,_that.maxManualAmount,_that.maxAffordableManualAmount,_that.fullAmount,_that.lessonsAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: looseInt)  int? lessonsLeft, @JsonKey(fromJson: looseInt)  int? lessonsTotal, @JsonKey(defaultValue: 0)  num amount, @JsonKey(defaultValue: 0)  num maxManualAmount,  num? maxAffordableManualAmount,  num? fullAmount,  num? lessonsAmount)  $default,) {final _that = this;
switch (_that) {
case _TransferTarget():
return $default(_that.lessonsLeft,_that.lessonsTotal,_that.amount,_that.maxManualAmount,_that.maxAffordableManualAmount,_that.fullAmount,_that.lessonsAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: looseInt)  int? lessonsLeft, @JsonKey(fromJson: looseInt)  int? lessonsTotal, @JsonKey(defaultValue: 0)  num amount, @JsonKey(defaultValue: 0)  num maxManualAmount,  num? maxAffordableManualAmount,  num? fullAmount,  num? lessonsAmount)?  $default,) {final _that = this;
switch (_that) {
case _TransferTarget() when $default != null:
return $default(_that.lessonsLeft,_that.lessonsTotal,_that.amount,_that.maxManualAmount,_that.maxAffordableManualAmount,_that.fullAmount,_that.lessonsAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _TransferTarget extends TransferTarget {
  const _TransferTarget({@JsonKey(fromJson: looseInt) this.lessonsLeft, @JsonKey(fromJson: looseInt) this.lessonsTotal, @JsonKey(defaultValue: 0) required this.amount, @JsonKey(defaultValue: 0) required this.maxManualAmount, this.maxAffordableManualAmount, this.fullAmount, this.lessonsAmount}): super._();
  factory _TransferTarget.fromJson(Map<String, dynamic> json) => _$TransferTargetFromJson(json);

@override@JsonKey(fromJson: looseInt) final  int? lessonsLeft;
@override@JsonKey(fromJson: looseInt) final  int? lessonsTotal;
/// What will be charged: the calculated or the manager's own amount.
@override@JsonKey(defaultValue: 0) final  num amount;
@override@JsonKey(defaultValue: 0) final  num maxManualAmount;
/// The same, also limited by the money there is.
@override final  num? maxAffordableManualAmount;
/// Both sums of "in full / for the lessons left"; `null` when there is nothing to choose.
@override final  num? fullAmount;
@override final  num? lessonsAmount;

/// Create a copy of TransferTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferTargetCopyWith<_TransferTarget> get copyWith => __$TransferTargetCopyWithImpl<_TransferTarget>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferTarget&&(identical(other.lessonsLeft, lessonsLeft) || other.lessonsLeft == lessonsLeft)&&(identical(other.lessonsTotal, lessonsTotal) || other.lessonsTotal == lessonsTotal)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.maxManualAmount, maxManualAmount) || other.maxManualAmount == maxManualAmount)&&(identical(other.maxAffordableManualAmount, maxAffordableManualAmount) || other.maxAffordableManualAmount == maxAffordableManualAmount)&&(identical(other.fullAmount, fullAmount) || other.fullAmount == fullAmount)&&(identical(other.lessonsAmount, lessonsAmount) || other.lessonsAmount == lessonsAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lessonsLeft,lessonsTotal,amount,maxManualAmount,maxAffordableManualAmount,fullAmount,lessonsAmount);
}

@override
String toString() {
    return 'TransferTarget(lessonsLeft: $lessonsLeft, lessonsTotal: $lessonsTotal, amount: $amount, maxManualAmount: $maxManualAmount, maxAffordableManualAmount: $maxAffordableManualAmount, fullAmount: $fullAmount, lessonsAmount: $lessonsAmount)';
}


}

/// @nodoc
abstract mixin class _$TransferTargetCopyWith<$Res> implements $TransferTargetCopyWith<$Res> {
  factory _$TransferTargetCopyWith(_TransferTarget value, $Res Function(_TransferTarget) _then) = __$TransferTargetCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: looseInt) int? lessonsLeft,@JsonKey(fromJson: looseInt) int? lessonsTotal,@JsonKey(defaultValue: 0) num amount,@JsonKey(defaultValue: 0) num maxManualAmount, num? maxAffordableManualAmount, num? fullAmount, num? lessonsAmount
});




}
/// @nodoc
class __$TransferTargetCopyWithImpl<$Res>
    implements _$TransferTargetCopyWith<$Res> {
  __$TransferTargetCopyWithImpl(this._self, this._then);

  final _TransferTarget _self;
  final $Res Function(_TransferTarget) _then;

/// Create a copy of TransferTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lessonsLeft = freezed,Object? lessonsTotal = freezed,Object? amount = null,Object? maxManualAmount = null,Object? maxAffordableManualAmount = freezed,Object? fullAmount = freezed,Object? lessonsAmount = freezed,}) {
  return _then(_TransferTarget(
lessonsLeft: freezed == lessonsLeft ? _self.lessonsLeft : lessonsLeft // ignore: cast_nullable_to_non_nullable
as int?,lessonsTotal: freezed == lessonsTotal ? _self.lessonsTotal : lessonsTotal // ignore: cast_nullable_to_non_nullable
as int?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,maxManualAmount: null == maxManualAmount ? _self.maxManualAmount : maxManualAmount // ignore: cast_nullable_to_non_nullable
as num,maxAffordableManualAmount: freezed == maxAffordableManualAmount ? _self.maxAffordableManualAmount : maxAffordableManualAmount // ignore: cast_nullable_to_non_nullable
as num?,fullAmount: freezed == fullAmount ? _self.fullAmount : fullAmount // ignore: cast_nullable_to_non_nullable
as num?,lessonsAmount: freezed == lessonsAmount ? _self.lessonsAmount : lessonsAmount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}


/// @nodoc
mixin _$TransferWallet {

@JsonKey(defaultValue: 0) num get balanceAfter;/// How much will be missing: it becomes a debt in the new group.
@JsonKey(defaultValue: 0) num get shortfall;
/// Create a copy of TransferWallet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferWalletCopyWith<TransferWallet> get copyWith => _$TransferWalletCopyWithImpl<TransferWallet>(this as TransferWallet, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferWallet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferWallet&&(identical(other.balanceAfter, _this.balanceAfter) || other.balanceAfter == _this.balanceAfter)&&(identical(other.shortfall, _this.shortfall) || other.shortfall == _this.shortfall));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransferWallet;
  return Object.hash(runtimeType,_this.balanceAfter,_this.shortfall);
}

@override
String toString() {
  final _this = this as TransferWallet;
  return 'TransferWallet(balanceAfter: ${_this.balanceAfter}, shortfall: ${_this.shortfall})';
}


}

/// @nodoc
abstract mixin class $TransferWalletCopyWith<$Res>  {
  factory $TransferWalletCopyWith(TransferWallet value, $Res Function(TransferWallet) _then) = _$TransferWalletCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) num balanceAfter,@JsonKey(defaultValue: 0) num shortfall
});




}
/// @nodoc
class _$TransferWalletCopyWithImpl<$Res>
    implements $TransferWalletCopyWith<$Res> {
  _$TransferWalletCopyWithImpl(this._self, this._then);

  final TransferWallet _self;
  final $Res Function(TransferWallet) _then;

/// Create a copy of TransferWallet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? balanceAfter = null,Object? shortfall = null,}) {
  return _then(TransferWallet(
balanceAfter: null == balanceAfter ? _self.balanceAfter : balanceAfter // ignore: cast_nullable_to_non_nullable
as num,shortfall: null == shortfall ? _self.shortfall : shortfall // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [TransferWallet].
extension TransferWalletPatterns on TransferWallet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferWallet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferWallet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferWallet value)  $default,){
final _that = this;
switch (_that) {
case _TransferWallet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferWallet value)?  $default,){
final _that = this;
switch (_that) {
case _TransferWallet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  num balanceAfter, @JsonKey(defaultValue: 0)  num shortfall)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferWallet() when $default != null:
return $default(_that.balanceAfter,_that.shortfall);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  num balanceAfter, @JsonKey(defaultValue: 0)  num shortfall)  $default,) {final _that = this;
switch (_that) {
case _TransferWallet():
return $default(_that.balanceAfter,_that.shortfall);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  num balanceAfter, @JsonKey(defaultValue: 0)  num shortfall)?  $default,) {final _that = this;
switch (_that) {
case _TransferWallet() when $default != null:
return $default(_that.balanceAfter,_that.shortfall);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _TransferWallet implements TransferWallet {
  const _TransferWallet({@JsonKey(defaultValue: 0) required this.balanceAfter, @JsonKey(defaultValue: 0) required this.shortfall});
  factory _TransferWallet.fromJson(Map<String, dynamic> json) => _$TransferWalletFromJson(json);

@override@JsonKey(defaultValue: 0) final  num balanceAfter;
/// How much will be missing: it becomes a debt in the new group.
@override@JsonKey(defaultValue: 0) final  num shortfall;

/// Create a copy of TransferWallet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferWalletCopyWith<_TransferWallet> get copyWith => __$TransferWalletCopyWithImpl<_TransferWallet>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferWallet&&(identical(other.balanceAfter, balanceAfter) || other.balanceAfter == balanceAfter)&&(identical(other.shortfall, shortfall) || other.shortfall == shortfall));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,balanceAfter,shortfall);
}

@override
String toString() {
    return 'TransferWallet(balanceAfter: $balanceAfter, shortfall: $shortfall)';
}


}

/// @nodoc
abstract mixin class _$TransferWalletCopyWith<$Res> implements $TransferWalletCopyWith<$Res> {
  factory _$TransferWalletCopyWith(_TransferWallet value, $Res Function(_TransferWallet) _then) = __$TransferWalletCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) num balanceAfter,@JsonKey(defaultValue: 0) num shortfall
});




}
/// @nodoc
class __$TransferWalletCopyWithImpl<$Res>
    implements _$TransferWalletCopyWith<$Res> {
  __$TransferWalletCopyWithImpl(this._self, this._then);

  final _TransferWallet _self;
  final $Res Function(_TransferWallet) _then;

/// Create a copy of TransferWallet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? balanceAfter = null,Object? shortfall = null,}) {
  return _then(_TransferWallet(
balanceAfter: null == balanceAfter ? _self.balanceAfter : balanceAfter // ignore: cast_nullable_to_non_nullable
as num,shortfall: null == shortfall ? _self.shortfall : shortfall // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$TransferStudent {

@JsonKey(defaultValue: 0) int get studentId;@JsonKey(defaultValue: '') String get studentName;/// `false`: the student is skipped, [warnings] say why.
@JsonKey(defaultValue: false) bool get canTransfer;@JsonKey(defaultValue: <String>[]) List<String> get warnings;/// Sent back on confirm.
 String? get fingerprint; TransferSource? get source; TransferTarget? get target; TransferWallet? get wallet;
/// Create a copy of TransferStudent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferStudentCopyWith<TransferStudent> get copyWith => _$TransferStudentCopyWithImpl<TransferStudent>(this as TransferStudent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferStudent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferStudent&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.studentName, _this.studentName) || other.studentName == _this.studentName)&&(identical(other.canTransfer, _this.canTransfer) || other.canTransfer == _this.canTransfer)&&const DeepCollectionEquality().equals(other.warnings, _this.warnings)&&(identical(other.fingerprint, _this.fingerprint) || other.fingerprint == _this.fingerprint)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.wallet, _this.wallet) || other.wallet == _this.wallet));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransferStudent;
  return Object.hash(runtimeType,_this.studentId,_this.studentName,_this.canTransfer,const DeepCollectionEquality().hash(_this.warnings),_this.fingerprint,_this.source,_this.target,_this.wallet);
}

@override
String toString() {
  final _this = this as TransferStudent;
  return 'TransferStudent(studentId: ${_this.studentId}, studentName: ${_this.studentName}, canTransfer: ${_this.canTransfer}, warnings: ${_this.warnings}, fingerprint: ${_this.fingerprint}, source: ${_this.source}, target: ${_this.target}, wallet: ${_this.wallet})';
}


}

/// @nodoc
abstract mixin class $TransferStudentCopyWith<$Res>  {
  factory $TransferStudentCopyWith(TransferStudent value, $Res Function(TransferStudent) _then) = _$TransferStudentCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(defaultValue: '') String studentName,@JsonKey(defaultValue: false) bool canTransfer,@JsonKey(defaultValue: <String>[]) List<String> warnings, String? fingerprint, TransferSource? source, TransferTarget? target, TransferWallet? wallet
});


$TransferSourceCopyWith<$Res>? get source;$TransferTargetCopyWith<$Res>? get target;$TransferWalletCopyWith<$Res>? get wallet;

}
/// @nodoc
class _$TransferStudentCopyWithImpl<$Res>
    implements $TransferStudentCopyWith<$Res> {
  _$TransferStudentCopyWithImpl(this._self, this._then);

  final TransferStudent _self;
  final $Res Function(TransferStudent) _then;

/// Create a copy of TransferStudent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,Object? studentName = null,Object? canTransfer = null,Object? warnings = null,Object? fingerprint = freezed,Object? source = freezed,Object? target = freezed,Object? wallet = freezed,}) {
  return _then(TransferStudent(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,studentName: null == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String,canTransfer: null == canTransfer ? _self.canTransfer : canTransfer // ignore: cast_nullable_to_non_nullable
as bool,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,fingerprint: freezed == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as TransferSource?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as TransferTarget?,wallet: freezed == wallet ? _self.wallet : wallet // ignore: cast_nullable_to_non_nullable
as TransferWallet?,
  ));
}
/// Create a copy of TransferStudent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferSourceCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $TransferSourceCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}/// Create a copy of TransferStudent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferTargetCopyWith<$Res>? get target {
    if (_self.target == null) {
    return null;
  }

  return $TransferTargetCopyWith<$Res>(_self.target!, (value) {
    return _then(_self.copyWith(target: value));
  });
}/// Create a copy of TransferStudent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferWalletCopyWith<$Res>? get wallet {
    if (_self.wallet == null) {
    return null;
  }

  return $TransferWalletCopyWith<$Res>(_self.wallet!, (value) {
    return _then(_self.copyWith(wallet: value));
  });
}
}


/// Adds pattern-matching-related methods to [TransferStudent].
extension TransferStudentPatterns on TransferStudent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferStudent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferStudent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferStudent value)  $default,){
final _that = this;
switch (_that) {
case _TransferStudent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferStudent value)?  $default,){
final _that = this;
switch (_that) {
case _TransferStudent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String studentName, @JsonKey(defaultValue: false)  bool canTransfer, @JsonKey(defaultValue: <String>[])  List<String> warnings,  String? fingerprint,  TransferSource? source,  TransferTarget? target,  TransferWallet? wallet)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferStudent() when $default != null:
return $default(_that.studentId,_that.studentName,_that.canTransfer,_that.warnings,_that.fingerprint,_that.source,_that.target,_that.wallet);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String studentName, @JsonKey(defaultValue: false)  bool canTransfer, @JsonKey(defaultValue: <String>[])  List<String> warnings,  String? fingerprint,  TransferSource? source,  TransferTarget? target,  TransferWallet? wallet)  $default,) {final _that = this;
switch (_that) {
case _TransferStudent():
return $default(_that.studentId,_that.studentName,_that.canTransfer,_that.warnings,_that.fingerprint,_that.source,_that.target,_that.wallet);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String studentName, @JsonKey(defaultValue: false)  bool canTransfer, @JsonKey(defaultValue: <String>[])  List<String> warnings,  String? fingerprint,  TransferSource? source,  TransferTarget? target,  TransferWallet? wallet)?  $default,) {final _that = this;
switch (_that) {
case _TransferStudent() when $default != null:
return $default(_that.studentId,_that.studentName,_that.canTransfer,_that.warnings,_that.fingerprint,_that.source,_that.target,_that.wallet);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _TransferStudent extends TransferStudent {
  const _TransferStudent({@JsonKey(defaultValue: 0) required this.studentId, @JsonKey(defaultValue: '') required this.studentName, @JsonKey(defaultValue: false) required this.canTransfer, @JsonKey(defaultValue: <String>[]) required  List<String> warnings, this.fingerprint, this.source, this.target, this.wallet}): _warnings = warnings,super._();
  factory _TransferStudent.fromJson(Map<String, dynamic> json) => _$TransferStudentFromJson(json);

@override@JsonKey(defaultValue: 0) final  int studentId;
@override@JsonKey(defaultValue: '') final  String studentName;
/// `false`: the student is skipped, [warnings] say why.
@override@JsonKey(defaultValue: false) final  bool canTransfer;
 final  List<String> _warnings;
@override@JsonKey(defaultValue: <String>[]) List<String> get warnings {
  if (_warnings is EqualUnmodifiableListView) return _warnings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warnings);
}

/// Sent back on confirm.
@override final  String? fingerprint;
@override final  TransferSource? source;
@override final  TransferTarget? target;
@override final  TransferWallet? wallet;

/// Create a copy of TransferStudent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferStudentCopyWith<_TransferStudent> get copyWith => __$TransferStudentCopyWithImpl<_TransferStudent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferStudent&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.studentName, studentName) || other.studentName == studentName)&&(identical(other.canTransfer, canTransfer) || other.canTransfer == canTransfer)&&const DeepCollectionEquality().equals(other.warnings, _warnings)&&(identical(other.fingerprint, fingerprint) || other.fingerprint == fingerprint)&&(identical(other.source, source) || other.source == source)&&(identical(other.target, target) || other.target == target)&&(identical(other.wallet, wallet) || other.wallet == wallet));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId,studentName,canTransfer,const DeepCollectionEquality().hash(_warnings),fingerprint,source,target,wallet);
}

@override
String toString() {
    return 'TransferStudent(studentId: $studentId, studentName: $studentName, canTransfer: $canTransfer, warnings: $warnings, fingerprint: $fingerprint, source: $source, target: $target, wallet: $wallet)';
}


}

/// @nodoc
abstract mixin class _$TransferStudentCopyWith<$Res> implements $TransferStudentCopyWith<$Res> {
  factory _$TransferStudentCopyWith(_TransferStudent value, $Res Function(_TransferStudent) _then) = __$TransferStudentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(defaultValue: '') String studentName,@JsonKey(defaultValue: false) bool canTransfer,@JsonKey(defaultValue: <String>[]) List<String> warnings, String? fingerprint, TransferSource? source, TransferTarget? target, TransferWallet? wallet
});


@override $TransferSourceCopyWith<$Res>? get source;@override $TransferTargetCopyWith<$Res>? get target;@override $TransferWalletCopyWith<$Res>? get wallet;

}
/// @nodoc
class __$TransferStudentCopyWithImpl<$Res>
    implements _$TransferStudentCopyWith<$Res> {
  __$TransferStudentCopyWithImpl(this._self, this._then);

  final _TransferStudent _self;
  final $Res Function(_TransferStudent) _then;

/// Create a copy of TransferStudent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,Object? studentName = null,Object? canTransfer = null,Object? warnings = null,Object? fingerprint = freezed,Object? source = freezed,Object? target = freezed,Object? wallet = freezed,}) {
  return _then(_TransferStudent(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,studentName: null == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String,canTransfer: null == canTransfer ? _self.canTransfer : canTransfer // ignore: cast_nullable_to_non_nullable
as bool,warnings: null == warnings ? _self._warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,fingerprint: freezed == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as TransferSource?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as TransferTarget?,wallet: freezed == wallet ? _self.wallet : wallet // ignore: cast_nullable_to_non_nullable
as TransferWallet?,
  ));
}

/// Create a copy of TransferStudent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferSourceCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $TransferSourceCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}/// Create a copy of TransferStudent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferTargetCopyWith<$Res>? get target {
    if (_self.target == null) {
    return null;
  }

  return $TransferTargetCopyWith<$Res>(_self.target!, (value) {
    return _then(_self.copyWith(target: value));
  });
}/// Create a copy of TransferStudent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferWalletCopyWith<$Res>? get wallet {
    if (_self.wallet == null) {
    return null;
  }

  return $TransferWalletCopyWith<$Res>(_self.wallet!, (value) {
    return _then(_self.copyWith(wallet: value));
  });
}
}


/// @nodoc
mixin _$TransferPreview {

@JsonKey(defaultValue: <TransferStudent>[]) List<TransferStudent> get students;
/// Create a copy of TransferPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferPreviewCopyWith<TransferPreview> get copyWith => _$TransferPreviewCopyWithImpl<TransferPreview>(this as TransferPreview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferPreview&&const DeepCollectionEquality().equals(other.students, _this.students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransferPreview;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.students));
}

@override
String toString() {
  final _this = this as TransferPreview;
  return 'TransferPreview(students: ${_this.students})';
}


}

/// @nodoc
abstract mixin class $TransferPreviewCopyWith<$Res>  {
  factory $TransferPreviewCopyWith(TransferPreview value, $Res Function(TransferPreview) _then) = _$TransferPreviewCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: <TransferStudent>[]) List<TransferStudent> students
});




}
/// @nodoc
class _$TransferPreviewCopyWithImpl<$Res>
    implements $TransferPreviewCopyWith<$Res> {
  _$TransferPreviewCopyWithImpl(this._self, this._then);

  final TransferPreview _self;
  final $Res Function(TransferPreview) _then;

/// Create a copy of TransferPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? students = null,}) {
  return _then(TransferPreview(
students: null == students ? _self.students : students // ignore: cast_nullable_to_non_nullable
as List<TransferStudent>,
  ));
}

}


/// Adds pattern-matching-related methods to [TransferPreview].
extension TransferPreviewPatterns on TransferPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferPreview value)  $default,){
final _that = this;
switch (_that) {
case _TransferPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferPreview value)?  $default,){
final _that = this;
switch (_that) {
case _TransferPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: <TransferStudent>[])  List<TransferStudent> students)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferPreview() when $default != null:
return $default(_that.students);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: <TransferStudent>[])  List<TransferStudent> students)  $default,) {final _that = this;
switch (_that) {
case _TransferPreview():
return $default(_that.students);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: <TransferStudent>[])  List<TransferStudent> students)?  $default,) {final _that = this;
switch (_that) {
case _TransferPreview() when $default != null:
return $default(_that.students);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _TransferPreview extends TransferPreview {
  const _TransferPreview({@JsonKey(defaultValue: <TransferStudent>[]) required  List<TransferStudent> students}): _students = students,super._();
  factory _TransferPreview.fromJson(Map<String, dynamic> json) => _$TransferPreviewFromJson(json);

 final  List<TransferStudent> _students;
@override@JsonKey(defaultValue: <TransferStudent>[]) List<TransferStudent> get students {
  if (_students is EqualUnmodifiableListView) return _students;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_students);
}


/// Create a copy of TransferPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferPreviewCopyWith<_TransferPreview> get copyWith => __$TransferPreviewCopyWithImpl<_TransferPreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferPreview&&const DeepCollectionEquality().equals(other.students, _students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_students));
}

@override
String toString() {
    return 'TransferPreview(students: $students)';
}


}

/// @nodoc
abstract mixin class _$TransferPreviewCopyWith<$Res> implements $TransferPreviewCopyWith<$Res> {
  factory _$TransferPreviewCopyWith(_TransferPreview value, $Res Function(_TransferPreview) _then) = __$TransferPreviewCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: <TransferStudent>[]) List<TransferStudent> students
});




}
/// @nodoc
class __$TransferPreviewCopyWithImpl<$Res>
    implements _$TransferPreviewCopyWith<$Res> {
  __$TransferPreviewCopyWithImpl(this._self, this._then);

  final _TransferPreview _self;
  final $Res Function(_TransferPreview) _then;

/// Create a copy of TransferPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? students = null,}) {
  return _then(_TransferPreview(
students: null == students ? _self._students : students // ignore: cast_nullable_to_non_nullable
as List<TransferStudent>,
  ));
}


}


/// @nodoc
mixin _$TransferResult {

@JsonKey(defaultValue: 0) int get movedCount;@JsonKey(defaultValue: <TransferResultStudent>[]) List<TransferResultStudent> get students;
/// Create a copy of TransferResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferResultCopyWith<TransferResult> get copyWith => _$TransferResultCopyWithImpl<TransferResult>(this as TransferResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferResult&&(identical(other.movedCount, _this.movedCount) || other.movedCount == _this.movedCount)&&const DeepCollectionEquality().equals(other.students, _this.students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransferResult;
  return Object.hash(runtimeType,_this.movedCount,const DeepCollectionEquality().hash(_this.students));
}

@override
String toString() {
  final _this = this as TransferResult;
  return 'TransferResult(movedCount: ${_this.movedCount}, students: ${_this.students})';
}


}

/// @nodoc
abstract mixin class $TransferResultCopyWith<$Res>  {
  factory $TransferResultCopyWith(TransferResult value, $Res Function(TransferResult) _then) = _$TransferResultCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int movedCount,@JsonKey(defaultValue: <TransferResultStudent>[]) List<TransferResultStudent> students
});




}
/// @nodoc
class _$TransferResultCopyWithImpl<$Res>
    implements $TransferResultCopyWith<$Res> {
  _$TransferResultCopyWithImpl(this._self, this._then);

  final TransferResult _self;
  final $Res Function(TransferResult) _then;

/// Create a copy of TransferResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? movedCount = null,Object? students = null,}) {
  return _then(TransferResult(
movedCount: null == movedCount ? _self.movedCount : movedCount // ignore: cast_nullable_to_non_nullable
as int,students: null == students ? _self.students : students // ignore: cast_nullable_to_non_nullable
as List<TransferResultStudent>,
  ));
}

}


/// Adds pattern-matching-related methods to [TransferResult].
extension TransferResultPatterns on TransferResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferResult value)  $default,){
final _that = this;
switch (_that) {
case _TransferResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferResult value)?  $default,){
final _that = this;
switch (_that) {
case _TransferResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int movedCount, @JsonKey(defaultValue: <TransferResultStudent>[])  List<TransferResultStudent> students)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferResult() when $default != null:
return $default(_that.movedCount,_that.students);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int movedCount, @JsonKey(defaultValue: <TransferResultStudent>[])  List<TransferResultStudent> students)  $default,) {final _that = this;
switch (_that) {
case _TransferResult():
return $default(_that.movedCount,_that.students);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int movedCount, @JsonKey(defaultValue: <TransferResultStudent>[])  List<TransferResultStudent> students)?  $default,) {final _that = this;
switch (_that) {
case _TransferResult() when $default != null:
return $default(_that.movedCount,_that.students);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _TransferResult extends TransferResult {
  const _TransferResult({@JsonKey(defaultValue: 0) required this.movedCount, @JsonKey(defaultValue: <TransferResultStudent>[]) required  List<TransferResultStudent> students}): _students = students,super._();
  factory _TransferResult.fromJson(Map<String, dynamic> json) => _$TransferResultFromJson(json);

@override@JsonKey(defaultValue: 0) final  int movedCount;
 final  List<TransferResultStudent> _students;
@override@JsonKey(defaultValue: <TransferResultStudent>[]) List<TransferResultStudent> get students {
  if (_students is EqualUnmodifiableListView) return _students;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_students);
}


/// Create a copy of TransferResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferResultCopyWith<_TransferResult> get copyWith => __$TransferResultCopyWithImpl<_TransferResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferResult&&(identical(other.movedCount, movedCount) || other.movedCount == movedCount)&&const DeepCollectionEquality().equals(other.students, _students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,movedCount,const DeepCollectionEquality().hash(_students));
}

@override
String toString() {
    return 'TransferResult(movedCount: $movedCount, students: $students)';
}


}

/// @nodoc
abstract mixin class _$TransferResultCopyWith<$Res> implements $TransferResultCopyWith<$Res> {
  factory _$TransferResultCopyWith(_TransferResult value, $Res Function(_TransferResult) _then) = __$TransferResultCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int movedCount,@JsonKey(defaultValue: <TransferResultStudent>[]) List<TransferResultStudent> students
});




}
/// @nodoc
class __$TransferResultCopyWithImpl<$Res>
    implements _$TransferResultCopyWith<$Res> {
  __$TransferResultCopyWithImpl(this._self, this._then);

  final _TransferResult _self;
  final $Res Function(_TransferResult) _then;

/// Create a copy of TransferResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? movedCount = null,Object? students = null,}) {
  return _then(_TransferResult(
movedCount: null == movedCount ? _self.movedCount : movedCount // ignore: cast_nullable_to_non_nullable
as int,students: null == students ? _self._students : students // ignore: cast_nullable_to_non_nullable
as List<TransferResultStudent>,
  ));
}


}


/// @nodoc
mixin _$TransferResultStudent {

@JsonKey(defaultValue: 0) num get targetShortfall;
/// Create a copy of TransferResultStudent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferResultStudentCopyWith<TransferResultStudent> get copyWith => _$TransferResultStudentCopyWithImpl<TransferResultStudent>(this as TransferResultStudent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferResultStudent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferResultStudent&&(identical(other.targetShortfall, _this.targetShortfall) || other.targetShortfall == _this.targetShortfall));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransferResultStudent;
  return Object.hash(runtimeType,_this.targetShortfall);
}

@override
String toString() {
  final _this = this as TransferResultStudent;
  return 'TransferResultStudent(targetShortfall: ${_this.targetShortfall})';
}


}

/// @nodoc
abstract mixin class $TransferResultStudentCopyWith<$Res>  {
  factory $TransferResultStudentCopyWith(TransferResultStudent value, $Res Function(TransferResultStudent) _then) = _$TransferResultStudentCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) num targetShortfall
});




}
/// @nodoc
class _$TransferResultStudentCopyWithImpl<$Res>
    implements $TransferResultStudentCopyWith<$Res> {
  _$TransferResultStudentCopyWithImpl(this._self, this._then);

  final TransferResultStudent _self;
  final $Res Function(TransferResultStudent) _then;

/// Create a copy of TransferResultStudent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? targetShortfall = null,}) {
  return _then(TransferResultStudent(
targetShortfall: null == targetShortfall ? _self.targetShortfall : targetShortfall // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [TransferResultStudent].
extension TransferResultStudentPatterns on TransferResultStudent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferResultStudent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferResultStudent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferResultStudent value)  $default,){
final _that = this;
switch (_that) {
case _TransferResultStudent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferResultStudent value)?  $default,){
final _that = this;
switch (_that) {
case _TransferResultStudent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  num targetShortfall)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferResultStudent() when $default != null:
return $default(_that.targetShortfall);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  num targetShortfall)  $default,) {final _that = this;
switch (_that) {
case _TransferResultStudent():
return $default(_that.targetShortfall);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  num targetShortfall)?  $default,) {final _that = this;
switch (_that) {
case _TransferResultStudent() when $default != null:
return $default(_that.targetShortfall);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _TransferResultStudent implements TransferResultStudent {
  const _TransferResultStudent({@JsonKey(defaultValue: 0) required this.targetShortfall});
  factory _TransferResultStudent.fromJson(Map<String, dynamic> json) => _$TransferResultStudentFromJson(json);

@override@JsonKey(defaultValue: 0) final  num targetShortfall;

/// Create a copy of TransferResultStudent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferResultStudentCopyWith<_TransferResultStudent> get copyWith => __$TransferResultStudentCopyWithImpl<_TransferResultStudent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferResultStudent&&(identical(other.targetShortfall, targetShortfall) || other.targetShortfall == targetShortfall));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,targetShortfall);
}

@override
String toString() {
    return 'TransferResultStudent(targetShortfall: $targetShortfall)';
}


}

/// @nodoc
abstract mixin class _$TransferResultStudentCopyWith<$Res> implements $TransferResultStudentCopyWith<$Res> {
  factory _$TransferResultStudentCopyWith(_TransferResultStudent value, $Res Function(_TransferResultStudent) _then) = __$TransferResultStudentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) num targetShortfall
});




}
/// @nodoc
class __$TransferResultStudentCopyWithImpl<$Res>
    implements _$TransferResultStudentCopyWith<$Res> {
  __$TransferResultStudentCopyWithImpl(this._self, this._then);

  final _TransferResultStudent _self;
  final $Res Function(_TransferResultStudent) _then;

/// Create a copy of TransferResultStudent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? targetShortfall = null,}) {
  return _then(_TransferResultStudent(
targetShortfall: null == targetShortfall ? _self.targetShortfall : targetShortfall // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollEvent {

@JsonKey(fromJson: _kind) PayrollEventKind get kind;/// What was added, changed or deleted.
@JsonKey(fromJson: PayrollAdjustmentType.fromValue) PayrollAdjustmentType? get adjustmentType; num? get amount;/// The sum before a change; for a new line correction what the server had counted.
 num? get previousAmount;@JsonKey(fromJson: nonEmptyString) String? get reason;@JsonKey(fromJson: nonEmptyString) String? get userName;@JsonKey(fromJson: parseDate) DateTime? get at;
/// Create a copy of PayrollEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollEventCopyWith<PayrollEvent> get copyWith => _$PayrollEventCopyWithImpl<PayrollEvent>(this as PayrollEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollEvent&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.adjustmentType, _this.adjustmentType) || other.adjustmentType == _this.adjustmentType)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.previousAmount, _this.previousAmount) || other.previousAmount == _this.previousAmount)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.userName, _this.userName) || other.userName == _this.userName)&&(identical(other.at, _this.at) || other.at == _this.at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollEvent;
  return Object.hash(runtimeType,_this.kind,_this.adjustmentType,_this.amount,_this.previousAmount,_this.reason,_this.userName,_this.at);
}

@override
String toString() {
  final _this = this as PayrollEvent;
  return 'PayrollEvent(kind: ${_this.kind}, adjustmentType: ${_this.adjustmentType}, amount: ${_this.amount}, previousAmount: ${_this.previousAmount}, reason: ${_this.reason}, userName: ${_this.userName}, at: ${_this.at})';
}


}

/// @nodoc
abstract mixin class $PayrollEventCopyWith<$Res>  {
  factory $PayrollEventCopyWith(PayrollEvent value, $Res Function(PayrollEvent) _then) = _$PayrollEventCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _kind) PayrollEventKind kind,@JsonKey(fromJson: PayrollAdjustmentType.fromValue) PayrollAdjustmentType? adjustmentType, num? amount, num? previousAmount,@JsonKey(fromJson: nonEmptyString) String? reason,@JsonKey(fromJson: nonEmptyString) String? userName,@JsonKey(fromJson: parseDate) DateTime? at
});




}
/// @nodoc
class _$PayrollEventCopyWithImpl<$Res>
    implements $PayrollEventCopyWith<$Res> {
  _$PayrollEventCopyWithImpl(this._self, this._then);

  final PayrollEvent _self;
  final $Res Function(PayrollEvent) _then;

/// Create a copy of PayrollEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? adjustmentType = freezed,Object? amount = freezed,Object? previousAmount = freezed,Object? reason = freezed,Object? userName = freezed,Object? at = freezed,}) {
  return _then(PayrollEvent(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PayrollEventKind,adjustmentType: freezed == adjustmentType ? _self.adjustmentType : adjustmentType // ignore: cast_nullable_to_non_nullable
as PayrollAdjustmentType?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num?,previousAmount: freezed == previousAmount ? _self.previousAmount : previousAmount // ignore: cast_nullable_to_non_nullable
as num?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollEvent].
extension PayrollEventPatterns on PayrollEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollEvent value)  $default,){
final _that = this;
switch (_that) {
case _PayrollEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollEvent value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _kind)  PayrollEventKind kind, @JsonKey(fromJson: PayrollAdjustmentType.fromValue)  PayrollAdjustmentType? adjustmentType,  num? amount,  num? previousAmount, @JsonKey(fromJson: nonEmptyString)  String? reason, @JsonKey(fromJson: nonEmptyString)  String? userName, @JsonKey(fromJson: parseDate)  DateTime? at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollEvent() when $default != null:
return $default(_that.kind,_that.adjustmentType,_that.amount,_that.previousAmount,_that.reason,_that.userName,_that.at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _kind)  PayrollEventKind kind, @JsonKey(fromJson: PayrollAdjustmentType.fromValue)  PayrollAdjustmentType? adjustmentType,  num? amount,  num? previousAmount, @JsonKey(fromJson: nonEmptyString)  String? reason, @JsonKey(fromJson: nonEmptyString)  String? userName, @JsonKey(fromJson: parseDate)  DateTime? at)  $default,) {final _that = this;
switch (_that) {
case _PayrollEvent():
return $default(_that.kind,_that.adjustmentType,_that.amount,_that.previousAmount,_that.reason,_that.userName,_that.at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _kind)  PayrollEventKind kind, @JsonKey(fromJson: PayrollAdjustmentType.fromValue)  PayrollAdjustmentType? adjustmentType,  num? amount,  num? previousAmount, @JsonKey(fromJson: nonEmptyString)  String? reason, @JsonKey(fromJson: nonEmptyString)  String? userName, @JsonKey(fromJson: parseDate)  DateTime? at)?  $default,) {final _that = this;
switch (_that) {
case _PayrollEvent() when $default != null:
return $default(_that.kind,_that.adjustmentType,_that.amount,_that.previousAmount,_that.reason,_that.userName,_that.at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollEvent implements PayrollEvent {
  const _PayrollEvent({@JsonKey(fromJson: _kind) required this.kind, @JsonKey(fromJson: PayrollAdjustmentType.fromValue) this.adjustmentType, this.amount, this.previousAmount, @JsonKey(fromJson: nonEmptyString) this.reason, @JsonKey(fromJson: nonEmptyString) this.userName, @JsonKey(fromJson: parseDate) this.at});
  factory _PayrollEvent.fromJson(Map<String, dynamic> json) => _$PayrollEventFromJson(json);

@override@JsonKey(fromJson: _kind) final  PayrollEventKind kind;
/// What was added, changed or deleted.
@override@JsonKey(fromJson: PayrollAdjustmentType.fromValue) final  PayrollAdjustmentType? adjustmentType;
@override final  num? amount;
/// The sum before a change; for a new line correction what the server had counted.
@override final  num? previousAmount;
@override@JsonKey(fromJson: nonEmptyString) final  String? reason;
@override@JsonKey(fromJson: nonEmptyString) final  String? userName;
@override@JsonKey(fromJson: parseDate) final  DateTime? at;

/// Create a copy of PayrollEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollEventCopyWith<_PayrollEvent> get copyWith => __$PayrollEventCopyWithImpl<_PayrollEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollEvent&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.adjustmentType, adjustmentType) || other.adjustmentType == adjustmentType)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.previousAmount, previousAmount) || other.previousAmount == previousAmount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.at, at) || other.at == at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,adjustmentType,amount,previousAmount,reason,userName,at);
}

@override
String toString() {
    return 'PayrollEvent(kind: $kind, adjustmentType: $adjustmentType, amount: $amount, previousAmount: $previousAmount, reason: $reason, userName: $userName, at: $at)';
}


}

/// @nodoc
abstract mixin class _$PayrollEventCopyWith<$Res> implements $PayrollEventCopyWith<$Res> {
  factory _$PayrollEventCopyWith(_PayrollEvent value, $Res Function(_PayrollEvent) _then) = __$PayrollEventCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _kind) PayrollEventKind kind,@JsonKey(fromJson: PayrollAdjustmentType.fromValue) PayrollAdjustmentType? adjustmentType, num? amount, num? previousAmount,@JsonKey(fromJson: nonEmptyString) String? reason,@JsonKey(fromJson: nonEmptyString) String? userName,@JsonKey(fromJson: parseDate) DateTime? at
});




}
/// @nodoc
class __$PayrollEventCopyWithImpl<$Res>
    implements _$PayrollEventCopyWith<$Res> {
  __$PayrollEventCopyWithImpl(this._self, this._then);

  final _PayrollEvent _self;
  final $Res Function(_PayrollEvent) _then;

/// Create a copy of PayrollEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? adjustmentType = freezed,Object? amount = freezed,Object? previousAmount = freezed,Object? reason = freezed,Object? userName = freezed,Object? at = freezed,}) {
  return _then(_PayrollEvent(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PayrollEventKind,adjustmentType: freezed == adjustmentType ? _self.adjustmentType : adjustmentType // ignore: cast_nullable_to_non_nullable
as PayrollAdjustmentType?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num?,previousAmount: freezed == previousAmount ? _self.previousAmount : previousAmount // ignore: cast_nullable_to_non_nullable
as num?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

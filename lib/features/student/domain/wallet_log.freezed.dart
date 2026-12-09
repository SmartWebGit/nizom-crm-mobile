// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wallet_log.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WalletLog {

@JsonKey(defaultValue: 0) int get id;/// Signed: a top-up is positive, a charge negative.
@JsonKey(defaultValue: 0) num get amount;@JsonKey(name: 'typeKey', fromJson: WalletOperation.fromKey) WalletOperation get operation;/// The server's caption of the operation, in the language of the request; shown only for a
/// kind this app does not know.
@JsonKey(fromJson: nonEmptyString) String? get type;/// The server's note (language of the request): the month and group of a charge.
@JsonKey(fromJson: nonEmptyString) String? get note;@JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? get paymentMethod;@JsonKey(fromJson: parseDate) DateTime? get createdAt;/// The cash desk cancelled this operation; [reversalReason] says why.
@JsonKey(defaultValue: false) bool get isReversed;@JsonKey(fromJson: nonEmptyString) String? get reversalReason;@JsonKey(fromJson: nonEmptyString) String? get clusterGroupName;
/// Create a copy of WalletLog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletLogCopyWith<WalletLog> get copyWith => _$WalletLogCopyWithImpl<WalletLog>(this as WalletLog, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WalletLog;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletLog&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.operation, _this.operation) || other.operation == _this.operation)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.paymentMethod, _this.paymentMethod) || other.paymentMethod == _this.paymentMethod)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.isReversed, _this.isReversed) || other.isReversed == _this.isReversed)&&(identical(other.reversalReason, _this.reversalReason) || other.reversalReason == _this.reversalReason)&&(identical(other.clusterGroupName, _this.clusterGroupName) || other.clusterGroupName == _this.clusterGroupName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WalletLog;
  return Object.hash(runtimeType,_this.id,_this.amount,_this.operation,_this.type,_this.note,_this.paymentMethod,_this.createdAt,_this.isReversed,_this.reversalReason,_this.clusterGroupName);
}

@override
String toString() {
  final _this = this as WalletLog;
  return 'WalletLog(id: ${_this.id}, amount: ${_this.amount}, operation: ${_this.operation}, type: ${_this.type}, note: ${_this.note}, paymentMethod: ${_this.paymentMethod}, createdAt: ${_this.createdAt}, isReversed: ${_this.isReversed}, reversalReason: ${_this.reversalReason}, clusterGroupName: ${_this.clusterGroupName})';
}


}

/// @nodoc
abstract mixin class $WalletLogCopyWith<$Res>  {
  factory $WalletLogCopyWith(WalletLog value, $Res Function(WalletLog) _then) = _$WalletLogCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: 0) num amount,@JsonKey(name: 'typeKey', fromJson: WalletOperation.fromKey) WalletOperation operation,@JsonKey(fromJson: nonEmptyString) String? type,@JsonKey(fromJson: nonEmptyString) String? note,@JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? paymentMethod,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(defaultValue: false) bool isReversed,@JsonKey(fromJson: nonEmptyString) String? reversalReason,@JsonKey(fromJson: nonEmptyString) String? clusterGroupName
});




}
/// @nodoc
class _$WalletLogCopyWithImpl<$Res>
    implements $WalletLogCopyWith<$Res> {
  _$WalletLogCopyWithImpl(this._self, this._then);

  final WalletLog _self;
  final $Res Function(WalletLog) _then;

/// Create a copy of WalletLog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? amount = null,Object? operation = null,Object? type = freezed,Object? note = freezed,Object? paymentMethod = freezed,Object? createdAt = freezed,Object? isReversed = null,Object? reversalReason = freezed,Object? clusterGroupName = freezed,}) {
  return _then(WalletLog(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,operation: null == operation ? _self.operation : operation // ignore: cast_nullable_to_non_nullable
as WalletOperation,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isReversed: null == isReversed ? _self.isReversed : isReversed // ignore: cast_nullable_to_non_nullable
as bool,reversalReason: freezed == reversalReason ? _self.reversalReason : reversalReason // ignore: cast_nullable_to_non_nullable
as String?,clusterGroupName: freezed == clusterGroupName ? _self.clusterGroupName : clusterGroupName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WalletLog].
extension WalletLogPatterns on WalletLog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WalletLog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WalletLog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WalletLog value)  $default,){
final _that = this;
switch (_that) {
case _WalletLog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WalletLog value)?  $default,){
final _that = this;
switch (_that) {
case _WalletLog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: 0)  num amount, @JsonKey(name: 'typeKey', fromJson: WalletOperation.fromKey)  WalletOperation operation, @JsonKey(fromJson: nonEmptyString)  String? type, @JsonKey(fromJson: nonEmptyString)  String? note, @JsonKey(fromJson: PaymentMethod.fromValue)  PaymentMethod? paymentMethod, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(defaultValue: false)  bool isReversed, @JsonKey(fromJson: nonEmptyString)  String? reversalReason, @JsonKey(fromJson: nonEmptyString)  String? clusterGroupName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WalletLog() when $default != null:
return $default(_that.id,_that.amount,_that.operation,_that.type,_that.note,_that.paymentMethod,_that.createdAt,_that.isReversed,_that.reversalReason,_that.clusterGroupName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: 0)  num amount, @JsonKey(name: 'typeKey', fromJson: WalletOperation.fromKey)  WalletOperation operation, @JsonKey(fromJson: nonEmptyString)  String? type, @JsonKey(fromJson: nonEmptyString)  String? note, @JsonKey(fromJson: PaymentMethod.fromValue)  PaymentMethod? paymentMethod, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(defaultValue: false)  bool isReversed, @JsonKey(fromJson: nonEmptyString)  String? reversalReason, @JsonKey(fromJson: nonEmptyString)  String? clusterGroupName)  $default,) {final _that = this;
switch (_that) {
case _WalletLog():
return $default(_that.id,_that.amount,_that.operation,_that.type,_that.note,_that.paymentMethod,_that.createdAt,_that.isReversed,_that.reversalReason,_that.clusterGroupName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: 0)  num amount, @JsonKey(name: 'typeKey', fromJson: WalletOperation.fromKey)  WalletOperation operation, @JsonKey(fromJson: nonEmptyString)  String? type, @JsonKey(fromJson: nonEmptyString)  String? note, @JsonKey(fromJson: PaymentMethod.fromValue)  PaymentMethod? paymentMethod, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(defaultValue: false)  bool isReversed, @JsonKey(fromJson: nonEmptyString)  String? reversalReason, @JsonKey(fromJson: nonEmptyString)  String? clusterGroupName)?  $default,) {final _that = this;
switch (_that) {
case _WalletLog() when $default != null:
return $default(_that.id,_that.amount,_that.operation,_that.type,_that.note,_that.paymentMethod,_that.createdAt,_that.isReversed,_that.reversalReason,_that.clusterGroupName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _WalletLog implements WalletLog {
  const _WalletLog({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: 0) required this.amount, @JsonKey(name: 'typeKey', fromJson: WalletOperation.fromKey) required this.operation, @JsonKey(fromJson: nonEmptyString) this.type, @JsonKey(fromJson: nonEmptyString) this.note, @JsonKey(fromJson: PaymentMethod.fromValue) this.paymentMethod, @JsonKey(fromJson: parseDate) this.createdAt, @JsonKey(defaultValue: false) required this.isReversed, @JsonKey(fromJson: nonEmptyString) this.reversalReason, @JsonKey(fromJson: nonEmptyString) this.clusterGroupName});
  factory _WalletLog.fromJson(Map<String, dynamic> json) => _$WalletLogFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
/// Signed: a top-up is positive, a charge negative.
@override@JsonKey(defaultValue: 0) final  num amount;
@override@JsonKey(name: 'typeKey', fromJson: WalletOperation.fromKey) final  WalletOperation operation;
/// The server's caption of the operation, in the language of the request; shown only for a
/// kind this app does not know.
@override@JsonKey(fromJson: nonEmptyString) final  String? type;
/// The server's note (language of the request): the month and group of a charge.
@override@JsonKey(fromJson: nonEmptyString) final  String? note;
@override@JsonKey(fromJson: PaymentMethod.fromValue) final  PaymentMethod? paymentMethod;
@override@JsonKey(fromJson: parseDate) final  DateTime? createdAt;
/// The cash desk cancelled this operation; [reversalReason] says why.
@override@JsonKey(defaultValue: false) final  bool isReversed;
@override@JsonKey(fromJson: nonEmptyString) final  String? reversalReason;
@override@JsonKey(fromJson: nonEmptyString) final  String? clusterGroupName;

/// Create a copy of WalletLog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WalletLogCopyWith<_WalletLog> get copyWith => __$WalletLogCopyWithImpl<_WalletLog>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WalletLog&&(identical(other.id, id) || other.id == id)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.operation, operation) || other.operation == operation)&&(identical(other.type, type) || other.type == type)&&(identical(other.note, note) || other.note == note)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.isReversed, isReversed) || other.isReversed == isReversed)&&(identical(other.reversalReason, reversalReason) || other.reversalReason == reversalReason)&&(identical(other.clusterGroupName, clusterGroupName) || other.clusterGroupName == clusterGroupName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,amount,operation,type,note,paymentMethod,createdAt,isReversed,reversalReason,clusterGroupName);
}

@override
String toString() {
    return 'WalletLog(id: $id, amount: $amount, operation: $operation, type: $type, note: $note, paymentMethod: $paymentMethod, createdAt: $createdAt, isReversed: $isReversed, reversalReason: $reversalReason, clusterGroupName: $clusterGroupName)';
}


}

/// @nodoc
abstract mixin class _$WalletLogCopyWith<$Res> implements $WalletLogCopyWith<$Res> {
  factory _$WalletLogCopyWith(_WalletLog value, $Res Function(_WalletLog) _then) = __$WalletLogCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: 0) num amount,@JsonKey(name: 'typeKey', fromJson: WalletOperation.fromKey) WalletOperation operation,@JsonKey(fromJson: nonEmptyString) String? type,@JsonKey(fromJson: nonEmptyString) String? note,@JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? paymentMethod,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(defaultValue: false) bool isReversed,@JsonKey(fromJson: nonEmptyString) String? reversalReason,@JsonKey(fromJson: nonEmptyString) String? clusterGroupName
});




}
/// @nodoc
class __$WalletLogCopyWithImpl<$Res>
    implements _$WalletLogCopyWith<$Res> {
  __$WalletLogCopyWithImpl(this._self, this._then);

  final _WalletLog _self;
  final $Res Function(_WalletLog) _then;

/// Create a copy of WalletLog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? amount = null,Object? operation = null,Object? type = freezed,Object? note = freezed,Object? paymentMethod = freezed,Object? createdAt = freezed,Object? isReversed = null,Object? reversalReason = freezed,Object? clusterGroupName = freezed,}) {
  return _then(_WalletLog(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,operation: null == operation ? _self.operation : operation // ignore: cast_nullable_to_non_nullable
as WalletOperation,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isReversed: null == isReversed ? _self.isReversed : isReversed // ignore: cast_nullable_to_non_nullable
as bool,reversalReason: freezed == reversalReason ? _self.reversalReason : reversalReason // ignore: cast_nullable_to_non_nullable
as String?,clusterGroupName: freezed == clusterGroupName ? _self.clusterGroupName : clusterGroupName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

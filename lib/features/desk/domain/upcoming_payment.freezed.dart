// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'upcoming_payment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpcomingPayment {

@JsonKey(defaultValue: 0) int get studentId;@JsonKey(defaultValue: '') String get fullName;@JsonKey(fromJson: nonEmptyString) String? get phoneNumber;@JsonKey(fromJson: nonEmptyString) String? get guardianPhone;@JsonKey(defaultValue: '') String get groupName;@JsonKey(fromJson: parseDate) DateTime? get dueDate; num get amount; num get walletBalance;
/// Create a copy of UpcomingPayment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingPaymentCopyWith<UpcomingPayment> get copyWith => _$UpcomingPaymentCopyWithImpl<UpcomingPayment>(this as UpcomingPayment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UpcomingPayment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingPayment&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.phoneNumber, _this.phoneNumber) || other.phoneNumber == _this.phoneNumber)&&(identical(other.guardianPhone, _this.guardianPhone) || other.guardianPhone == _this.guardianPhone)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.walletBalance, _this.walletBalance) || other.walletBalance == _this.walletBalance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpcomingPayment;
  return Object.hash(runtimeType,_this.studentId,_this.fullName,_this.phoneNumber,_this.guardianPhone,_this.groupName,_this.dueDate,_this.amount,_this.walletBalance);
}

@override
String toString() {
  final _this = this as UpcomingPayment;
  return 'UpcomingPayment(studentId: ${_this.studentId}, fullName: ${_this.fullName}, phoneNumber: ${_this.phoneNumber}, guardianPhone: ${_this.guardianPhone}, groupName: ${_this.groupName}, dueDate: ${_this.dueDate}, amount: ${_this.amount}, walletBalance: ${_this.walletBalance})';
}


}

/// @nodoc
abstract mixin class $UpcomingPaymentCopyWith<$Res>  {
  factory $UpcomingPaymentCopyWith(UpcomingPayment value, $Res Function(UpcomingPayment) _then) = _$UpcomingPaymentCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: nonEmptyString) String? phoneNumber,@JsonKey(fromJson: nonEmptyString) String? guardianPhone,@JsonKey(defaultValue: '') String groupName,@JsonKey(fromJson: parseDate) DateTime? dueDate, num amount, num walletBalance
});




}
/// @nodoc
class _$UpcomingPaymentCopyWithImpl<$Res>
    implements $UpcomingPaymentCopyWith<$Res> {
  _$UpcomingPaymentCopyWithImpl(this._self, this._then);

  final UpcomingPayment _self;
  final $Res Function(UpcomingPayment) _then;

/// Create a copy of UpcomingPayment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,Object? fullName = null,Object? phoneNumber = freezed,Object? guardianPhone = freezed,Object? groupName = null,Object? dueDate = freezed,Object? amount = null,Object? walletBalance = null,}) {
  return _then(UpcomingPayment(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,guardianPhone: freezed == guardianPhone ? _self.guardianPhone : guardianPhone // ignore: cast_nullable_to_non_nullable
as String?,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,walletBalance: null == walletBalance ? _self.walletBalance : walletBalance // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [UpcomingPayment].
extension UpcomingPaymentPatterns on UpcomingPayment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingPayment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingPayment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingPayment value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingPayment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingPayment value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingPayment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(fromJson: nonEmptyString)  String? guardianPhone, @JsonKey(defaultValue: '')  String groupName, @JsonKey(fromJson: parseDate)  DateTime? dueDate,  num amount,  num walletBalance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingPayment() when $default != null:
return $default(_that.studentId,_that.fullName,_that.phoneNumber,_that.guardianPhone,_that.groupName,_that.dueDate,_that.amount,_that.walletBalance);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(fromJson: nonEmptyString)  String? guardianPhone, @JsonKey(defaultValue: '')  String groupName, @JsonKey(fromJson: parseDate)  DateTime? dueDate,  num amount,  num walletBalance)  $default,) {final _that = this;
switch (_that) {
case _UpcomingPayment():
return $default(_that.studentId,_that.fullName,_that.phoneNumber,_that.guardianPhone,_that.groupName,_that.dueDate,_that.amount,_that.walletBalance);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(fromJson: nonEmptyString)  String? guardianPhone, @JsonKey(defaultValue: '')  String groupName, @JsonKey(fromJson: parseDate)  DateTime? dueDate,  num amount,  num walletBalance)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingPayment() when $default != null:
return $default(_that.studentId,_that.fullName,_that.phoneNumber,_that.guardianPhone,_that.groupName,_that.dueDate,_that.amount,_that.walletBalance);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _UpcomingPayment extends UpcomingPayment {
  const _UpcomingPayment({@JsonKey(defaultValue: 0) required this.studentId, @JsonKey(defaultValue: '') required this.fullName, @JsonKey(fromJson: nonEmptyString) this.phoneNumber, @JsonKey(fromJson: nonEmptyString) this.guardianPhone, @JsonKey(defaultValue: '') required this.groupName, @JsonKey(fromJson: parseDate) this.dueDate, this.amount = 0, this.walletBalance = 0}): super._();
  factory _UpcomingPayment.fromJson(Map<String, dynamic> json) => _$UpcomingPaymentFromJson(json);

@override@JsonKey(defaultValue: 0) final  int studentId;
@override@JsonKey(defaultValue: '') final  String fullName;
@override@JsonKey(fromJson: nonEmptyString) final  String? phoneNumber;
@override@JsonKey(fromJson: nonEmptyString) final  String? guardianPhone;
@override@JsonKey(defaultValue: '') final  String groupName;
@override@JsonKey(fromJson: parseDate) final  DateTime? dueDate;
@override@JsonKey() final  num amount;
@override@JsonKey() final  num walletBalance;

/// Create a copy of UpcomingPayment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingPaymentCopyWith<_UpcomingPayment> get copyWith => __$UpcomingPaymentCopyWithImpl<_UpcomingPayment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingPayment&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.guardianPhone, guardianPhone) || other.guardianPhone == guardianPhone)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.walletBalance, walletBalance) || other.walletBalance == walletBalance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId,fullName,phoneNumber,guardianPhone,groupName,dueDate,amount,walletBalance);
}

@override
String toString() {
    return 'UpcomingPayment(studentId: $studentId, fullName: $fullName, phoneNumber: $phoneNumber, guardianPhone: $guardianPhone, groupName: $groupName, dueDate: $dueDate, amount: $amount, walletBalance: $walletBalance)';
}


}

/// @nodoc
abstract mixin class _$UpcomingPaymentCopyWith<$Res> implements $UpcomingPaymentCopyWith<$Res> {
  factory _$UpcomingPaymentCopyWith(_UpcomingPayment value, $Res Function(_UpcomingPayment) _then) = __$UpcomingPaymentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: nonEmptyString) String? phoneNumber,@JsonKey(fromJson: nonEmptyString) String? guardianPhone,@JsonKey(defaultValue: '') String groupName,@JsonKey(fromJson: parseDate) DateTime? dueDate, num amount, num walletBalance
});




}
/// @nodoc
class __$UpcomingPaymentCopyWithImpl<$Res>
    implements _$UpcomingPaymentCopyWith<$Res> {
  __$UpcomingPaymentCopyWithImpl(this._self, this._then);

  final _UpcomingPayment _self;
  final $Res Function(_UpcomingPayment) _then;

/// Create a copy of UpcomingPayment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,Object? fullName = null,Object? phoneNumber = freezed,Object? guardianPhone = freezed,Object? groupName = null,Object? dueDate = freezed,Object? amount = null,Object? walletBalance = null,}) {
  return _then(_UpcomingPayment(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,guardianPhone: freezed == guardianPhone ? _self.guardianPhone : guardianPhone // ignore: cast_nullable_to_non_nullable
as String?,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,walletBalance: null == walletBalance ? _self.walletBalance : walletBalance // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}

// dart format on

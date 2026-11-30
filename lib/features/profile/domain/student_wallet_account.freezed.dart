// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_wallet_account.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudentWalletAccount {

@JsonKey(defaultValue: '') String get accountCode;@JsonKey(defaultValue: 0) num get balance; bool get isActive;
/// Create a copy of StudentWalletAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentWalletAccountCopyWith<StudentWalletAccount> get copyWith => _$StudentWalletAccountCopyWithImpl<StudentWalletAccount>(this as StudentWalletAccount, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudentWalletAccount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentWalletAccount&&(identical(other.accountCode, _this.accountCode) || other.accountCode == _this.accountCode)&&(identical(other.balance, _this.balance) || other.balance == _this.balance)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudentWalletAccount;
  return Object.hash(runtimeType,_this.accountCode,_this.balance,_this.isActive);
}

@override
String toString() {
  final _this = this as StudentWalletAccount;
  return 'StudentWalletAccount(accountCode: ${_this.accountCode}, balance: ${_this.balance}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $StudentWalletAccountCopyWith<$Res>  {
  factory $StudentWalletAccountCopyWith(StudentWalletAccount value, $Res Function(StudentWalletAccount) _then) = _$StudentWalletAccountCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: '') String accountCode,@JsonKey(defaultValue: 0) num balance, bool isActive
});




}
/// @nodoc
class _$StudentWalletAccountCopyWithImpl<$Res>
    implements $StudentWalletAccountCopyWith<$Res> {
  _$StudentWalletAccountCopyWithImpl(this._self, this._then);

  final StudentWalletAccount _self;
  final $Res Function(StudentWalletAccount) _then;

/// Create a copy of StudentWalletAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountCode = null,Object? balance = null,Object? isActive = null,}) {
  return _then(StudentWalletAccount(
accountCode: null == accountCode ? _self.accountCode : accountCode // ignore: cast_nullable_to_non_nullable
as String,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as num,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentWalletAccount].
extension StudentWalletAccountPatterns on StudentWalletAccount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentWalletAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentWalletAccount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentWalletAccount value)  $default,){
final _that = this;
switch (_that) {
case _StudentWalletAccount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentWalletAccount value)?  $default,){
final _that = this;
switch (_that) {
case _StudentWalletAccount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String accountCode, @JsonKey(defaultValue: 0)  num balance,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentWalletAccount() when $default != null:
return $default(_that.accountCode,_that.balance,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String accountCode, @JsonKey(defaultValue: 0)  num balance,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _StudentWalletAccount():
return $default(_that.accountCode,_that.balance,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: '')  String accountCode, @JsonKey(defaultValue: 0)  num balance,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _StudentWalletAccount() when $default != null:
return $default(_that.accountCode,_that.balance,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StudentWalletAccount implements StudentWalletAccount {
  const _StudentWalletAccount({@JsonKey(defaultValue: '') required this.accountCode, @JsonKey(defaultValue: 0) required this.balance, this.isActive = true});
  factory _StudentWalletAccount.fromJson(Map<String, dynamic> json) => _$StudentWalletAccountFromJson(json);

@override@JsonKey(defaultValue: '') final  String accountCode;
@override@JsonKey(defaultValue: 0) final  num balance;
@override@JsonKey() final  bool isActive;

/// Create a copy of StudentWalletAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentWalletAccountCopyWith<_StudentWalletAccount> get copyWith => __$StudentWalletAccountCopyWithImpl<_StudentWalletAccount>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentWalletAccount&&(identical(other.accountCode, accountCode) || other.accountCode == accountCode)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accountCode,balance,isActive);
}

@override
String toString() {
    return 'StudentWalletAccount(accountCode: $accountCode, balance: $balance, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$StudentWalletAccountCopyWith<$Res> implements $StudentWalletAccountCopyWith<$Res> {
  factory _$StudentWalletAccountCopyWith(_StudentWalletAccount value, $Res Function(_StudentWalletAccount) _then) = __$StudentWalletAccountCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: '') String accountCode,@JsonKey(defaultValue: 0) num balance, bool isActive
});




}
/// @nodoc
class __$StudentWalletAccountCopyWithImpl<$Res>
    implements _$StudentWalletAccountCopyWith<$Res> {
  __$StudentWalletAccountCopyWithImpl(this._self, this._then);

  final _StudentWalletAccount _self;
  final $Res Function(_StudentWalletAccount) _then;

/// Create a copy of StudentWalletAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountCode = null,Object? balance = null,Object? isActive = null,}) {
  return _then(_StudentWalletAccount(
accountCode: null == accountCode ? _self.accountCode : accountCode // ignore: cast_nullable_to_non_nullable
as String,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as num,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

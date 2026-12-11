// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_day.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashDay {

@JsonKey(fromJson: parseDate) DateTime? get date; num get income;/// Without salaries for an Admin (`api/salary-visibility.md`).
 num get expense;/// `null` for an Admin: without salaries the difference would mislead.
 num? get netBalance;
/// Create a copy of CashDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashDayCopyWith<CashDay> get copyWith => _$CashDayCopyWithImpl<CashDay>(this as CashDay, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CashDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashDay&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.income, _this.income) || other.income == _this.income)&&(identical(other.expense, _this.expense) || other.expense == _this.expense)&&(identical(other.netBalance, _this.netBalance) || other.netBalance == _this.netBalance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CashDay;
  return Object.hash(runtimeType,_this.date,_this.income,_this.expense,_this.netBalance);
}

@override
String toString() {
  final _this = this as CashDay;
  return 'CashDay(date: ${_this.date}, income: ${_this.income}, expense: ${_this.expense}, netBalance: ${_this.netBalance})';
}


}

/// @nodoc
abstract mixin class $CashDayCopyWith<$Res>  {
  factory $CashDayCopyWith(CashDay value, $Res Function(CashDay) _then) = _$CashDayCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? date, num income, num expense, num? netBalance
});




}
/// @nodoc
class _$CashDayCopyWithImpl<$Res>
    implements $CashDayCopyWith<$Res> {
  _$CashDayCopyWithImpl(this._self, this._then);

  final CashDay _self;
  final $Res Function(CashDay) _then;

/// Create a copy of CashDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = freezed,Object? income = null,Object? expense = null,Object? netBalance = freezed,}) {
  return _then(CashDay(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,income: null == income ? _self.income : income // ignore: cast_nullable_to_non_nullable
as num,expense: null == expense ? _self.expense : expense // ignore: cast_nullable_to_non_nullable
as num,netBalance: freezed == netBalance ? _self.netBalance : netBalance // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [CashDay].
extension CashDayPatterns on CashDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CashDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CashDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CashDay value)  $default,){
final _that = this;
switch (_that) {
case _CashDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CashDay value)?  $default,){
final _that = this;
switch (_that) {
case _CashDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? date,  num income,  num expense,  num? netBalance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CashDay() when $default != null:
return $default(_that.date,_that.income,_that.expense,_that.netBalance);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? date,  num income,  num expense,  num? netBalance)  $default,) {final _that = this;
switch (_that) {
case _CashDay():
return $default(_that.date,_that.income,_that.expense,_that.netBalance);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: parseDate)  DateTime? date,  num income,  num expense,  num? netBalance)?  $default,) {final _that = this;
switch (_that) {
case _CashDay() when $default != null:
return $default(_that.date,_that.income,_that.expense,_that.netBalance);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CashDay implements CashDay {
  const _CashDay({@JsonKey(fromJson: parseDate) this.date, this.income = 0, this.expense = 0, this.netBalance});
  factory _CashDay.fromJson(Map<String, dynamic> json) => _$CashDayFromJson(json);

@override@JsonKey(fromJson: parseDate) final  DateTime? date;
@override@JsonKey() final  num income;
/// Without salaries for an Admin (`api/salary-visibility.md`).
@override@JsonKey() final  num expense;
/// `null` for an Admin: without salaries the difference would mislead.
@override final  num? netBalance;

/// Create a copy of CashDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashDayCopyWith<_CashDay> get copyWith => __$CashDayCopyWithImpl<_CashDay>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashDay&&(identical(other.date, date) || other.date == date)&&(identical(other.income, income) || other.income == income)&&(identical(other.expense, expense) || other.expense == expense)&&(identical(other.netBalance, netBalance) || other.netBalance == netBalance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,income,expense,netBalance);
}

@override
String toString() {
    return 'CashDay(date: $date, income: $income, expense: $expense, netBalance: $netBalance)';
}


}

/// @nodoc
abstract mixin class _$CashDayCopyWith<$Res> implements $CashDayCopyWith<$Res> {
  factory _$CashDayCopyWith(_CashDay value, $Res Function(_CashDay) _then) = __$CashDayCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? date, num income, num expense, num? netBalance
});




}
/// @nodoc
class __$CashDayCopyWithImpl<$Res>
    implements _$CashDayCopyWith<$Res> {
  __$CashDayCopyWithImpl(this._self, this._then);

  final _CashDay _self;
  final $Res Function(_CashDay) _then;

/// Create a copy of CashDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = freezed,Object? income = null,Object? expense = null,Object? netBalance = freezed,}) {
  return _then(_CashDay(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,income: null == income ? _self.income : income // ignore: cast_nullable_to_non_nullable
as num,expense: null == expense ? _self.expense : expense // ignore: cast_nullable_to_non_nullable
as num,netBalance: freezed == netBalance ? _self.netBalance : netBalance // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on

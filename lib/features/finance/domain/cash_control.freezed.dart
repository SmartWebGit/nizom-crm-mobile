// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_control.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashControlSummary {

@JsonKey(readValue: _readTotals) CashierTotals get totals;@JsonKey(readValue: objectList) List<CashierTotals> get cashiers; int get openComplaints; int get smsProblems; int get suspiciousPhones; int get chargeAnomalies; int get attendingNotPaying;
/// Create a copy of CashControlSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashControlSummaryCopyWith<CashControlSummary> get copyWith => _$CashControlSummaryCopyWithImpl<CashControlSummary>(this as CashControlSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CashControlSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashControlSummary&&(identical(other.totals, _this.totals) || other.totals == _this.totals)&&const DeepCollectionEquality().equals(other.cashiers, _this.cashiers)&&(identical(other.openComplaints, _this.openComplaints) || other.openComplaints == _this.openComplaints)&&(identical(other.smsProblems, _this.smsProblems) || other.smsProblems == _this.smsProblems)&&(identical(other.suspiciousPhones, _this.suspiciousPhones) || other.suspiciousPhones == _this.suspiciousPhones)&&(identical(other.chargeAnomalies, _this.chargeAnomalies) || other.chargeAnomalies == _this.chargeAnomalies)&&(identical(other.attendingNotPaying, _this.attendingNotPaying) || other.attendingNotPaying == _this.attendingNotPaying));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CashControlSummary;
  return Object.hash(runtimeType,_this.totals,const DeepCollectionEquality().hash(_this.cashiers),_this.openComplaints,_this.smsProblems,_this.suspiciousPhones,_this.chargeAnomalies,_this.attendingNotPaying);
}

@override
String toString() {
  final _this = this as CashControlSummary;
  return 'CashControlSummary(totals: ${_this.totals}, cashiers: ${_this.cashiers}, openComplaints: ${_this.openComplaints}, smsProblems: ${_this.smsProblems}, suspiciousPhones: ${_this.suspiciousPhones}, chargeAnomalies: ${_this.chargeAnomalies}, attendingNotPaying: ${_this.attendingNotPaying})';
}


}

/// @nodoc
abstract mixin class $CashControlSummaryCopyWith<$Res>  {
  factory $CashControlSummaryCopyWith(CashControlSummary value, $Res Function(CashControlSummary) _then) = _$CashControlSummaryCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: _readTotals) CashierTotals totals,@JsonKey(readValue: objectList) List<CashierTotals> cashiers, int openComplaints, int smsProblems, int suspiciousPhones, int chargeAnomalies, int attendingNotPaying
});


$CashierTotalsCopyWith<$Res> get totals;

}
/// @nodoc
class _$CashControlSummaryCopyWithImpl<$Res>
    implements $CashControlSummaryCopyWith<$Res> {
  _$CashControlSummaryCopyWithImpl(this._self, this._then);

  final CashControlSummary _self;
  final $Res Function(CashControlSummary) _then;

/// Create a copy of CashControlSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totals = null,Object? cashiers = null,Object? openComplaints = null,Object? smsProblems = null,Object? suspiciousPhones = null,Object? chargeAnomalies = null,Object? attendingNotPaying = null,}) {
  return _then(CashControlSummary(
totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as CashierTotals,cashiers: null == cashiers ? _self.cashiers : cashiers // ignore: cast_nullable_to_non_nullable
as List<CashierTotals>,openComplaints: null == openComplaints ? _self.openComplaints : openComplaints // ignore: cast_nullable_to_non_nullable
as int,smsProblems: null == smsProblems ? _self.smsProblems : smsProblems // ignore: cast_nullable_to_non_nullable
as int,suspiciousPhones: null == suspiciousPhones ? _self.suspiciousPhones : suspiciousPhones // ignore: cast_nullable_to_non_nullable
as int,chargeAnomalies: null == chargeAnomalies ? _self.chargeAnomalies : chargeAnomalies // ignore: cast_nullable_to_non_nullable
as int,attendingNotPaying: null == attendingNotPaying ? _self.attendingNotPaying : attendingNotPaying // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of CashControlSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CashierTotalsCopyWith<$Res> get totals {
  
  return $CashierTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}


/// Adds pattern-matching-related methods to [CashControlSummary].
extension CashControlSummaryPatterns on CashControlSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CashControlSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CashControlSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CashControlSummary value)  $default,){
final _that = this;
switch (_that) {
case _CashControlSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CashControlSummary value)?  $default,){
final _that = this;
switch (_that) {
case _CashControlSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readTotals)  CashierTotals totals, @JsonKey(readValue: objectList)  List<CashierTotals> cashiers,  int openComplaints,  int smsProblems,  int suspiciousPhones,  int chargeAnomalies,  int attendingNotPaying)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CashControlSummary() when $default != null:
return $default(_that.totals,_that.cashiers,_that.openComplaints,_that.smsProblems,_that.suspiciousPhones,_that.chargeAnomalies,_that.attendingNotPaying);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readTotals)  CashierTotals totals, @JsonKey(readValue: objectList)  List<CashierTotals> cashiers,  int openComplaints,  int smsProblems,  int suspiciousPhones,  int chargeAnomalies,  int attendingNotPaying)  $default,) {final _that = this;
switch (_that) {
case _CashControlSummary():
return $default(_that.totals,_that.cashiers,_that.openComplaints,_that.smsProblems,_that.suspiciousPhones,_that.chargeAnomalies,_that.attendingNotPaying);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: _readTotals)  CashierTotals totals, @JsonKey(readValue: objectList)  List<CashierTotals> cashiers,  int openComplaints,  int smsProblems,  int suspiciousPhones,  int chargeAnomalies,  int attendingNotPaying)?  $default,) {final _that = this;
switch (_that) {
case _CashControlSummary() when $default != null:
return $default(_that.totals,_that.cashiers,_that.openComplaints,_that.smsProblems,_that.suspiciousPhones,_that.chargeAnomalies,_that.attendingNotPaying);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CashControlSummary implements CashControlSummary {
  const _CashControlSummary({@JsonKey(readValue: _readTotals) required this.totals, @JsonKey(readValue: objectList)  List<CashierTotals> cashiers = const <CashierTotals>[], this.openComplaints = 0, this.smsProblems = 0, this.suspiciousPhones = 0, this.chargeAnomalies = 0, this.attendingNotPaying = 0}): _cashiers = cashiers;
  factory _CashControlSummary.fromJson(Map<String, dynamic> json) => _$CashControlSummaryFromJson(json);

@override@JsonKey(readValue: _readTotals) final  CashierTotals totals;
 final  List<CashierTotals> _cashiers;
@override@JsonKey(readValue: objectList) List<CashierTotals> get cashiers {
  if (_cashiers is EqualUnmodifiableListView) return _cashiers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cashiers);
}

@override@JsonKey() final  int openComplaints;
@override@JsonKey() final  int smsProblems;
@override@JsonKey() final  int suspiciousPhones;
@override@JsonKey() final  int chargeAnomalies;
@override@JsonKey() final  int attendingNotPaying;

/// Create a copy of CashControlSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashControlSummaryCopyWith<_CashControlSummary> get copyWith => __$CashControlSummaryCopyWithImpl<_CashControlSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashControlSummary&&(identical(other.totals, totals) || other.totals == totals)&&const DeepCollectionEquality().equals(other.cashiers, _cashiers)&&(identical(other.openComplaints, openComplaints) || other.openComplaints == openComplaints)&&(identical(other.smsProblems, smsProblems) || other.smsProblems == smsProblems)&&(identical(other.suspiciousPhones, suspiciousPhones) || other.suspiciousPhones == suspiciousPhones)&&(identical(other.chargeAnomalies, chargeAnomalies) || other.chargeAnomalies == chargeAnomalies)&&(identical(other.attendingNotPaying, attendingNotPaying) || other.attendingNotPaying == attendingNotPaying));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,totals,const DeepCollectionEquality().hash(_cashiers),openComplaints,smsProblems,suspiciousPhones,chargeAnomalies,attendingNotPaying);
}

@override
String toString() {
    return 'CashControlSummary(totals: $totals, cashiers: $cashiers, openComplaints: $openComplaints, smsProblems: $smsProblems, suspiciousPhones: $suspiciousPhones, chargeAnomalies: $chargeAnomalies, attendingNotPaying: $attendingNotPaying)';
}


}

/// @nodoc
abstract mixin class _$CashControlSummaryCopyWith<$Res> implements $CashControlSummaryCopyWith<$Res> {
  factory _$CashControlSummaryCopyWith(_CashControlSummary value, $Res Function(_CashControlSummary) _then) = __$CashControlSummaryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: _readTotals) CashierTotals totals,@JsonKey(readValue: objectList) List<CashierTotals> cashiers, int openComplaints, int smsProblems, int suspiciousPhones, int chargeAnomalies, int attendingNotPaying
});


@override $CashierTotalsCopyWith<$Res> get totals;

}
/// @nodoc
class __$CashControlSummaryCopyWithImpl<$Res>
    implements _$CashControlSummaryCopyWith<$Res> {
  __$CashControlSummaryCopyWithImpl(this._self, this._then);

  final _CashControlSummary _self;
  final $Res Function(_CashControlSummary) _then;

/// Create a copy of CashControlSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totals = null,Object? cashiers = null,Object? openComplaints = null,Object? smsProblems = null,Object? suspiciousPhones = null,Object? chargeAnomalies = null,Object? attendingNotPaying = null,}) {
  return _then(_CashControlSummary(
totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as CashierTotals,cashiers: null == cashiers ? _self._cashiers : cashiers // ignore: cast_nullable_to_non_nullable
as List<CashierTotals>,openComplaints: null == openComplaints ? _self.openComplaints : openComplaints // ignore: cast_nullable_to_non_nullable
as int,smsProblems: null == smsProblems ? _self.smsProblems : smsProblems // ignore: cast_nullable_to_non_nullable
as int,suspiciousPhones: null == suspiciousPhones ? _self.suspiciousPhones : suspiciousPhones // ignore: cast_nullable_to_non_nullable
as int,chargeAnomalies: null == chargeAnomalies ? _self.chargeAnomalies : chargeAnomalies // ignore: cast_nullable_to_non_nullable
as int,attendingNotPaying: null == attendingNotPaying ? _self.attendingNotPaying : attendingNotPaying // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of CashControlSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CashierTotalsCopyWith<$Res> get totals {
  
  return $CashierTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}


/// @nodoc
mixin _$CashierTotals {

 int? get userId;@JsonKey(fromJson: nonEmptyString) String? get name; int get topUpCount; num get topUpCash; num get topUpNonCash; num get topUpUnknownMethod; int get withdrawCount; num get withdrawAmount; int get reversalCount; num get reversalAmount;/// Top-ups and refunds without a single printed paper receipt.
 int get withoutReceiptCount; num get withoutReceiptCashAmount; int get expenseCount; num get expenseAmount;
/// Create a copy of CashierTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashierTotalsCopyWith<CashierTotals> get copyWith => _$CashierTotalsCopyWithImpl<CashierTotals>(this as CashierTotals, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CashierTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashierTotals&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.topUpCount, _this.topUpCount) || other.topUpCount == _this.topUpCount)&&(identical(other.topUpCash, _this.topUpCash) || other.topUpCash == _this.topUpCash)&&(identical(other.topUpNonCash, _this.topUpNonCash) || other.topUpNonCash == _this.topUpNonCash)&&(identical(other.topUpUnknownMethod, _this.topUpUnknownMethod) || other.topUpUnknownMethod == _this.topUpUnknownMethod)&&(identical(other.withdrawCount, _this.withdrawCount) || other.withdrawCount == _this.withdrawCount)&&(identical(other.withdrawAmount, _this.withdrawAmount) || other.withdrawAmount == _this.withdrawAmount)&&(identical(other.reversalCount, _this.reversalCount) || other.reversalCount == _this.reversalCount)&&(identical(other.reversalAmount, _this.reversalAmount) || other.reversalAmount == _this.reversalAmount)&&(identical(other.withoutReceiptCount, _this.withoutReceiptCount) || other.withoutReceiptCount == _this.withoutReceiptCount)&&(identical(other.withoutReceiptCashAmount, _this.withoutReceiptCashAmount) || other.withoutReceiptCashAmount == _this.withoutReceiptCashAmount)&&(identical(other.expenseCount, _this.expenseCount) || other.expenseCount == _this.expenseCount)&&(identical(other.expenseAmount, _this.expenseAmount) || other.expenseAmount == _this.expenseAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CashierTotals;
  return Object.hash(runtimeType,_this.userId,_this.name,_this.topUpCount,_this.topUpCash,_this.topUpNonCash,_this.topUpUnknownMethod,_this.withdrawCount,_this.withdrawAmount,_this.reversalCount,_this.reversalAmount,_this.withoutReceiptCount,_this.withoutReceiptCashAmount,_this.expenseCount,_this.expenseAmount);
}

@override
String toString() {
  final _this = this as CashierTotals;
  return 'CashierTotals(userId: ${_this.userId}, name: ${_this.name}, topUpCount: ${_this.topUpCount}, topUpCash: ${_this.topUpCash}, topUpNonCash: ${_this.topUpNonCash}, topUpUnknownMethod: ${_this.topUpUnknownMethod}, withdrawCount: ${_this.withdrawCount}, withdrawAmount: ${_this.withdrawAmount}, reversalCount: ${_this.reversalCount}, reversalAmount: ${_this.reversalAmount}, withoutReceiptCount: ${_this.withoutReceiptCount}, withoutReceiptCashAmount: ${_this.withoutReceiptCashAmount}, expenseCount: ${_this.expenseCount}, expenseAmount: ${_this.expenseAmount})';
}


}

/// @nodoc
abstract mixin class $CashierTotalsCopyWith<$Res>  {
  factory $CashierTotalsCopyWith(CashierTotals value, $Res Function(CashierTotals) _then) = _$CashierTotalsCopyWithImpl;
@useResult
$Res call({
 int? userId,@JsonKey(fromJson: nonEmptyString) String? name, int topUpCount, num topUpCash, num topUpNonCash, num topUpUnknownMethod, int withdrawCount, num withdrawAmount, int reversalCount, num reversalAmount, int withoutReceiptCount, num withoutReceiptCashAmount, int expenseCount, num expenseAmount
});




}
/// @nodoc
class _$CashierTotalsCopyWithImpl<$Res>
    implements $CashierTotalsCopyWith<$Res> {
  _$CashierTotalsCopyWithImpl(this._self, this._then);

  final CashierTotals _self;
  final $Res Function(CashierTotals) _then;

/// Create a copy of CashierTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = freezed,Object? name = freezed,Object? topUpCount = null,Object? topUpCash = null,Object? topUpNonCash = null,Object? topUpUnknownMethod = null,Object? withdrawCount = null,Object? withdrawAmount = null,Object? reversalCount = null,Object? reversalAmount = null,Object? withoutReceiptCount = null,Object? withoutReceiptCashAmount = null,Object? expenseCount = null,Object? expenseAmount = null,}) {
  return _then(CashierTotals(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,topUpCount: null == topUpCount ? _self.topUpCount : topUpCount // ignore: cast_nullable_to_non_nullable
as int,topUpCash: null == topUpCash ? _self.topUpCash : topUpCash // ignore: cast_nullable_to_non_nullable
as num,topUpNonCash: null == topUpNonCash ? _self.topUpNonCash : topUpNonCash // ignore: cast_nullable_to_non_nullable
as num,topUpUnknownMethod: null == topUpUnknownMethod ? _self.topUpUnknownMethod : topUpUnknownMethod // ignore: cast_nullable_to_non_nullable
as num,withdrawCount: null == withdrawCount ? _self.withdrawCount : withdrawCount // ignore: cast_nullable_to_non_nullable
as int,withdrawAmount: null == withdrawAmount ? _self.withdrawAmount : withdrawAmount // ignore: cast_nullable_to_non_nullable
as num,reversalCount: null == reversalCount ? _self.reversalCount : reversalCount // ignore: cast_nullable_to_non_nullable
as int,reversalAmount: null == reversalAmount ? _self.reversalAmount : reversalAmount // ignore: cast_nullable_to_non_nullable
as num,withoutReceiptCount: null == withoutReceiptCount ? _self.withoutReceiptCount : withoutReceiptCount // ignore: cast_nullable_to_non_nullable
as int,withoutReceiptCashAmount: null == withoutReceiptCashAmount ? _self.withoutReceiptCashAmount : withoutReceiptCashAmount // ignore: cast_nullable_to_non_nullable
as num,expenseCount: null == expenseCount ? _self.expenseCount : expenseCount // ignore: cast_nullable_to_non_nullable
as int,expenseAmount: null == expenseAmount ? _self.expenseAmount : expenseAmount // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [CashierTotals].
extension CashierTotalsPatterns on CashierTotals {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CashierTotals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CashierTotals() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CashierTotals value)  $default,){
final _that = this;
switch (_that) {
case _CashierTotals():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CashierTotals value)?  $default,){
final _that = this;
switch (_that) {
case _CashierTotals() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? userId, @JsonKey(fromJson: nonEmptyString)  String? name,  int topUpCount,  num topUpCash,  num topUpNonCash,  num topUpUnknownMethod,  int withdrawCount,  num withdrawAmount,  int reversalCount,  num reversalAmount,  int withoutReceiptCount,  num withoutReceiptCashAmount,  int expenseCount,  num expenseAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CashierTotals() when $default != null:
return $default(_that.userId,_that.name,_that.topUpCount,_that.topUpCash,_that.topUpNonCash,_that.topUpUnknownMethod,_that.withdrawCount,_that.withdrawAmount,_that.reversalCount,_that.reversalAmount,_that.withoutReceiptCount,_that.withoutReceiptCashAmount,_that.expenseCount,_that.expenseAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? userId, @JsonKey(fromJson: nonEmptyString)  String? name,  int topUpCount,  num topUpCash,  num topUpNonCash,  num topUpUnknownMethod,  int withdrawCount,  num withdrawAmount,  int reversalCount,  num reversalAmount,  int withoutReceiptCount,  num withoutReceiptCashAmount,  int expenseCount,  num expenseAmount)  $default,) {final _that = this;
switch (_that) {
case _CashierTotals():
return $default(_that.userId,_that.name,_that.topUpCount,_that.topUpCash,_that.topUpNonCash,_that.topUpUnknownMethod,_that.withdrawCount,_that.withdrawAmount,_that.reversalCount,_that.reversalAmount,_that.withoutReceiptCount,_that.withoutReceiptCashAmount,_that.expenseCount,_that.expenseAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? userId, @JsonKey(fromJson: nonEmptyString)  String? name,  int topUpCount,  num topUpCash,  num topUpNonCash,  num topUpUnknownMethod,  int withdrawCount,  num withdrawAmount,  int reversalCount,  num reversalAmount,  int withoutReceiptCount,  num withoutReceiptCashAmount,  int expenseCount,  num expenseAmount)?  $default,) {final _that = this;
switch (_that) {
case _CashierTotals() when $default != null:
return $default(_that.userId,_that.name,_that.topUpCount,_that.topUpCash,_that.topUpNonCash,_that.topUpUnknownMethod,_that.withdrawCount,_that.withdrawAmount,_that.reversalCount,_that.reversalAmount,_that.withoutReceiptCount,_that.withoutReceiptCashAmount,_that.expenseCount,_that.expenseAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CashierTotals extends CashierTotals {
  const _CashierTotals({this.userId, @JsonKey(fromJson: nonEmptyString) this.name, this.topUpCount = 0, this.topUpCash = 0, this.topUpNonCash = 0, this.topUpUnknownMethod = 0, this.withdrawCount = 0, this.withdrawAmount = 0, this.reversalCount = 0, this.reversalAmount = 0, this.withoutReceiptCount = 0, this.withoutReceiptCashAmount = 0, this.expenseCount = 0, this.expenseAmount = 0}): super._();
  factory _CashierTotals.fromJson(Map<String, dynamic> json) => _$CashierTotalsFromJson(json);

@override final  int? userId;
@override@JsonKey(fromJson: nonEmptyString) final  String? name;
@override@JsonKey() final  int topUpCount;
@override@JsonKey() final  num topUpCash;
@override@JsonKey() final  num topUpNonCash;
@override@JsonKey() final  num topUpUnknownMethod;
@override@JsonKey() final  int withdrawCount;
@override@JsonKey() final  num withdrawAmount;
@override@JsonKey() final  int reversalCount;
@override@JsonKey() final  num reversalAmount;
/// Top-ups and refunds without a single printed paper receipt.
@override@JsonKey() final  int withoutReceiptCount;
@override@JsonKey() final  num withoutReceiptCashAmount;
@override@JsonKey() final  int expenseCount;
@override@JsonKey() final  num expenseAmount;

/// Create a copy of CashierTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashierTotalsCopyWith<_CashierTotals> get copyWith => __$CashierTotalsCopyWithImpl<_CashierTotals>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashierTotals&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.topUpCount, topUpCount) || other.topUpCount == topUpCount)&&(identical(other.topUpCash, topUpCash) || other.topUpCash == topUpCash)&&(identical(other.topUpNonCash, topUpNonCash) || other.topUpNonCash == topUpNonCash)&&(identical(other.topUpUnknownMethod, topUpUnknownMethod) || other.topUpUnknownMethod == topUpUnknownMethod)&&(identical(other.withdrawCount, withdrawCount) || other.withdrawCount == withdrawCount)&&(identical(other.withdrawAmount, withdrawAmount) || other.withdrawAmount == withdrawAmount)&&(identical(other.reversalCount, reversalCount) || other.reversalCount == reversalCount)&&(identical(other.reversalAmount, reversalAmount) || other.reversalAmount == reversalAmount)&&(identical(other.withoutReceiptCount, withoutReceiptCount) || other.withoutReceiptCount == withoutReceiptCount)&&(identical(other.withoutReceiptCashAmount, withoutReceiptCashAmount) || other.withoutReceiptCashAmount == withoutReceiptCashAmount)&&(identical(other.expenseCount, expenseCount) || other.expenseCount == expenseCount)&&(identical(other.expenseAmount, expenseAmount) || other.expenseAmount == expenseAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,name,topUpCount,topUpCash,topUpNonCash,topUpUnknownMethod,withdrawCount,withdrawAmount,reversalCount,reversalAmount,withoutReceiptCount,withoutReceiptCashAmount,expenseCount,expenseAmount);
}

@override
String toString() {
    return 'CashierTotals(userId: $userId, name: $name, topUpCount: $topUpCount, topUpCash: $topUpCash, topUpNonCash: $topUpNonCash, topUpUnknownMethod: $topUpUnknownMethod, withdrawCount: $withdrawCount, withdrawAmount: $withdrawAmount, reversalCount: $reversalCount, reversalAmount: $reversalAmount, withoutReceiptCount: $withoutReceiptCount, withoutReceiptCashAmount: $withoutReceiptCashAmount, expenseCount: $expenseCount, expenseAmount: $expenseAmount)';
}


}

/// @nodoc
abstract mixin class _$CashierTotalsCopyWith<$Res> implements $CashierTotalsCopyWith<$Res> {
  factory _$CashierTotalsCopyWith(_CashierTotals value, $Res Function(_CashierTotals) _then) = __$CashierTotalsCopyWithImpl;
@override @useResult
$Res call({
 int? userId,@JsonKey(fromJson: nonEmptyString) String? name, int topUpCount, num topUpCash, num topUpNonCash, num topUpUnknownMethod, int withdrawCount, num withdrawAmount, int reversalCount, num reversalAmount, int withoutReceiptCount, num withoutReceiptCashAmount, int expenseCount, num expenseAmount
});




}
/// @nodoc
class __$CashierTotalsCopyWithImpl<$Res>
    implements _$CashierTotalsCopyWith<$Res> {
  __$CashierTotalsCopyWithImpl(this._self, this._then);

  final _CashierTotals _self;
  final $Res Function(_CashierTotals) _then;

/// Create a copy of CashierTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = freezed,Object? name = freezed,Object? topUpCount = null,Object? topUpCash = null,Object? topUpNonCash = null,Object? topUpUnknownMethod = null,Object? withdrawCount = null,Object? withdrawAmount = null,Object? reversalCount = null,Object? reversalAmount = null,Object? withoutReceiptCount = null,Object? withoutReceiptCashAmount = null,Object? expenseCount = null,Object? expenseAmount = null,}) {
  return _then(_CashierTotals(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,topUpCount: null == topUpCount ? _self.topUpCount : topUpCount // ignore: cast_nullable_to_non_nullable
as int,topUpCash: null == topUpCash ? _self.topUpCash : topUpCash // ignore: cast_nullable_to_non_nullable
as num,topUpNonCash: null == topUpNonCash ? _self.topUpNonCash : topUpNonCash // ignore: cast_nullable_to_non_nullable
as num,topUpUnknownMethod: null == topUpUnknownMethod ? _self.topUpUnknownMethod : topUpUnknownMethod // ignore: cast_nullable_to_non_nullable
as num,withdrawCount: null == withdrawCount ? _self.withdrawCount : withdrawCount // ignore: cast_nullable_to_non_nullable
as int,withdrawAmount: null == withdrawAmount ? _self.withdrawAmount : withdrawAmount // ignore: cast_nullable_to_non_nullable
as num,reversalCount: null == reversalCount ? _self.reversalCount : reversalCount // ignore: cast_nullable_to_non_nullable
as int,reversalAmount: null == reversalAmount ? _self.reversalAmount : reversalAmount // ignore: cast_nullable_to_non_nullable
as num,withoutReceiptCount: null == withoutReceiptCount ? _self.withoutReceiptCount : withoutReceiptCount // ignore: cast_nullable_to_non_nullable
as int,withoutReceiptCashAmount: null == withoutReceiptCashAmount ? _self.withoutReceiptCashAmount : withoutReceiptCashAmount // ignore: cast_nullable_to_non_nullable
as num,expenseCount: null == expenseCount ? _self.expenseCount : expenseCount // ignore: cast_nullable_to_non_nullable
as int,expenseAmount: null == expenseAmount ? _self.expenseAmount : expenseAmount // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$CashOperation {

@JsonKey(defaultValue: 0) int get accountLogId;@JsonKey(fromJson: nonEmptyString) String? get receiptCode;/// `TopUp` or `Withdraw`.
@JsonKey(defaultValue: '') String get type;/// Signed: a refund is negative.
 num get amount;@JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? get paymentMethod;@JsonKey(fromJson: parseDate) DateTime? get createdAt;@JsonKey(fromJson: nonEmptyString) String? get cashierName; int? get studentId;@JsonKey(fromJson: nonEmptyString) String? get studentName;@JsonKey(fromJson: nonEmptyString) String? get note; bool get isReversed; bool get receiptPrinted;/// `false`: no SMS reached the client; `null`: before SMS were tied to operations.
 bool? get clientNotified;
/// Create a copy of CashOperation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashOperationCopyWith<CashOperation> get copyWith => _$CashOperationCopyWithImpl<CashOperation>(this as CashOperation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CashOperation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashOperation&&(identical(other.accountLogId, _this.accountLogId) || other.accountLogId == _this.accountLogId)&&(identical(other.receiptCode, _this.receiptCode) || other.receiptCode == _this.receiptCode)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.paymentMethod, _this.paymentMethod) || other.paymentMethod == _this.paymentMethod)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.cashierName, _this.cashierName) || other.cashierName == _this.cashierName)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.studentName, _this.studentName) || other.studentName == _this.studentName)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.isReversed, _this.isReversed) || other.isReversed == _this.isReversed)&&(identical(other.receiptPrinted, _this.receiptPrinted) || other.receiptPrinted == _this.receiptPrinted)&&(identical(other.clientNotified, _this.clientNotified) || other.clientNotified == _this.clientNotified));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CashOperation;
  return Object.hash(runtimeType,_this.accountLogId,_this.receiptCode,_this.type,_this.amount,_this.paymentMethod,_this.createdAt,_this.cashierName,_this.studentId,_this.studentName,_this.note,_this.isReversed,_this.receiptPrinted,_this.clientNotified);
}

@override
String toString() {
  final _this = this as CashOperation;
  return 'CashOperation(accountLogId: ${_this.accountLogId}, receiptCode: ${_this.receiptCode}, type: ${_this.type}, amount: ${_this.amount}, paymentMethod: ${_this.paymentMethod}, createdAt: ${_this.createdAt}, cashierName: ${_this.cashierName}, studentId: ${_this.studentId}, studentName: ${_this.studentName}, note: ${_this.note}, isReversed: ${_this.isReversed}, receiptPrinted: ${_this.receiptPrinted}, clientNotified: ${_this.clientNotified})';
}


}

/// @nodoc
abstract mixin class $CashOperationCopyWith<$Res>  {
  factory $CashOperationCopyWith(CashOperation value, $Res Function(CashOperation) _then) = _$CashOperationCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int accountLogId,@JsonKey(fromJson: nonEmptyString) String? receiptCode,@JsonKey(defaultValue: '') String type, num amount,@JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? paymentMethod,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: nonEmptyString) String? cashierName, int? studentId,@JsonKey(fromJson: nonEmptyString) String? studentName,@JsonKey(fromJson: nonEmptyString) String? note, bool isReversed, bool receiptPrinted, bool? clientNotified
});




}
/// @nodoc
class _$CashOperationCopyWithImpl<$Res>
    implements $CashOperationCopyWith<$Res> {
  _$CashOperationCopyWithImpl(this._self, this._then);

  final CashOperation _self;
  final $Res Function(CashOperation) _then;

/// Create a copy of CashOperation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountLogId = null,Object? receiptCode = freezed,Object? type = null,Object? amount = null,Object? paymentMethod = freezed,Object? createdAt = freezed,Object? cashierName = freezed,Object? studentId = freezed,Object? studentName = freezed,Object? note = freezed,Object? isReversed = null,Object? receiptPrinted = null,Object? clientNotified = freezed,}) {
  return _then(CashOperation(
accountLogId: null == accountLogId ? _self.accountLogId : accountLogId // ignore: cast_nullable_to_non_nullable
as int,receiptCode: freezed == receiptCode ? _self.receiptCode : receiptCode // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cashierName: freezed == cashierName ? _self.cashierName : cashierName // ignore: cast_nullable_to_non_nullable
as String?,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,studentName: freezed == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,isReversed: null == isReversed ? _self.isReversed : isReversed // ignore: cast_nullable_to_non_nullable
as bool,receiptPrinted: null == receiptPrinted ? _self.receiptPrinted : receiptPrinted // ignore: cast_nullable_to_non_nullable
as bool,clientNotified: freezed == clientNotified ? _self.clientNotified : clientNotified // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [CashOperation].
extension CashOperationPatterns on CashOperation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CashOperation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CashOperation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CashOperation value)  $default,){
final _that = this;
switch (_that) {
case _CashOperation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CashOperation value)?  $default,){
final _that = this;
switch (_that) {
case _CashOperation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int accountLogId, @JsonKey(fromJson: nonEmptyString)  String? receiptCode, @JsonKey(defaultValue: '')  String type,  num amount, @JsonKey(fromJson: PaymentMethod.fromValue)  PaymentMethod? paymentMethod, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: nonEmptyString)  String? cashierName,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName, @JsonKey(fromJson: nonEmptyString)  String? note,  bool isReversed,  bool receiptPrinted,  bool? clientNotified)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CashOperation() when $default != null:
return $default(_that.accountLogId,_that.receiptCode,_that.type,_that.amount,_that.paymentMethod,_that.createdAt,_that.cashierName,_that.studentId,_that.studentName,_that.note,_that.isReversed,_that.receiptPrinted,_that.clientNotified);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int accountLogId, @JsonKey(fromJson: nonEmptyString)  String? receiptCode, @JsonKey(defaultValue: '')  String type,  num amount, @JsonKey(fromJson: PaymentMethod.fromValue)  PaymentMethod? paymentMethod, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: nonEmptyString)  String? cashierName,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName, @JsonKey(fromJson: nonEmptyString)  String? note,  bool isReversed,  bool receiptPrinted,  bool? clientNotified)  $default,) {final _that = this;
switch (_that) {
case _CashOperation():
return $default(_that.accountLogId,_that.receiptCode,_that.type,_that.amount,_that.paymentMethod,_that.createdAt,_that.cashierName,_that.studentId,_that.studentName,_that.note,_that.isReversed,_that.receiptPrinted,_that.clientNotified);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int accountLogId, @JsonKey(fromJson: nonEmptyString)  String? receiptCode, @JsonKey(defaultValue: '')  String type,  num amount, @JsonKey(fromJson: PaymentMethod.fromValue)  PaymentMethod? paymentMethod, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: nonEmptyString)  String? cashierName,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName, @JsonKey(fromJson: nonEmptyString)  String? note,  bool isReversed,  bool receiptPrinted,  bool? clientNotified)?  $default,) {final _that = this;
switch (_that) {
case _CashOperation() when $default != null:
return $default(_that.accountLogId,_that.receiptCode,_that.type,_that.amount,_that.paymentMethod,_that.createdAt,_that.cashierName,_that.studentId,_that.studentName,_that.note,_that.isReversed,_that.receiptPrinted,_that.clientNotified);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CashOperation implements CashOperation {
  const _CashOperation({@JsonKey(defaultValue: 0) required this.accountLogId, @JsonKey(fromJson: nonEmptyString) this.receiptCode, @JsonKey(defaultValue: '') required this.type, this.amount = 0, @JsonKey(fromJson: PaymentMethod.fromValue) this.paymentMethod, @JsonKey(fromJson: parseDate) this.createdAt, @JsonKey(fromJson: nonEmptyString) this.cashierName, this.studentId, @JsonKey(fromJson: nonEmptyString) this.studentName, @JsonKey(fromJson: nonEmptyString) this.note, this.isReversed = false, this.receiptPrinted = false, this.clientNotified});
  factory _CashOperation.fromJson(Map<String, dynamic> json) => _$CashOperationFromJson(json);

@override@JsonKey(defaultValue: 0) final  int accountLogId;
@override@JsonKey(fromJson: nonEmptyString) final  String? receiptCode;
/// `TopUp` or `Withdraw`.
@override@JsonKey(defaultValue: '') final  String type;
/// Signed: a refund is negative.
@override@JsonKey() final  num amount;
@override@JsonKey(fromJson: PaymentMethod.fromValue) final  PaymentMethod? paymentMethod;
@override@JsonKey(fromJson: parseDate) final  DateTime? createdAt;
@override@JsonKey(fromJson: nonEmptyString) final  String? cashierName;
@override final  int? studentId;
@override@JsonKey(fromJson: nonEmptyString) final  String? studentName;
@override@JsonKey(fromJson: nonEmptyString) final  String? note;
@override@JsonKey() final  bool isReversed;
@override@JsonKey() final  bool receiptPrinted;
/// `false`: no SMS reached the client; `null`: before SMS were tied to operations.
@override final  bool? clientNotified;

/// Create a copy of CashOperation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashOperationCopyWith<_CashOperation> get copyWith => __$CashOperationCopyWithImpl<_CashOperation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashOperation&&(identical(other.accountLogId, accountLogId) || other.accountLogId == accountLogId)&&(identical(other.receiptCode, receiptCode) || other.receiptCode == receiptCode)&&(identical(other.type, type) || other.type == type)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.cashierName, cashierName) || other.cashierName == cashierName)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.studentName, studentName) || other.studentName == studentName)&&(identical(other.note, note) || other.note == note)&&(identical(other.isReversed, isReversed) || other.isReversed == isReversed)&&(identical(other.receiptPrinted, receiptPrinted) || other.receiptPrinted == receiptPrinted)&&(identical(other.clientNotified, clientNotified) || other.clientNotified == clientNotified));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accountLogId,receiptCode,type,amount,paymentMethod,createdAt,cashierName,studentId,studentName,note,isReversed,receiptPrinted,clientNotified);
}

@override
String toString() {
    return 'CashOperation(accountLogId: $accountLogId, receiptCode: $receiptCode, type: $type, amount: $amount, paymentMethod: $paymentMethod, createdAt: $createdAt, cashierName: $cashierName, studentId: $studentId, studentName: $studentName, note: $note, isReversed: $isReversed, receiptPrinted: $receiptPrinted, clientNotified: $clientNotified)';
}


}

/// @nodoc
abstract mixin class _$CashOperationCopyWith<$Res> implements $CashOperationCopyWith<$Res> {
  factory _$CashOperationCopyWith(_CashOperation value, $Res Function(_CashOperation) _then) = __$CashOperationCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int accountLogId,@JsonKey(fromJson: nonEmptyString) String? receiptCode,@JsonKey(defaultValue: '') String type, num amount,@JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? paymentMethod,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: nonEmptyString) String? cashierName, int? studentId,@JsonKey(fromJson: nonEmptyString) String? studentName,@JsonKey(fromJson: nonEmptyString) String? note, bool isReversed, bool receiptPrinted, bool? clientNotified
});




}
/// @nodoc
class __$CashOperationCopyWithImpl<$Res>
    implements _$CashOperationCopyWith<$Res> {
  __$CashOperationCopyWithImpl(this._self, this._then);

  final _CashOperation _self;
  final $Res Function(_CashOperation) _then;

/// Create a copy of CashOperation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountLogId = null,Object? receiptCode = freezed,Object? type = null,Object? amount = null,Object? paymentMethod = freezed,Object? createdAt = freezed,Object? cashierName = freezed,Object? studentId = freezed,Object? studentName = freezed,Object? note = freezed,Object? isReversed = null,Object? receiptPrinted = null,Object? clientNotified = freezed,}) {
  return _then(_CashOperation(
accountLogId: null == accountLogId ? _self.accountLogId : accountLogId // ignore: cast_nullable_to_non_nullable
as int,receiptCode: freezed == receiptCode ? _self.receiptCode : receiptCode // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cashierName: freezed == cashierName ? _self.cashierName : cashierName // ignore: cast_nullable_to_non_nullable
as String?,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,studentName: freezed == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,isReversed: null == isReversed ? _self.isReversed : isReversed // ignore: cast_nullable_to_non_nullable
as bool,receiptPrinted: null == receiptPrinted ? _self.receiptPrinted : receiptPrinted // ignore: cast_nullable_to_non_nullable
as bool,clientNotified: freezed == clientNotified ? _self.clientNotified : clientNotified // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$CashCorrection {

@JsonKey(defaultValue: 0) int get accountLogId;@JsonKey(fromJson: CashCorrectionKind.fromValue) CashCorrectionKind? get kind; num get amount;@JsonKey(fromJson: parseDate) DateTime? get createdAt;@JsonKey(fromJson: nonEmptyString) String? get performedByName; int? get studentId;@JsonKey(fromJson: nonEmptyString) String? get studentName;@JsonKey(fromJson: nonEmptyString) String? get reason;@JsonKey(fromJson: nonEmptyString) String? get receiptCode;@JsonKey(fromJson: _original) CashEntry? get original;
/// Create a copy of CashCorrection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashCorrectionCopyWith<CashCorrection> get copyWith => _$CashCorrectionCopyWithImpl<CashCorrection>(this as CashCorrection, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CashCorrection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashCorrection&&(identical(other.accountLogId, _this.accountLogId) || other.accountLogId == _this.accountLogId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.performedByName, _this.performedByName) || other.performedByName == _this.performedByName)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.studentName, _this.studentName) || other.studentName == _this.studentName)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.receiptCode, _this.receiptCode) || other.receiptCode == _this.receiptCode)&&(identical(other.original, _this.original) || other.original == _this.original));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CashCorrection;
  return Object.hash(runtimeType,_this.accountLogId,_this.kind,_this.amount,_this.createdAt,_this.performedByName,_this.studentId,_this.studentName,_this.reason,_this.receiptCode,_this.original);
}

@override
String toString() {
  final _this = this as CashCorrection;
  return 'CashCorrection(accountLogId: ${_this.accountLogId}, kind: ${_this.kind}, amount: ${_this.amount}, createdAt: ${_this.createdAt}, performedByName: ${_this.performedByName}, studentId: ${_this.studentId}, studentName: ${_this.studentName}, reason: ${_this.reason}, receiptCode: ${_this.receiptCode}, original: ${_this.original})';
}


}

/// @nodoc
abstract mixin class $CashCorrectionCopyWith<$Res>  {
  factory $CashCorrectionCopyWith(CashCorrection value, $Res Function(CashCorrection) _then) = _$CashCorrectionCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int accountLogId,@JsonKey(fromJson: CashCorrectionKind.fromValue) CashCorrectionKind? kind, num amount,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: nonEmptyString) String? performedByName, int? studentId,@JsonKey(fromJson: nonEmptyString) String? studentName,@JsonKey(fromJson: nonEmptyString) String? reason,@JsonKey(fromJson: nonEmptyString) String? receiptCode,@JsonKey(fromJson: _original) CashEntry? original
});


$CashEntryCopyWith<$Res>? get original;

}
/// @nodoc
class _$CashCorrectionCopyWithImpl<$Res>
    implements $CashCorrectionCopyWith<$Res> {
  _$CashCorrectionCopyWithImpl(this._self, this._then);

  final CashCorrection _self;
  final $Res Function(CashCorrection) _then;

/// Create a copy of CashCorrection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountLogId = null,Object? kind = freezed,Object? amount = null,Object? createdAt = freezed,Object? performedByName = freezed,Object? studentId = freezed,Object? studentName = freezed,Object? reason = freezed,Object? receiptCode = freezed,Object? original = freezed,}) {
  return _then(CashCorrection(
accountLogId: null == accountLogId ? _self.accountLogId : accountLogId // ignore: cast_nullable_to_non_nullable
as int,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CashCorrectionKind?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,performedByName: freezed == performedByName ? _self.performedByName : performedByName // ignore: cast_nullable_to_non_nullable
as String?,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,studentName: freezed == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,receiptCode: freezed == receiptCode ? _self.receiptCode : receiptCode // ignore: cast_nullable_to_non_nullable
as String?,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as CashEntry?,
  ));
}
/// Create a copy of CashCorrection
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CashEntryCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $CashEntryCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}


/// Adds pattern-matching-related methods to [CashCorrection].
extension CashCorrectionPatterns on CashCorrection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CashCorrection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CashCorrection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CashCorrection value)  $default,){
final _that = this;
switch (_that) {
case _CashCorrection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CashCorrection value)?  $default,){
final _that = this;
switch (_that) {
case _CashCorrection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int accountLogId, @JsonKey(fromJson: CashCorrectionKind.fromValue)  CashCorrectionKind? kind,  num amount, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: nonEmptyString)  String? performedByName,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName, @JsonKey(fromJson: nonEmptyString)  String? reason, @JsonKey(fromJson: nonEmptyString)  String? receiptCode, @JsonKey(fromJson: _original)  CashEntry? original)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CashCorrection() when $default != null:
return $default(_that.accountLogId,_that.kind,_that.amount,_that.createdAt,_that.performedByName,_that.studentId,_that.studentName,_that.reason,_that.receiptCode,_that.original);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int accountLogId, @JsonKey(fromJson: CashCorrectionKind.fromValue)  CashCorrectionKind? kind,  num amount, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: nonEmptyString)  String? performedByName,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName, @JsonKey(fromJson: nonEmptyString)  String? reason, @JsonKey(fromJson: nonEmptyString)  String? receiptCode, @JsonKey(fromJson: _original)  CashEntry? original)  $default,) {final _that = this;
switch (_that) {
case _CashCorrection():
return $default(_that.accountLogId,_that.kind,_that.amount,_that.createdAt,_that.performedByName,_that.studentId,_that.studentName,_that.reason,_that.receiptCode,_that.original);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int accountLogId, @JsonKey(fromJson: CashCorrectionKind.fromValue)  CashCorrectionKind? kind,  num amount, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: nonEmptyString)  String? performedByName,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName, @JsonKey(fromJson: nonEmptyString)  String? reason, @JsonKey(fromJson: nonEmptyString)  String? receiptCode, @JsonKey(fromJson: _original)  CashEntry? original)?  $default,) {final _that = this;
switch (_that) {
case _CashCorrection() when $default != null:
return $default(_that.accountLogId,_that.kind,_that.amount,_that.createdAt,_that.performedByName,_that.studentId,_that.studentName,_that.reason,_that.receiptCode,_that.original);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CashCorrection implements CashCorrection {
  const _CashCorrection({@JsonKey(defaultValue: 0) required this.accountLogId, @JsonKey(fromJson: CashCorrectionKind.fromValue) this.kind, this.amount = 0, @JsonKey(fromJson: parseDate) this.createdAt, @JsonKey(fromJson: nonEmptyString) this.performedByName, this.studentId, @JsonKey(fromJson: nonEmptyString) this.studentName, @JsonKey(fromJson: nonEmptyString) this.reason, @JsonKey(fromJson: nonEmptyString) this.receiptCode, @JsonKey(fromJson: _original) this.original});
  factory _CashCorrection.fromJson(Map<String, dynamic> json) => _$CashCorrectionFromJson(json);

@override@JsonKey(defaultValue: 0) final  int accountLogId;
@override@JsonKey(fromJson: CashCorrectionKind.fromValue) final  CashCorrectionKind? kind;
@override@JsonKey() final  num amount;
@override@JsonKey(fromJson: parseDate) final  DateTime? createdAt;
@override@JsonKey(fromJson: nonEmptyString) final  String? performedByName;
@override final  int? studentId;
@override@JsonKey(fromJson: nonEmptyString) final  String? studentName;
@override@JsonKey(fromJson: nonEmptyString) final  String? reason;
@override@JsonKey(fromJson: nonEmptyString) final  String? receiptCode;
@override@JsonKey(fromJson: _original) final  CashEntry? original;

/// Create a copy of CashCorrection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashCorrectionCopyWith<_CashCorrection> get copyWith => __$CashCorrectionCopyWithImpl<_CashCorrection>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashCorrection&&(identical(other.accountLogId, accountLogId) || other.accountLogId == accountLogId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.performedByName, performedByName) || other.performedByName == performedByName)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.studentName, studentName) || other.studentName == studentName)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.receiptCode, receiptCode) || other.receiptCode == receiptCode)&&(identical(other.original, original) || other.original == original));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accountLogId,kind,amount,createdAt,performedByName,studentId,studentName,reason,receiptCode,original);
}

@override
String toString() {
    return 'CashCorrection(accountLogId: $accountLogId, kind: $kind, amount: $amount, createdAt: $createdAt, performedByName: $performedByName, studentId: $studentId, studentName: $studentName, reason: $reason, receiptCode: $receiptCode, original: $original)';
}


}

/// @nodoc
abstract mixin class _$CashCorrectionCopyWith<$Res> implements $CashCorrectionCopyWith<$Res> {
  factory _$CashCorrectionCopyWith(_CashCorrection value, $Res Function(_CashCorrection) _then) = __$CashCorrectionCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int accountLogId,@JsonKey(fromJson: CashCorrectionKind.fromValue) CashCorrectionKind? kind, num amount,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: nonEmptyString) String? performedByName, int? studentId,@JsonKey(fromJson: nonEmptyString) String? studentName,@JsonKey(fromJson: nonEmptyString) String? reason,@JsonKey(fromJson: nonEmptyString) String? receiptCode,@JsonKey(fromJson: _original) CashEntry? original
});


@override $CashEntryCopyWith<$Res>? get original;

}
/// @nodoc
class __$CashCorrectionCopyWithImpl<$Res>
    implements _$CashCorrectionCopyWith<$Res> {
  __$CashCorrectionCopyWithImpl(this._self, this._then);

  final _CashCorrection _self;
  final $Res Function(_CashCorrection) _then;

/// Create a copy of CashCorrection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountLogId = null,Object? kind = freezed,Object? amount = null,Object? createdAt = freezed,Object? performedByName = freezed,Object? studentId = freezed,Object? studentName = freezed,Object? reason = freezed,Object? receiptCode = freezed,Object? original = freezed,}) {
  return _then(_CashCorrection(
accountLogId: null == accountLogId ? _self.accountLogId : accountLogId // ignore: cast_nullable_to_non_nullable
as int,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CashCorrectionKind?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,performedByName: freezed == performedByName ? _self.performedByName : performedByName // ignore: cast_nullable_to_non_nullable
as String?,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,studentName: freezed == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,receiptCode: freezed == receiptCode ? _self.receiptCode : receiptCode // ignore: cast_nullable_to_non_nullable
as String?,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as CashEntry?,
  ));
}

/// Create a copy of CashCorrection
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CashEntryCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $CashEntryCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}


/// @nodoc
mixin _$CashEntry {

@JsonKey(defaultValue: '') String get type; num get amount;@JsonKey(fromJson: parseDate) DateTime? get createdAt;@JsonKey(fromJson: nonEmptyString) String? get cashierName;@JsonKey(fromJson: nonEmptyString) String? get receiptCode;
/// Create a copy of CashEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashEntryCopyWith<CashEntry> get copyWith => _$CashEntryCopyWithImpl<CashEntry>(this as CashEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CashEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashEntry&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.cashierName, _this.cashierName) || other.cashierName == _this.cashierName)&&(identical(other.receiptCode, _this.receiptCode) || other.receiptCode == _this.receiptCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CashEntry;
  return Object.hash(runtimeType,_this.type,_this.amount,_this.createdAt,_this.cashierName,_this.receiptCode);
}

@override
String toString() {
  final _this = this as CashEntry;
  return 'CashEntry(type: ${_this.type}, amount: ${_this.amount}, createdAt: ${_this.createdAt}, cashierName: ${_this.cashierName}, receiptCode: ${_this.receiptCode})';
}


}

/// @nodoc
abstract mixin class $CashEntryCopyWith<$Res>  {
  factory $CashEntryCopyWith(CashEntry value, $Res Function(CashEntry) _then) = _$CashEntryCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: '') String type, num amount,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: nonEmptyString) String? cashierName,@JsonKey(fromJson: nonEmptyString) String? receiptCode
});




}
/// @nodoc
class _$CashEntryCopyWithImpl<$Res>
    implements $CashEntryCopyWith<$Res> {
  _$CashEntryCopyWithImpl(this._self, this._then);

  final CashEntry _self;
  final $Res Function(CashEntry) _then;

/// Create a copy of CashEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? amount = null,Object? createdAt = freezed,Object? cashierName = freezed,Object? receiptCode = freezed,}) {
  return _then(CashEntry(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cashierName: freezed == cashierName ? _self.cashierName : cashierName // ignore: cast_nullable_to_non_nullable
as String?,receiptCode: freezed == receiptCode ? _self.receiptCode : receiptCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CashEntry].
extension CashEntryPatterns on CashEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CashEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CashEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CashEntry value)  $default,){
final _that = this;
switch (_that) {
case _CashEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CashEntry value)?  $default,){
final _that = this;
switch (_that) {
case _CashEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String type,  num amount, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: nonEmptyString)  String? cashierName, @JsonKey(fromJson: nonEmptyString)  String? receiptCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CashEntry() when $default != null:
return $default(_that.type,_that.amount,_that.createdAt,_that.cashierName,_that.receiptCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String type,  num amount, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: nonEmptyString)  String? cashierName, @JsonKey(fromJson: nonEmptyString)  String? receiptCode)  $default,) {final _that = this;
switch (_that) {
case _CashEntry():
return $default(_that.type,_that.amount,_that.createdAt,_that.cashierName,_that.receiptCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: '')  String type,  num amount, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: nonEmptyString)  String? cashierName, @JsonKey(fromJson: nonEmptyString)  String? receiptCode)?  $default,) {final _that = this;
switch (_that) {
case _CashEntry() when $default != null:
return $default(_that.type,_that.amount,_that.createdAt,_that.cashierName,_that.receiptCode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CashEntry implements CashEntry {
  const _CashEntry({@JsonKey(defaultValue: '') required this.type, this.amount = 0, @JsonKey(fromJson: parseDate) this.createdAt, @JsonKey(fromJson: nonEmptyString) this.cashierName, @JsonKey(fromJson: nonEmptyString) this.receiptCode});
  factory _CashEntry.fromJson(Map<String, dynamic> json) => _$CashEntryFromJson(json);

@override@JsonKey(defaultValue: '') final  String type;
@override@JsonKey() final  num amount;
@override@JsonKey(fromJson: parseDate) final  DateTime? createdAt;
@override@JsonKey(fromJson: nonEmptyString) final  String? cashierName;
@override@JsonKey(fromJson: nonEmptyString) final  String? receiptCode;

/// Create a copy of CashEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashEntryCopyWith<_CashEntry> get copyWith => __$CashEntryCopyWithImpl<_CashEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashEntry&&(identical(other.type, type) || other.type == type)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.cashierName, cashierName) || other.cashierName == cashierName)&&(identical(other.receiptCode, receiptCode) || other.receiptCode == receiptCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,amount,createdAt,cashierName,receiptCode);
}

@override
String toString() {
    return 'CashEntry(type: $type, amount: $amount, createdAt: $createdAt, cashierName: $cashierName, receiptCode: $receiptCode)';
}


}

/// @nodoc
abstract mixin class _$CashEntryCopyWith<$Res> implements $CashEntryCopyWith<$Res> {
  factory _$CashEntryCopyWith(_CashEntry value, $Res Function(_CashEntry) _then) = __$CashEntryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: '') String type, num amount,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: nonEmptyString) String? cashierName,@JsonKey(fromJson: nonEmptyString) String? receiptCode
});




}
/// @nodoc
class __$CashEntryCopyWithImpl<$Res>
    implements _$CashEntryCopyWith<$Res> {
  __$CashEntryCopyWithImpl(this._self, this._then);

  final _CashEntry _self;
  final $Res Function(_CashEntry) _then;

/// Create a copy of CashEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? amount = null,Object? createdAt = freezed,Object? cashierName = freezed,Object? receiptCode = freezed,}) {
  return _then(_CashEntry(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cashierName: freezed == cashierName ? _self.cashierName : cashierName // ignore: cast_nullable_to_non_nullable
as String?,receiptCode: freezed == receiptCode ? _self.receiptCode : receiptCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

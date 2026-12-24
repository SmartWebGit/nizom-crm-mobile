// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_flow_totals.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashFlowTotals {

/// The period the server applied: shown on the filter (`report` only).
@JsonKey(fromJson: parseDate) DateTime? get from;@JsonKey(fromJson: parseDate) DateTime? get to;/// Net of cancellations: may be below zero.
 num get totalAmount; num get cashAmount; num get onlineAmount; num get unknownMethodAmount; int get count;/// How much was cancelled, without a sign; already taken off [totalAmount].
 num get reversedAmount; int get reversalCount;@JsonKey(readValue: objectList) List<CashFlowShare> get categoryBreakdown;/// Debts forgiven in the period (`daily-report` only): not money, shown apart.
 num get writtenOffAmount;/// An Admin sees no salaries: the server says so in its own words (`api/salary-visibility.md`).
@JsonKey(fromJson: nonEmptyString) String? get notice;/// The sums are without the salaries; [expenseTitle] is the name they then go by.
 bool get salaryExcluded;@JsonKey(fromJson: nonEmptyString) String? get expenseTitle;
/// Create a copy of CashFlowTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashFlowTotalsCopyWith<CashFlowTotals> get copyWith => _$CashFlowTotalsCopyWithImpl<CashFlowTotals>(this as CashFlowTotals, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CashFlowTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashFlowTotals&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.totalAmount, _this.totalAmount) || other.totalAmount == _this.totalAmount)&&(identical(other.cashAmount, _this.cashAmount) || other.cashAmount == _this.cashAmount)&&(identical(other.onlineAmount, _this.onlineAmount) || other.onlineAmount == _this.onlineAmount)&&(identical(other.unknownMethodAmount, _this.unknownMethodAmount) || other.unknownMethodAmount == _this.unknownMethodAmount)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.reversedAmount, _this.reversedAmount) || other.reversedAmount == _this.reversedAmount)&&(identical(other.reversalCount, _this.reversalCount) || other.reversalCount == _this.reversalCount)&&const DeepCollectionEquality().equals(other.categoryBreakdown, _this.categoryBreakdown)&&(identical(other.writtenOffAmount, _this.writtenOffAmount) || other.writtenOffAmount == _this.writtenOffAmount)&&(identical(other.notice, _this.notice) || other.notice == _this.notice)&&(identical(other.salaryExcluded, _this.salaryExcluded) || other.salaryExcluded == _this.salaryExcluded)&&(identical(other.expenseTitle, _this.expenseTitle) || other.expenseTitle == _this.expenseTitle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CashFlowTotals;
  return Object.hash(runtimeType,_this.from,_this.to,_this.totalAmount,_this.cashAmount,_this.onlineAmount,_this.unknownMethodAmount,_this.count,_this.reversedAmount,_this.reversalCount,const DeepCollectionEquality().hash(_this.categoryBreakdown),_this.writtenOffAmount,_this.notice,_this.salaryExcluded,_this.expenseTitle);
}

@override
String toString() {
  final _this = this as CashFlowTotals;
  return 'CashFlowTotals(from: ${_this.from}, to: ${_this.to}, totalAmount: ${_this.totalAmount}, cashAmount: ${_this.cashAmount}, onlineAmount: ${_this.onlineAmount}, unknownMethodAmount: ${_this.unknownMethodAmount}, count: ${_this.count}, reversedAmount: ${_this.reversedAmount}, reversalCount: ${_this.reversalCount}, categoryBreakdown: ${_this.categoryBreakdown}, writtenOffAmount: ${_this.writtenOffAmount}, notice: ${_this.notice}, salaryExcluded: ${_this.salaryExcluded}, expenseTitle: ${_this.expenseTitle})';
}


}

/// @nodoc
abstract mixin class $CashFlowTotalsCopyWith<$Res>  {
  factory $CashFlowTotalsCopyWith(CashFlowTotals value, $Res Function(CashFlowTotals) _then) = _$CashFlowTotalsCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? from,@JsonKey(fromJson: parseDate) DateTime? to, num totalAmount, num cashAmount, num onlineAmount, num unknownMethodAmount, int count, num reversedAmount, int reversalCount,@JsonKey(readValue: objectList) List<CashFlowShare> categoryBreakdown, num writtenOffAmount,@JsonKey(fromJson: nonEmptyString) String? notice, bool salaryExcluded,@JsonKey(fromJson: nonEmptyString) String? expenseTitle
});




}
/// @nodoc
class _$CashFlowTotalsCopyWithImpl<$Res>
    implements $CashFlowTotalsCopyWith<$Res> {
  _$CashFlowTotalsCopyWithImpl(this._self, this._then);

  final CashFlowTotals _self;
  final $Res Function(CashFlowTotals) _then;

/// Create a copy of CashFlowTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? from = freezed,Object? to = freezed,Object? totalAmount = null,Object? cashAmount = null,Object? onlineAmount = null,Object? unknownMethodAmount = null,Object? count = null,Object? reversedAmount = null,Object? reversalCount = null,Object? categoryBreakdown = null,Object? writtenOffAmount = null,Object? notice = freezed,Object? salaryExcluded = null,Object? expenseTitle = freezed,}) {
  return _then(CashFlowTotals(
from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime?,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as num,cashAmount: null == cashAmount ? _self.cashAmount : cashAmount // ignore: cast_nullable_to_non_nullable
as num,onlineAmount: null == onlineAmount ? _self.onlineAmount : onlineAmount // ignore: cast_nullable_to_non_nullable
as num,unknownMethodAmount: null == unknownMethodAmount ? _self.unknownMethodAmount : unknownMethodAmount // ignore: cast_nullable_to_non_nullable
as num,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,reversedAmount: null == reversedAmount ? _self.reversedAmount : reversedAmount // ignore: cast_nullable_to_non_nullable
as num,reversalCount: null == reversalCount ? _self.reversalCount : reversalCount // ignore: cast_nullable_to_non_nullable
as int,categoryBreakdown: null == categoryBreakdown ? _self.categoryBreakdown : categoryBreakdown // ignore: cast_nullable_to_non_nullable
as List<CashFlowShare>,writtenOffAmount: null == writtenOffAmount ? _self.writtenOffAmount : writtenOffAmount // ignore: cast_nullable_to_non_nullable
as num,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as String?,salaryExcluded: null == salaryExcluded ? _self.salaryExcluded : salaryExcluded // ignore: cast_nullable_to_non_nullable
as bool,expenseTitle: freezed == expenseTitle ? _self.expenseTitle : expenseTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CashFlowTotals].
extension CashFlowTotalsPatterns on CashFlowTotals {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CashFlowTotals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CashFlowTotals() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CashFlowTotals value)  $default,){
final _that = this;
switch (_that) {
case _CashFlowTotals():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CashFlowTotals value)?  $default,){
final _that = this;
switch (_that) {
case _CashFlowTotals() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? from, @JsonKey(fromJson: parseDate)  DateTime? to,  num totalAmount,  num cashAmount,  num onlineAmount,  num unknownMethodAmount,  int count,  num reversedAmount,  int reversalCount, @JsonKey(readValue: objectList)  List<CashFlowShare> categoryBreakdown,  num writtenOffAmount, @JsonKey(fromJson: nonEmptyString)  String? notice,  bool salaryExcluded, @JsonKey(fromJson: nonEmptyString)  String? expenseTitle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CashFlowTotals() when $default != null:
return $default(_that.from,_that.to,_that.totalAmount,_that.cashAmount,_that.onlineAmount,_that.unknownMethodAmount,_that.count,_that.reversedAmount,_that.reversalCount,_that.categoryBreakdown,_that.writtenOffAmount,_that.notice,_that.salaryExcluded,_that.expenseTitle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? from, @JsonKey(fromJson: parseDate)  DateTime? to,  num totalAmount,  num cashAmount,  num onlineAmount,  num unknownMethodAmount,  int count,  num reversedAmount,  int reversalCount, @JsonKey(readValue: objectList)  List<CashFlowShare> categoryBreakdown,  num writtenOffAmount, @JsonKey(fromJson: nonEmptyString)  String? notice,  bool salaryExcluded, @JsonKey(fromJson: nonEmptyString)  String? expenseTitle)  $default,) {final _that = this;
switch (_that) {
case _CashFlowTotals():
return $default(_that.from,_that.to,_that.totalAmount,_that.cashAmount,_that.onlineAmount,_that.unknownMethodAmount,_that.count,_that.reversedAmount,_that.reversalCount,_that.categoryBreakdown,_that.writtenOffAmount,_that.notice,_that.salaryExcluded,_that.expenseTitle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: parseDate)  DateTime? from, @JsonKey(fromJson: parseDate)  DateTime? to,  num totalAmount,  num cashAmount,  num onlineAmount,  num unknownMethodAmount,  int count,  num reversedAmount,  int reversalCount, @JsonKey(readValue: objectList)  List<CashFlowShare> categoryBreakdown,  num writtenOffAmount, @JsonKey(fromJson: nonEmptyString)  String? notice,  bool salaryExcluded, @JsonKey(fromJson: nonEmptyString)  String? expenseTitle)?  $default,) {final _that = this;
switch (_that) {
case _CashFlowTotals() when $default != null:
return $default(_that.from,_that.to,_that.totalAmount,_that.cashAmount,_that.onlineAmount,_that.unknownMethodAmount,_that.count,_that.reversedAmount,_that.reversalCount,_that.categoryBreakdown,_that.writtenOffAmount,_that.notice,_that.salaryExcluded,_that.expenseTitle);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CashFlowTotals implements CashFlowTotals {
  const _CashFlowTotals({@JsonKey(fromJson: parseDate) this.from, @JsonKey(fromJson: parseDate) this.to, this.totalAmount = 0, this.cashAmount = 0, this.onlineAmount = 0, this.unknownMethodAmount = 0, this.count = 0, this.reversedAmount = 0, this.reversalCount = 0, @JsonKey(readValue: objectList)  List<CashFlowShare> categoryBreakdown = const <CashFlowShare>[], this.writtenOffAmount = 0, @JsonKey(fromJson: nonEmptyString) this.notice, this.salaryExcluded = false, @JsonKey(fromJson: nonEmptyString) this.expenseTitle}): _categoryBreakdown = categoryBreakdown;
  factory _CashFlowTotals.fromJson(Map<String, dynamic> json) => _$CashFlowTotalsFromJson(json);

/// The period the server applied: shown on the filter (`report` only).
@override@JsonKey(fromJson: parseDate) final  DateTime? from;
@override@JsonKey(fromJson: parseDate) final  DateTime? to;
/// Net of cancellations: may be below zero.
@override@JsonKey() final  num totalAmount;
@override@JsonKey() final  num cashAmount;
@override@JsonKey() final  num onlineAmount;
@override@JsonKey() final  num unknownMethodAmount;
@override@JsonKey() final  int count;
/// How much was cancelled, without a sign; already taken off [totalAmount].
@override@JsonKey() final  num reversedAmount;
@override@JsonKey() final  int reversalCount;
 final  List<CashFlowShare> _categoryBreakdown;
@override@JsonKey(readValue: objectList) List<CashFlowShare> get categoryBreakdown {
  if (_categoryBreakdown is EqualUnmodifiableListView) return _categoryBreakdown;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categoryBreakdown);
}

/// Debts forgiven in the period (`daily-report` only): not money, shown apart.
@override@JsonKey() final  num writtenOffAmount;
/// An Admin sees no salaries: the server says so in its own words (`api/salary-visibility.md`).
@override@JsonKey(fromJson: nonEmptyString) final  String? notice;
/// The sums are without the salaries; [expenseTitle] is the name they then go by.
@override@JsonKey() final  bool salaryExcluded;
@override@JsonKey(fromJson: nonEmptyString) final  String? expenseTitle;

/// Create a copy of CashFlowTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashFlowTotalsCopyWith<_CashFlowTotals> get copyWith => __$CashFlowTotalsCopyWithImpl<_CashFlowTotals>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashFlowTotals&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.cashAmount, cashAmount) || other.cashAmount == cashAmount)&&(identical(other.onlineAmount, onlineAmount) || other.onlineAmount == onlineAmount)&&(identical(other.unknownMethodAmount, unknownMethodAmount) || other.unknownMethodAmount == unknownMethodAmount)&&(identical(other.count, count) || other.count == count)&&(identical(other.reversedAmount, reversedAmount) || other.reversedAmount == reversedAmount)&&(identical(other.reversalCount, reversalCount) || other.reversalCount == reversalCount)&&const DeepCollectionEquality().equals(other.categoryBreakdown, _categoryBreakdown)&&(identical(other.writtenOffAmount, writtenOffAmount) || other.writtenOffAmount == writtenOffAmount)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.salaryExcluded, salaryExcluded) || other.salaryExcluded == salaryExcluded)&&(identical(other.expenseTitle, expenseTitle) || other.expenseTitle == expenseTitle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,from,to,totalAmount,cashAmount,onlineAmount,unknownMethodAmount,count,reversedAmount,reversalCount,const DeepCollectionEquality().hash(_categoryBreakdown),writtenOffAmount,notice,salaryExcluded,expenseTitle);
}

@override
String toString() {
    return 'CashFlowTotals(from: $from, to: $to, totalAmount: $totalAmount, cashAmount: $cashAmount, onlineAmount: $onlineAmount, unknownMethodAmount: $unknownMethodAmount, count: $count, reversedAmount: $reversedAmount, reversalCount: $reversalCount, categoryBreakdown: $categoryBreakdown, writtenOffAmount: $writtenOffAmount, notice: $notice, salaryExcluded: $salaryExcluded, expenseTitle: $expenseTitle)';
}


}

/// @nodoc
abstract mixin class _$CashFlowTotalsCopyWith<$Res> implements $CashFlowTotalsCopyWith<$Res> {
  factory _$CashFlowTotalsCopyWith(_CashFlowTotals value, $Res Function(_CashFlowTotals) _then) = __$CashFlowTotalsCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? from,@JsonKey(fromJson: parseDate) DateTime? to, num totalAmount, num cashAmount, num onlineAmount, num unknownMethodAmount, int count, num reversedAmount, int reversalCount,@JsonKey(readValue: objectList) List<CashFlowShare> categoryBreakdown, num writtenOffAmount,@JsonKey(fromJson: nonEmptyString) String? notice, bool salaryExcluded,@JsonKey(fromJson: nonEmptyString) String? expenseTitle
});




}
/// @nodoc
class __$CashFlowTotalsCopyWithImpl<$Res>
    implements _$CashFlowTotalsCopyWith<$Res> {
  __$CashFlowTotalsCopyWithImpl(this._self, this._then);

  final _CashFlowTotals _self;
  final $Res Function(_CashFlowTotals) _then;

/// Create a copy of CashFlowTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? from = freezed,Object? to = freezed,Object? totalAmount = null,Object? cashAmount = null,Object? onlineAmount = null,Object? unknownMethodAmount = null,Object? count = null,Object? reversedAmount = null,Object? reversalCount = null,Object? categoryBreakdown = null,Object? writtenOffAmount = null,Object? notice = freezed,Object? salaryExcluded = null,Object? expenseTitle = freezed,}) {
  return _then(_CashFlowTotals(
from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime?,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as num,cashAmount: null == cashAmount ? _self.cashAmount : cashAmount // ignore: cast_nullable_to_non_nullable
as num,onlineAmount: null == onlineAmount ? _self.onlineAmount : onlineAmount // ignore: cast_nullable_to_non_nullable
as num,unknownMethodAmount: null == unknownMethodAmount ? _self.unknownMethodAmount : unknownMethodAmount // ignore: cast_nullable_to_non_nullable
as num,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,reversedAmount: null == reversedAmount ? _self.reversedAmount : reversedAmount // ignore: cast_nullable_to_non_nullable
as num,reversalCount: null == reversalCount ? _self.reversalCount : reversalCount // ignore: cast_nullable_to_non_nullable
as int,categoryBreakdown: null == categoryBreakdown ? _self._categoryBreakdown : categoryBreakdown // ignore: cast_nullable_to_non_nullable
as List<CashFlowShare>,writtenOffAmount: null == writtenOffAmount ? _self.writtenOffAmount : writtenOffAmount // ignore: cast_nullable_to_non_nullable
as num,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as String?,salaryExcluded: null == salaryExcluded ? _self.salaryExcluded : salaryExcluded // ignore: cast_nullable_to_non_nullable
as bool,expenseTitle: freezed == expenseTitle ? _self.expenseTitle : expenseTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CashFlowShare {

@JsonKey(defaultValue: '') String get categoryName; num get amount; int get count;
/// Create a copy of CashFlowShare
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashFlowShareCopyWith<CashFlowShare> get copyWith => _$CashFlowShareCopyWithImpl<CashFlowShare>(this as CashFlowShare, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CashFlowShare;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashFlowShare&&(identical(other.categoryName, _this.categoryName) || other.categoryName == _this.categoryName)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.count, _this.count) || other.count == _this.count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CashFlowShare;
  return Object.hash(runtimeType,_this.categoryName,_this.amount,_this.count);
}

@override
String toString() {
  final _this = this as CashFlowShare;
  return 'CashFlowShare(categoryName: ${_this.categoryName}, amount: ${_this.amount}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $CashFlowShareCopyWith<$Res>  {
  factory $CashFlowShareCopyWith(CashFlowShare value, $Res Function(CashFlowShare) _then) = _$CashFlowShareCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: '') String categoryName, num amount, int count
});




}
/// @nodoc
class _$CashFlowShareCopyWithImpl<$Res>
    implements $CashFlowShareCopyWith<$Res> {
  _$CashFlowShareCopyWithImpl(this._self, this._then);

  final CashFlowShare _self;
  final $Res Function(CashFlowShare) _then;

/// Create a copy of CashFlowShare
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? categoryName = null,Object? amount = null,Object? count = null,}) {
  return _then(CashFlowShare(
categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CashFlowShare].
extension CashFlowSharePatterns on CashFlowShare {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CashFlowShare value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CashFlowShare() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CashFlowShare value)  $default,){
final _that = this;
switch (_that) {
case _CashFlowShare():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CashFlowShare value)?  $default,){
final _that = this;
switch (_that) {
case _CashFlowShare() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String categoryName,  num amount,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CashFlowShare() when $default != null:
return $default(_that.categoryName,_that.amount,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String categoryName,  num amount,  int count)  $default,) {final _that = this;
switch (_that) {
case _CashFlowShare():
return $default(_that.categoryName,_that.amount,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: '')  String categoryName,  num amount,  int count)?  $default,) {final _that = this;
switch (_that) {
case _CashFlowShare() when $default != null:
return $default(_that.categoryName,_that.amount,_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CashFlowShare implements CashFlowShare {
  const _CashFlowShare({@JsonKey(defaultValue: '') required this.categoryName, this.amount = 0, this.count = 0});
  factory _CashFlowShare.fromJson(Map<String, dynamic> json) => _$CashFlowShareFromJson(json);

@override@JsonKey(defaultValue: '') final  String categoryName;
@override@JsonKey() final  num amount;
@override@JsonKey() final  int count;

/// Create a copy of CashFlowShare
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashFlowShareCopyWith<_CashFlowShare> get copyWith => __$CashFlowShareCopyWithImpl<_CashFlowShare>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashFlowShare&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,categoryName,amount,count);
}

@override
String toString() {
    return 'CashFlowShare(categoryName: $categoryName, amount: $amount, count: $count)';
}


}

/// @nodoc
abstract mixin class _$CashFlowShareCopyWith<$Res> implements $CashFlowShareCopyWith<$Res> {
  factory _$CashFlowShareCopyWith(_CashFlowShare value, $Res Function(_CashFlowShare) _then) = __$CashFlowShareCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: '') String categoryName, num amount, int count
});




}
/// @nodoc
class __$CashFlowShareCopyWithImpl<$Res>
    implements _$CashFlowShareCopyWith<$Res> {
  __$CashFlowShareCopyWithImpl(this._self, this._then);

  final _CashFlowShare _self;
  final $Res Function(_CashFlowShare) _then;

/// Create a copy of CashFlowShare
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? categoryName = null,Object? amount = null,Object? count = null,}) {
  return _then(_CashFlowShare(
categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

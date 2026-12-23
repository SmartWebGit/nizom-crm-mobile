// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_line.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollLine {

@JsonKey(fromJson: _kind) PayrollComponentKind get kind;/// What a correction is sent with, exactly as it came. `null` from an older server: such a line
/// cannot be corrected.
@JsonKey(fromJson: nonEmptyString) String? get key;@JsonKey(fromJson: nonEmptyString) String? get groupName;@JsonKey(fromJson: parseDay) DateTime? get periodFrom;@JsonKey(fromJson: parseDay) DateTime? get periodTo;/// Days, hours or held lessons.
 num? get quantity;/// "Out of how many": the month's days or all the group's lessons.
 num? get base;/// Somoni, or a percent when [kind] is a share.
 num? get rate;/// The students' payments the percent is taken of.
 num? get baseAmount;/// The salary was counted by the days worked, not in full.
 bool get fixedByWorkedDays;/// The final sum: with the correction when there is one. Below zero for a late refund of a
/// payment already counted (`salary.md` §8.2).
 num get amount;/// What the server counts now.
 num? get calculatedAmount; bool get isCorrected;/// The correction itself, an adjustment of the type "line correction".
 int? get correctionId;@JsonKey(fromJson: nonEmptyString) String? get correctionReason;/// What was counted when the correction was saved.
 num? get calculatedAmountAtCorrection;/// The calculation moved on after the correction; the hand-made sum still stands.
 bool get calculationChanged;/// The calculation has no such line any more: only the correction holds it.
 bool get missingFromCalculation; int? get sourceMonth; int? get sourceYear;
/// Create a copy of PayrollLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollLineCopyWith<PayrollLine> get copyWith => _$PayrollLineCopyWithImpl<PayrollLine>(this as PayrollLine, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollLine&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.periodFrom, _this.periodFrom) || other.periodFrom == _this.periodFrom)&&(identical(other.periodTo, _this.periodTo) || other.periodTo == _this.periodTo)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.base, _this.base) || other.base == _this.base)&&(identical(other.rate, _this.rate) || other.rate == _this.rate)&&(identical(other.baseAmount, _this.baseAmount) || other.baseAmount == _this.baseAmount)&&(identical(other.fixedByWorkedDays, _this.fixedByWorkedDays) || other.fixedByWorkedDays == _this.fixedByWorkedDays)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.calculatedAmount, _this.calculatedAmount) || other.calculatedAmount == _this.calculatedAmount)&&(identical(other.isCorrected, _this.isCorrected) || other.isCorrected == _this.isCorrected)&&(identical(other.correctionId, _this.correctionId) || other.correctionId == _this.correctionId)&&(identical(other.correctionReason, _this.correctionReason) || other.correctionReason == _this.correctionReason)&&(identical(other.calculatedAmountAtCorrection, _this.calculatedAmountAtCorrection) || other.calculatedAmountAtCorrection == _this.calculatedAmountAtCorrection)&&(identical(other.calculationChanged, _this.calculationChanged) || other.calculationChanged == _this.calculationChanged)&&(identical(other.missingFromCalculation, _this.missingFromCalculation) || other.missingFromCalculation == _this.missingFromCalculation)&&(identical(other.sourceMonth, _this.sourceMonth) || other.sourceMonth == _this.sourceMonth)&&(identical(other.sourceYear, _this.sourceYear) || other.sourceYear == _this.sourceYear));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollLine;
  return Object.hashAll([runtimeType,_this.kind,_this.key,_this.groupName,_this.periodFrom,_this.periodTo,_this.quantity,_this.base,_this.rate,_this.baseAmount,_this.fixedByWorkedDays,_this.amount,_this.calculatedAmount,_this.isCorrected,_this.correctionId,_this.correctionReason,_this.calculatedAmountAtCorrection,_this.calculationChanged,_this.missingFromCalculation,_this.sourceMonth,_this.sourceYear]);
}

@override
String toString() {
  final _this = this as PayrollLine;
  return 'PayrollLine(kind: ${_this.kind}, key: ${_this.key}, groupName: ${_this.groupName}, periodFrom: ${_this.periodFrom}, periodTo: ${_this.periodTo}, quantity: ${_this.quantity}, base: ${_this.base}, rate: ${_this.rate}, baseAmount: ${_this.baseAmount}, fixedByWorkedDays: ${_this.fixedByWorkedDays}, amount: ${_this.amount}, calculatedAmount: ${_this.calculatedAmount}, isCorrected: ${_this.isCorrected}, correctionId: ${_this.correctionId}, correctionReason: ${_this.correctionReason}, calculatedAmountAtCorrection: ${_this.calculatedAmountAtCorrection}, calculationChanged: ${_this.calculationChanged}, missingFromCalculation: ${_this.missingFromCalculation}, sourceMonth: ${_this.sourceMonth}, sourceYear: ${_this.sourceYear})';
}


}

/// @nodoc
abstract mixin class $PayrollLineCopyWith<$Res>  {
  factory $PayrollLineCopyWith(PayrollLine value, $Res Function(PayrollLine) _then) = _$PayrollLineCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _kind) PayrollComponentKind kind,@JsonKey(fromJson: nonEmptyString) String? key,@JsonKey(fromJson: nonEmptyString) String? groupName,@JsonKey(fromJson: parseDay) DateTime? periodFrom,@JsonKey(fromJson: parseDay) DateTime? periodTo, num? quantity, num? base, num? rate, num? baseAmount, bool fixedByWorkedDays, num amount, num? calculatedAmount, bool isCorrected, int? correctionId,@JsonKey(fromJson: nonEmptyString) String? correctionReason, num? calculatedAmountAtCorrection, bool calculationChanged, bool missingFromCalculation, int? sourceMonth, int? sourceYear
});




}
/// @nodoc
class _$PayrollLineCopyWithImpl<$Res>
    implements $PayrollLineCopyWith<$Res> {
  _$PayrollLineCopyWithImpl(this._self, this._then);

  final PayrollLine _self;
  final $Res Function(PayrollLine) _then;

/// Create a copy of PayrollLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? key = freezed,Object? groupName = freezed,Object? periodFrom = freezed,Object? periodTo = freezed,Object? quantity = freezed,Object? base = freezed,Object? rate = freezed,Object? baseAmount = freezed,Object? fixedByWorkedDays = null,Object? amount = null,Object? calculatedAmount = freezed,Object? isCorrected = null,Object? correctionId = freezed,Object? correctionReason = freezed,Object? calculatedAmountAtCorrection = freezed,Object? calculationChanged = null,Object? missingFromCalculation = null,Object? sourceMonth = freezed,Object? sourceYear = freezed,}) {
  return _then(PayrollLine(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PayrollComponentKind,key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,groupName: freezed == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String?,periodFrom: freezed == periodFrom ? _self.periodFrom : periodFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,periodTo: freezed == periodTo ? _self.periodTo : periodTo // ignore: cast_nullable_to_non_nullable
as DateTime?,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num?,base: freezed == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as num?,rate: freezed == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as num?,baseAmount: freezed == baseAmount ? _self.baseAmount : baseAmount // ignore: cast_nullable_to_non_nullable
as num?,fixedByWorkedDays: null == fixedByWorkedDays ? _self.fixedByWorkedDays : fixedByWorkedDays // ignore: cast_nullable_to_non_nullable
as bool,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,calculatedAmount: freezed == calculatedAmount ? _self.calculatedAmount : calculatedAmount // ignore: cast_nullable_to_non_nullable
as num?,isCorrected: null == isCorrected ? _self.isCorrected : isCorrected // ignore: cast_nullable_to_non_nullable
as bool,correctionId: freezed == correctionId ? _self.correctionId : correctionId // ignore: cast_nullable_to_non_nullable
as int?,correctionReason: freezed == correctionReason ? _self.correctionReason : correctionReason // ignore: cast_nullable_to_non_nullable
as String?,calculatedAmountAtCorrection: freezed == calculatedAmountAtCorrection ? _self.calculatedAmountAtCorrection : calculatedAmountAtCorrection // ignore: cast_nullable_to_non_nullable
as num?,calculationChanged: null == calculationChanged ? _self.calculationChanged : calculationChanged // ignore: cast_nullable_to_non_nullable
as bool,missingFromCalculation: null == missingFromCalculation ? _self.missingFromCalculation : missingFromCalculation // ignore: cast_nullable_to_non_nullable
as bool,sourceMonth: freezed == sourceMonth ? _self.sourceMonth : sourceMonth // ignore: cast_nullable_to_non_nullable
as int?,sourceYear: freezed == sourceYear ? _self.sourceYear : sourceYear // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollLine].
extension PayrollLinePatterns on PayrollLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollLine value)  $default,){
final _that = this;
switch (_that) {
case _PayrollLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollLine value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _kind)  PayrollComponentKind kind, @JsonKey(fromJson: nonEmptyString)  String? key, @JsonKey(fromJson: nonEmptyString)  String? groupName, @JsonKey(fromJson: parseDay)  DateTime? periodFrom, @JsonKey(fromJson: parseDay)  DateTime? periodTo,  num? quantity,  num? base,  num? rate,  num? baseAmount,  bool fixedByWorkedDays,  num amount,  num? calculatedAmount,  bool isCorrected,  int? correctionId, @JsonKey(fromJson: nonEmptyString)  String? correctionReason,  num? calculatedAmountAtCorrection,  bool calculationChanged,  bool missingFromCalculation,  int? sourceMonth,  int? sourceYear)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollLine() when $default != null:
return $default(_that.kind,_that.key,_that.groupName,_that.periodFrom,_that.periodTo,_that.quantity,_that.base,_that.rate,_that.baseAmount,_that.fixedByWorkedDays,_that.amount,_that.calculatedAmount,_that.isCorrected,_that.correctionId,_that.correctionReason,_that.calculatedAmountAtCorrection,_that.calculationChanged,_that.missingFromCalculation,_that.sourceMonth,_that.sourceYear);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _kind)  PayrollComponentKind kind, @JsonKey(fromJson: nonEmptyString)  String? key, @JsonKey(fromJson: nonEmptyString)  String? groupName, @JsonKey(fromJson: parseDay)  DateTime? periodFrom, @JsonKey(fromJson: parseDay)  DateTime? periodTo,  num? quantity,  num? base,  num? rate,  num? baseAmount,  bool fixedByWorkedDays,  num amount,  num? calculatedAmount,  bool isCorrected,  int? correctionId, @JsonKey(fromJson: nonEmptyString)  String? correctionReason,  num? calculatedAmountAtCorrection,  bool calculationChanged,  bool missingFromCalculation,  int? sourceMonth,  int? sourceYear)  $default,) {final _that = this;
switch (_that) {
case _PayrollLine():
return $default(_that.kind,_that.key,_that.groupName,_that.periodFrom,_that.periodTo,_that.quantity,_that.base,_that.rate,_that.baseAmount,_that.fixedByWorkedDays,_that.amount,_that.calculatedAmount,_that.isCorrected,_that.correctionId,_that.correctionReason,_that.calculatedAmountAtCorrection,_that.calculationChanged,_that.missingFromCalculation,_that.sourceMonth,_that.sourceYear);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _kind)  PayrollComponentKind kind, @JsonKey(fromJson: nonEmptyString)  String? key, @JsonKey(fromJson: nonEmptyString)  String? groupName, @JsonKey(fromJson: parseDay)  DateTime? periodFrom, @JsonKey(fromJson: parseDay)  DateTime? periodTo,  num? quantity,  num? base,  num? rate,  num? baseAmount,  bool fixedByWorkedDays,  num amount,  num? calculatedAmount,  bool isCorrected,  int? correctionId, @JsonKey(fromJson: nonEmptyString)  String? correctionReason,  num? calculatedAmountAtCorrection,  bool calculationChanged,  bool missingFromCalculation,  int? sourceMonth,  int? sourceYear)?  $default,) {final _that = this;
switch (_that) {
case _PayrollLine() when $default != null:
return $default(_that.kind,_that.key,_that.groupName,_that.periodFrom,_that.periodTo,_that.quantity,_that.base,_that.rate,_that.baseAmount,_that.fixedByWorkedDays,_that.amount,_that.calculatedAmount,_that.isCorrected,_that.correctionId,_that.correctionReason,_that.calculatedAmountAtCorrection,_that.calculationChanged,_that.missingFromCalculation,_that.sourceMonth,_that.sourceYear);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollLine extends PayrollLine {
  const _PayrollLine({@JsonKey(fromJson: _kind) required this.kind, @JsonKey(fromJson: nonEmptyString) this.key, @JsonKey(fromJson: nonEmptyString) this.groupName, @JsonKey(fromJson: parseDay) this.periodFrom, @JsonKey(fromJson: parseDay) this.periodTo, this.quantity, this.base, this.rate, this.baseAmount, this.fixedByWorkedDays = false, this.amount = 0, this.calculatedAmount, this.isCorrected = false, this.correctionId, @JsonKey(fromJson: nonEmptyString) this.correctionReason, this.calculatedAmountAtCorrection, this.calculationChanged = false, this.missingFromCalculation = false, this.sourceMonth, this.sourceYear}): super._();
  factory _PayrollLine.fromJson(Map<String, dynamic> json) => _$PayrollLineFromJson(json);

@override@JsonKey(fromJson: _kind) final  PayrollComponentKind kind;
/// What a correction is sent with, exactly as it came. `null` from an older server: such a line
/// cannot be corrected.
@override@JsonKey(fromJson: nonEmptyString) final  String? key;
@override@JsonKey(fromJson: nonEmptyString) final  String? groupName;
@override@JsonKey(fromJson: parseDay) final  DateTime? periodFrom;
@override@JsonKey(fromJson: parseDay) final  DateTime? periodTo;
/// Days, hours or held lessons.
@override final  num? quantity;
/// "Out of how many": the month's days or all the group's lessons.
@override final  num? base;
/// Somoni, or a percent when [kind] is a share.
@override final  num? rate;
/// The students' payments the percent is taken of.
@override final  num? baseAmount;
/// The salary was counted by the days worked, not in full.
@override@JsonKey() final  bool fixedByWorkedDays;
/// The final sum: with the correction when there is one. Below zero for a late refund of a
/// payment already counted (`salary.md` §8.2).
@override@JsonKey() final  num amount;
/// What the server counts now.
@override final  num? calculatedAmount;
@override@JsonKey() final  bool isCorrected;
/// The correction itself, an adjustment of the type "line correction".
@override final  int? correctionId;
@override@JsonKey(fromJson: nonEmptyString) final  String? correctionReason;
/// What was counted when the correction was saved.
@override final  num? calculatedAmountAtCorrection;
/// The calculation moved on after the correction; the hand-made sum still stands.
@override@JsonKey() final  bool calculationChanged;
/// The calculation has no such line any more: only the correction holds it.
@override@JsonKey() final  bool missingFromCalculation;
@override final  int? sourceMonth;
@override final  int? sourceYear;

/// Create a copy of PayrollLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollLineCopyWith<_PayrollLine> get copyWith => __$PayrollLineCopyWithImpl<_PayrollLine>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollLine&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.key, key) || other.key == key)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.periodFrom, periodFrom) || other.periodFrom == periodFrom)&&(identical(other.periodTo, periodTo) || other.periodTo == periodTo)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.base, base) || other.base == base)&&(identical(other.rate, rate) || other.rate == rate)&&(identical(other.baseAmount, baseAmount) || other.baseAmount == baseAmount)&&(identical(other.fixedByWorkedDays, fixedByWorkedDays) || other.fixedByWorkedDays == fixedByWorkedDays)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.calculatedAmount, calculatedAmount) || other.calculatedAmount == calculatedAmount)&&(identical(other.isCorrected, isCorrected) || other.isCorrected == isCorrected)&&(identical(other.correctionId, correctionId) || other.correctionId == correctionId)&&(identical(other.correctionReason, correctionReason) || other.correctionReason == correctionReason)&&(identical(other.calculatedAmountAtCorrection, calculatedAmountAtCorrection) || other.calculatedAmountAtCorrection == calculatedAmountAtCorrection)&&(identical(other.calculationChanged, calculationChanged) || other.calculationChanged == calculationChanged)&&(identical(other.missingFromCalculation, missingFromCalculation) || other.missingFromCalculation == missingFromCalculation)&&(identical(other.sourceMonth, sourceMonth) || other.sourceMonth == sourceMonth)&&(identical(other.sourceYear, sourceYear) || other.sourceYear == sourceYear));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,kind,key,groupName,periodFrom,periodTo,quantity,base,rate,baseAmount,fixedByWorkedDays,amount,calculatedAmount,isCorrected,correctionId,correctionReason,calculatedAmountAtCorrection,calculationChanged,missingFromCalculation,sourceMonth,sourceYear]);
}

@override
String toString() {
    return 'PayrollLine(kind: $kind, key: $key, groupName: $groupName, periodFrom: $periodFrom, periodTo: $periodTo, quantity: $quantity, base: $base, rate: $rate, baseAmount: $baseAmount, fixedByWorkedDays: $fixedByWorkedDays, amount: $amount, calculatedAmount: $calculatedAmount, isCorrected: $isCorrected, correctionId: $correctionId, correctionReason: $correctionReason, calculatedAmountAtCorrection: $calculatedAmountAtCorrection, calculationChanged: $calculationChanged, missingFromCalculation: $missingFromCalculation, sourceMonth: $sourceMonth, sourceYear: $sourceYear)';
}


}

/// @nodoc
abstract mixin class _$PayrollLineCopyWith<$Res> implements $PayrollLineCopyWith<$Res> {
  factory _$PayrollLineCopyWith(_PayrollLine value, $Res Function(_PayrollLine) _then) = __$PayrollLineCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _kind) PayrollComponentKind kind,@JsonKey(fromJson: nonEmptyString) String? key,@JsonKey(fromJson: nonEmptyString) String? groupName,@JsonKey(fromJson: parseDay) DateTime? periodFrom,@JsonKey(fromJson: parseDay) DateTime? periodTo, num? quantity, num? base, num? rate, num? baseAmount, bool fixedByWorkedDays, num amount, num? calculatedAmount, bool isCorrected, int? correctionId,@JsonKey(fromJson: nonEmptyString) String? correctionReason, num? calculatedAmountAtCorrection, bool calculationChanged, bool missingFromCalculation, int? sourceMonth, int? sourceYear
});




}
/// @nodoc
class __$PayrollLineCopyWithImpl<$Res>
    implements _$PayrollLineCopyWith<$Res> {
  __$PayrollLineCopyWithImpl(this._self, this._then);

  final _PayrollLine _self;
  final $Res Function(_PayrollLine) _then;

/// Create a copy of PayrollLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? key = freezed,Object? groupName = freezed,Object? periodFrom = freezed,Object? periodTo = freezed,Object? quantity = freezed,Object? base = freezed,Object? rate = freezed,Object? baseAmount = freezed,Object? fixedByWorkedDays = null,Object? amount = null,Object? calculatedAmount = freezed,Object? isCorrected = null,Object? correctionId = freezed,Object? correctionReason = freezed,Object? calculatedAmountAtCorrection = freezed,Object? calculationChanged = null,Object? missingFromCalculation = null,Object? sourceMonth = freezed,Object? sourceYear = freezed,}) {
  return _then(_PayrollLine(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PayrollComponentKind,key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,groupName: freezed == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String?,periodFrom: freezed == periodFrom ? _self.periodFrom : periodFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,periodTo: freezed == periodTo ? _self.periodTo : periodTo // ignore: cast_nullable_to_non_nullable
as DateTime?,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num?,base: freezed == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as num?,rate: freezed == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as num?,baseAmount: freezed == baseAmount ? _self.baseAmount : baseAmount // ignore: cast_nullable_to_non_nullable
as num?,fixedByWorkedDays: null == fixedByWorkedDays ? _self.fixedByWorkedDays : fixedByWorkedDays // ignore: cast_nullable_to_non_nullable
as bool,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,calculatedAmount: freezed == calculatedAmount ? _self.calculatedAmount : calculatedAmount // ignore: cast_nullable_to_non_nullable
as num?,isCorrected: null == isCorrected ? _self.isCorrected : isCorrected // ignore: cast_nullable_to_non_nullable
as bool,correctionId: freezed == correctionId ? _self.correctionId : correctionId // ignore: cast_nullable_to_non_nullable
as int?,correctionReason: freezed == correctionReason ? _self.correctionReason : correctionReason // ignore: cast_nullable_to_non_nullable
as String?,calculatedAmountAtCorrection: freezed == calculatedAmountAtCorrection ? _self.calculatedAmountAtCorrection : calculatedAmountAtCorrection // ignore: cast_nullable_to_non_nullable
as num?,calculationChanged: null == calculationChanged ? _self.calculationChanged : calculationChanged // ignore: cast_nullable_to_non_nullable
as bool,missingFromCalculation: null == missingFromCalculation ? _self.missingFromCalculation : missingFromCalculation // ignore: cast_nullable_to_non_nullable
as bool,sourceMonth: freezed == sourceMonth ? _self.sourceMonth : sourceMonth // ignore: cast_nullable_to_non_nullable
as int?,sourceYear: freezed == sourceYear ? _self.sourceYear : sourceYear // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on

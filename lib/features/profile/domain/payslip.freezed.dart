// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payslip.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayslipLine {

@JsonKey(fromJson: trimmedString) String get title;@JsonKey(defaultValue: 0) num get amount;/// "20% от 2000".
@JsonKey(fromJson: nonEmptyString) String? get details;/// The reason or a correction ("исправлено (посчитано 400): …").
@JsonKey(fromJson: nonEmptyString) String? get note;
/// Create a copy of PayslipLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayslipLineCopyWith<PayslipLine> get copyWith => _$PayslipLineCopyWithImpl<PayslipLine>(this as PayslipLine, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayslipLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayslipLine&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayslipLine;
  return Object.hash(runtimeType,_this.title,_this.amount,_this.details,_this.note);
}

@override
String toString() {
  final _this = this as PayslipLine;
  return 'PayslipLine(title: ${_this.title}, amount: ${_this.amount}, details: ${_this.details}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $PayslipLineCopyWith<$Res>  {
  factory $PayslipLineCopyWith(PayslipLine value, $Res Function(PayslipLine) _then) = _$PayslipLineCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: trimmedString) String title,@JsonKey(defaultValue: 0) num amount,@JsonKey(fromJson: nonEmptyString) String? details,@JsonKey(fromJson: nonEmptyString) String? note
});




}
/// @nodoc
class _$PayslipLineCopyWithImpl<$Res>
    implements $PayslipLineCopyWith<$Res> {
  _$PayslipLineCopyWithImpl(this._self, this._then);

  final PayslipLine _self;
  final $Res Function(PayslipLine) _then;

/// Create a copy of PayslipLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? amount = null,Object? details = freezed,Object? note = freezed,}) {
  return _then(PayslipLine(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PayslipLine].
extension PayslipLinePatterns on PayslipLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayslipLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayslipLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayslipLine value)  $default,){
final _that = this;
switch (_that) {
case _PayslipLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayslipLine value)?  $default,){
final _that = this;
switch (_that) {
case _PayslipLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: trimmedString)  String title, @JsonKey(defaultValue: 0)  num amount, @JsonKey(fromJson: nonEmptyString)  String? details, @JsonKey(fromJson: nonEmptyString)  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayslipLine() when $default != null:
return $default(_that.title,_that.amount,_that.details,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: trimmedString)  String title, @JsonKey(defaultValue: 0)  num amount, @JsonKey(fromJson: nonEmptyString)  String? details, @JsonKey(fromJson: nonEmptyString)  String? note)  $default,) {final _that = this;
switch (_that) {
case _PayslipLine():
return $default(_that.title,_that.amount,_that.details,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: trimmedString)  String title, @JsonKey(defaultValue: 0)  num amount, @JsonKey(fromJson: nonEmptyString)  String? details, @JsonKey(fromJson: nonEmptyString)  String? note)?  $default,) {final _that = this;
switch (_that) {
case _PayslipLine() when $default != null:
return $default(_that.title,_that.amount,_that.details,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayslipLine implements PayslipLine {
  const _PayslipLine({@JsonKey(fromJson: trimmedString) required this.title, @JsonKey(defaultValue: 0) required this.amount, @JsonKey(fromJson: nonEmptyString) this.details, @JsonKey(fromJson: nonEmptyString) this.note});
  factory _PayslipLine.fromJson(Map<String, dynamic> json) => _$PayslipLineFromJson(json);

@override@JsonKey(fromJson: trimmedString) final  String title;
@override@JsonKey(defaultValue: 0) final  num amount;
/// "20% от 2000".
@override@JsonKey(fromJson: nonEmptyString) final  String? details;
/// The reason or a correction ("исправлено (посчитано 400): …").
@override@JsonKey(fromJson: nonEmptyString) final  String? note;

/// Create a copy of PayslipLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayslipLineCopyWith<_PayslipLine> get copyWith => __$PayslipLineCopyWithImpl<_PayslipLine>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayslipLine&&(identical(other.title, title) || other.title == title)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.details, details) || other.details == details)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,amount,details,note);
}

@override
String toString() {
    return 'PayslipLine(title: $title, amount: $amount, details: $details, note: $note)';
}


}

/// @nodoc
abstract mixin class _$PayslipLineCopyWith<$Res> implements $PayslipLineCopyWith<$Res> {
  factory _$PayslipLineCopyWith(_PayslipLine value, $Res Function(_PayslipLine) _then) = __$PayslipLineCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: trimmedString) String title,@JsonKey(defaultValue: 0) num amount,@JsonKey(fromJson: nonEmptyString) String? details,@JsonKey(fromJson: nonEmptyString) String? note
});




}
/// @nodoc
class __$PayslipLineCopyWithImpl<$Res>
    implements _$PayslipLineCopyWith<$Res> {
  __$PayslipLineCopyWithImpl(this._self, this._then);

  final _PayslipLine _self;
  final $Res Function(_PayslipLine) _then;

/// Create a copy of PayslipLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? amount = null,Object? details = freezed,Object? note = freezed,}) {
  return _then(_PayslipLine(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Payslip {

@JsonKey(defaultValue: 0) int get recordId;@JsonKey(defaultValue: 1) int get month;@JsonKey(defaultValue: 2026) int get year;/// Only approved or paid months have a payslip (see `PayrollStatusLabel`).
@JsonKey(fromJson: PayrollStatus.fromValue) PayrollStatus get status;/// `false`: the sums are not final yet — the PDF says "Draft".
@JsonKey(defaultValue: false) bool get isFinal;@JsonKey(readValue: objectList, defaultValue: <PayslipLine>[]) List<PayslipLine> get accruals;@JsonKey(defaultValue: 0) num get accrualsTotal;@JsonKey(readValue: objectList, defaultValue: <PayslipLine>[]) List<PayslipLine> get deductions;@JsonKey(defaultValue: 0) num get deductionsTotal;@JsonKey(defaultValue: 0) num get netAmount;/// [netAmount] in whole somoni; `null` from an older server.
 num? get roundedNetAmount;@JsonKey(fromJson: nonEmptyString) String? get fullName;@JsonKey(fromJson: nonEmptyString) String? get centerName;@JsonKey(fromJson: parseDate) DateTime? get approvedDate;@JsonKey(fromJson: parseDate) DateTime? get paidDate;/// 0: no work schedule, the timesheet line is not shown.
 int get plannedWorkDays; int get workedDays;
/// Create a copy of Payslip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayslipCopyWith<Payslip> get copyWith => _$PayslipCopyWithImpl<Payslip>(this as Payslip, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Payslip;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Payslip&&(identical(other.recordId, _this.recordId) || other.recordId == _this.recordId)&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isFinal, _this.isFinal) || other.isFinal == _this.isFinal)&&const DeepCollectionEquality().equals(other.accruals, _this.accruals)&&(identical(other.accrualsTotal, _this.accrualsTotal) || other.accrualsTotal == _this.accrualsTotal)&&const DeepCollectionEquality().equals(other.deductions, _this.deductions)&&(identical(other.deductionsTotal, _this.deductionsTotal) || other.deductionsTotal == _this.deductionsTotal)&&(identical(other.netAmount, _this.netAmount) || other.netAmount == _this.netAmount)&&(identical(other.roundedNetAmount, _this.roundedNetAmount) || other.roundedNetAmount == _this.roundedNetAmount)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.centerName, _this.centerName) || other.centerName == _this.centerName)&&(identical(other.approvedDate, _this.approvedDate) || other.approvedDate == _this.approvedDate)&&(identical(other.paidDate, _this.paidDate) || other.paidDate == _this.paidDate)&&(identical(other.plannedWorkDays, _this.plannedWorkDays) || other.plannedWorkDays == _this.plannedWorkDays)&&(identical(other.workedDays, _this.workedDays) || other.workedDays == _this.workedDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Payslip;
  return Object.hash(runtimeType,_this.recordId,_this.month,_this.year,_this.status,_this.isFinal,const DeepCollectionEquality().hash(_this.accruals),_this.accrualsTotal,const DeepCollectionEquality().hash(_this.deductions),_this.deductionsTotal,_this.netAmount,_this.roundedNetAmount,_this.fullName,_this.centerName,_this.approvedDate,_this.paidDate,_this.plannedWorkDays,_this.workedDays);
}

@override
String toString() {
  final _this = this as Payslip;
  return 'Payslip(recordId: ${_this.recordId}, month: ${_this.month}, year: ${_this.year}, status: ${_this.status}, isFinal: ${_this.isFinal}, accruals: ${_this.accruals}, accrualsTotal: ${_this.accrualsTotal}, deductions: ${_this.deductions}, deductionsTotal: ${_this.deductionsTotal}, netAmount: ${_this.netAmount}, roundedNetAmount: ${_this.roundedNetAmount}, fullName: ${_this.fullName}, centerName: ${_this.centerName}, approvedDate: ${_this.approvedDate}, paidDate: ${_this.paidDate}, plannedWorkDays: ${_this.plannedWorkDays}, workedDays: ${_this.workedDays})';
}


}

/// @nodoc
abstract mixin class $PayslipCopyWith<$Res>  {
  factory $PayslipCopyWith(Payslip value, $Res Function(Payslip) _then) = _$PayslipCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int recordId,@JsonKey(defaultValue: 1) int month,@JsonKey(defaultValue: 2026) int year,@JsonKey(fromJson: PayrollStatus.fromValue) PayrollStatus status,@JsonKey(defaultValue: false) bool isFinal,@JsonKey(readValue: objectList, defaultValue: <PayslipLine>[]) List<PayslipLine> accruals,@JsonKey(defaultValue: 0) num accrualsTotal,@JsonKey(readValue: objectList, defaultValue: <PayslipLine>[]) List<PayslipLine> deductions,@JsonKey(defaultValue: 0) num deductionsTotal,@JsonKey(defaultValue: 0) num netAmount, num? roundedNetAmount,@JsonKey(fromJson: nonEmptyString) String? fullName,@JsonKey(fromJson: nonEmptyString) String? centerName,@JsonKey(fromJson: parseDate) DateTime? approvedDate,@JsonKey(fromJson: parseDate) DateTime? paidDate, int plannedWorkDays, int workedDays
});




}
/// @nodoc
class _$PayslipCopyWithImpl<$Res>
    implements $PayslipCopyWith<$Res> {
  _$PayslipCopyWithImpl(this._self, this._then);

  final Payslip _self;
  final $Res Function(Payslip) _then;

/// Create a copy of Payslip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? recordId = null,Object? month = null,Object? year = null,Object? status = null,Object? isFinal = null,Object? accruals = null,Object? accrualsTotal = null,Object? deductions = null,Object? deductionsTotal = null,Object? netAmount = null,Object? roundedNetAmount = freezed,Object? fullName = freezed,Object? centerName = freezed,Object? approvedDate = freezed,Object? paidDate = freezed,Object? plannedWorkDays = null,Object? workedDays = null,}) {
  return _then(Payslip(
recordId: null == recordId ? _self.recordId : recordId // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PayrollStatus,isFinal: null == isFinal ? _self.isFinal : isFinal // ignore: cast_nullable_to_non_nullable
as bool,accruals: null == accruals ? _self.accruals : accruals // ignore: cast_nullable_to_non_nullable
as List<PayslipLine>,accrualsTotal: null == accrualsTotal ? _self.accrualsTotal : accrualsTotal // ignore: cast_nullable_to_non_nullable
as num,deductions: null == deductions ? _self.deductions : deductions // ignore: cast_nullable_to_non_nullable
as List<PayslipLine>,deductionsTotal: null == deductionsTotal ? _self.deductionsTotal : deductionsTotal // ignore: cast_nullable_to_non_nullable
as num,netAmount: null == netAmount ? _self.netAmount : netAmount // ignore: cast_nullable_to_non_nullable
as num,roundedNetAmount: freezed == roundedNetAmount ? _self.roundedNetAmount : roundedNetAmount // ignore: cast_nullable_to_non_nullable
as num?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,approvedDate: freezed == approvedDate ? _self.approvedDate : approvedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,paidDate: freezed == paidDate ? _self.paidDate : paidDate // ignore: cast_nullable_to_non_nullable
as DateTime?,plannedWorkDays: null == plannedWorkDays ? _self.plannedWorkDays : plannedWorkDays // ignore: cast_nullable_to_non_nullable
as int,workedDays: null == workedDays ? _self.workedDays : workedDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Payslip].
extension PayslipPatterns on Payslip {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Payslip value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Payslip() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Payslip value)  $default,){
final _that = this;
switch (_that) {
case _Payslip():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Payslip value)?  $default,){
final _that = this;
switch (_that) {
case _Payslip() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int recordId, @JsonKey(defaultValue: 1)  int month, @JsonKey(defaultValue: 2026)  int year, @JsonKey(fromJson: PayrollStatus.fromValue)  PayrollStatus status, @JsonKey(defaultValue: false)  bool isFinal, @JsonKey(readValue: objectList, defaultValue: <PayslipLine>[])  List<PayslipLine> accruals, @JsonKey(defaultValue: 0)  num accrualsTotal, @JsonKey(readValue: objectList, defaultValue: <PayslipLine>[])  List<PayslipLine> deductions, @JsonKey(defaultValue: 0)  num deductionsTotal, @JsonKey(defaultValue: 0)  num netAmount,  num? roundedNetAmount, @JsonKey(fromJson: nonEmptyString)  String? fullName, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: parseDate)  DateTime? approvedDate, @JsonKey(fromJson: parseDate)  DateTime? paidDate,  int plannedWorkDays,  int workedDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Payslip() when $default != null:
return $default(_that.recordId,_that.month,_that.year,_that.status,_that.isFinal,_that.accruals,_that.accrualsTotal,_that.deductions,_that.deductionsTotal,_that.netAmount,_that.roundedNetAmount,_that.fullName,_that.centerName,_that.approvedDate,_that.paidDate,_that.plannedWorkDays,_that.workedDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int recordId, @JsonKey(defaultValue: 1)  int month, @JsonKey(defaultValue: 2026)  int year, @JsonKey(fromJson: PayrollStatus.fromValue)  PayrollStatus status, @JsonKey(defaultValue: false)  bool isFinal, @JsonKey(readValue: objectList, defaultValue: <PayslipLine>[])  List<PayslipLine> accruals, @JsonKey(defaultValue: 0)  num accrualsTotal, @JsonKey(readValue: objectList, defaultValue: <PayslipLine>[])  List<PayslipLine> deductions, @JsonKey(defaultValue: 0)  num deductionsTotal, @JsonKey(defaultValue: 0)  num netAmount,  num? roundedNetAmount, @JsonKey(fromJson: nonEmptyString)  String? fullName, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: parseDate)  DateTime? approvedDate, @JsonKey(fromJson: parseDate)  DateTime? paidDate,  int plannedWorkDays,  int workedDays)  $default,) {final _that = this;
switch (_that) {
case _Payslip():
return $default(_that.recordId,_that.month,_that.year,_that.status,_that.isFinal,_that.accruals,_that.accrualsTotal,_that.deductions,_that.deductionsTotal,_that.netAmount,_that.roundedNetAmount,_that.fullName,_that.centerName,_that.approvedDate,_that.paidDate,_that.plannedWorkDays,_that.workedDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int recordId, @JsonKey(defaultValue: 1)  int month, @JsonKey(defaultValue: 2026)  int year, @JsonKey(fromJson: PayrollStatus.fromValue)  PayrollStatus status, @JsonKey(defaultValue: false)  bool isFinal, @JsonKey(readValue: objectList, defaultValue: <PayslipLine>[])  List<PayslipLine> accruals, @JsonKey(defaultValue: 0)  num accrualsTotal, @JsonKey(readValue: objectList, defaultValue: <PayslipLine>[])  List<PayslipLine> deductions, @JsonKey(defaultValue: 0)  num deductionsTotal, @JsonKey(defaultValue: 0)  num netAmount,  num? roundedNetAmount, @JsonKey(fromJson: nonEmptyString)  String? fullName, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: parseDate)  DateTime? approvedDate, @JsonKey(fromJson: parseDate)  DateTime? paidDate,  int plannedWorkDays,  int workedDays)?  $default,) {final _that = this;
switch (_that) {
case _Payslip() when $default != null:
return $default(_that.recordId,_that.month,_that.year,_that.status,_that.isFinal,_that.accruals,_that.accrualsTotal,_that.deductions,_that.deductionsTotal,_that.netAmount,_that.roundedNetAmount,_that.fullName,_that.centerName,_that.approvedDate,_that.paidDate,_that.plannedWorkDays,_that.workedDays);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _Payslip implements Payslip {
  const _Payslip({@JsonKey(defaultValue: 0) required this.recordId, @JsonKey(defaultValue: 1) required this.month, @JsonKey(defaultValue: 2026) required this.year, @JsonKey(fromJson: PayrollStatus.fromValue) required this.status, @JsonKey(defaultValue: false) required this.isFinal, @JsonKey(readValue: objectList, defaultValue: <PayslipLine>[]) required  List<PayslipLine> accruals, @JsonKey(defaultValue: 0) required this.accrualsTotal, @JsonKey(readValue: objectList, defaultValue: <PayslipLine>[]) required  List<PayslipLine> deductions, @JsonKey(defaultValue: 0) required this.deductionsTotal, @JsonKey(defaultValue: 0) required this.netAmount, this.roundedNetAmount, @JsonKey(fromJson: nonEmptyString) this.fullName, @JsonKey(fromJson: nonEmptyString) this.centerName, @JsonKey(fromJson: parseDate) this.approvedDate, @JsonKey(fromJson: parseDate) this.paidDate, this.plannedWorkDays = 0, this.workedDays = 0}): _accruals = accruals,_deductions = deductions;
  factory _Payslip.fromJson(Map<String, dynamic> json) => _$PayslipFromJson(json);

@override@JsonKey(defaultValue: 0) final  int recordId;
@override@JsonKey(defaultValue: 1) final  int month;
@override@JsonKey(defaultValue: 2026) final  int year;
/// Only approved or paid months have a payslip (see `PayrollStatusLabel`).
@override@JsonKey(fromJson: PayrollStatus.fromValue) final  PayrollStatus status;
/// `false`: the sums are not final yet — the PDF says "Draft".
@override@JsonKey(defaultValue: false) final  bool isFinal;
 final  List<PayslipLine> _accruals;
@override@JsonKey(readValue: objectList, defaultValue: <PayslipLine>[]) List<PayslipLine> get accruals {
  if (_accruals is EqualUnmodifiableListView) return _accruals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_accruals);
}

@override@JsonKey(defaultValue: 0) final  num accrualsTotal;
 final  List<PayslipLine> _deductions;
@override@JsonKey(readValue: objectList, defaultValue: <PayslipLine>[]) List<PayslipLine> get deductions {
  if (_deductions is EqualUnmodifiableListView) return _deductions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_deductions);
}

@override@JsonKey(defaultValue: 0) final  num deductionsTotal;
@override@JsonKey(defaultValue: 0) final  num netAmount;
/// [netAmount] in whole somoni; `null` from an older server.
@override final  num? roundedNetAmount;
@override@JsonKey(fromJson: nonEmptyString) final  String? fullName;
@override@JsonKey(fromJson: nonEmptyString) final  String? centerName;
@override@JsonKey(fromJson: parseDate) final  DateTime? approvedDate;
@override@JsonKey(fromJson: parseDate) final  DateTime? paidDate;
/// 0: no work schedule, the timesheet line is not shown.
@override@JsonKey() final  int plannedWorkDays;
@override@JsonKey() final  int workedDays;

/// Create a copy of Payslip
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayslipCopyWith<_Payslip> get copyWith => __$PayslipCopyWithImpl<_Payslip>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Payslip&&(identical(other.recordId, recordId) || other.recordId == recordId)&&(identical(other.month, month) || other.month == month)&&(identical(other.year, year) || other.year == year)&&(identical(other.status, status) || other.status == status)&&(identical(other.isFinal, isFinal) || other.isFinal == isFinal)&&const DeepCollectionEquality().equals(other.accruals, _accruals)&&(identical(other.accrualsTotal, accrualsTotal) || other.accrualsTotal == accrualsTotal)&&const DeepCollectionEquality().equals(other.deductions, _deductions)&&(identical(other.deductionsTotal, deductionsTotal) || other.deductionsTotal == deductionsTotal)&&(identical(other.netAmount, netAmount) || other.netAmount == netAmount)&&(identical(other.roundedNetAmount, roundedNetAmount) || other.roundedNetAmount == roundedNetAmount)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.centerName, centerName) || other.centerName == centerName)&&(identical(other.approvedDate, approvedDate) || other.approvedDate == approvedDate)&&(identical(other.paidDate, paidDate) || other.paidDate == paidDate)&&(identical(other.plannedWorkDays, plannedWorkDays) || other.plannedWorkDays == plannedWorkDays)&&(identical(other.workedDays, workedDays) || other.workedDays == workedDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,recordId,month,year,status,isFinal,const DeepCollectionEquality().hash(_accruals),accrualsTotal,const DeepCollectionEquality().hash(_deductions),deductionsTotal,netAmount,roundedNetAmount,fullName,centerName,approvedDate,paidDate,plannedWorkDays,workedDays);
}

@override
String toString() {
    return 'Payslip(recordId: $recordId, month: $month, year: $year, status: $status, isFinal: $isFinal, accruals: $accruals, accrualsTotal: $accrualsTotal, deductions: $deductions, deductionsTotal: $deductionsTotal, netAmount: $netAmount, roundedNetAmount: $roundedNetAmount, fullName: $fullName, centerName: $centerName, approvedDate: $approvedDate, paidDate: $paidDate, plannedWorkDays: $plannedWorkDays, workedDays: $workedDays)';
}


}

/// @nodoc
abstract mixin class _$PayslipCopyWith<$Res> implements $PayslipCopyWith<$Res> {
  factory _$PayslipCopyWith(_Payslip value, $Res Function(_Payslip) _then) = __$PayslipCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int recordId,@JsonKey(defaultValue: 1) int month,@JsonKey(defaultValue: 2026) int year,@JsonKey(fromJson: PayrollStatus.fromValue) PayrollStatus status,@JsonKey(defaultValue: false) bool isFinal,@JsonKey(readValue: objectList, defaultValue: <PayslipLine>[]) List<PayslipLine> accruals,@JsonKey(defaultValue: 0) num accrualsTotal,@JsonKey(readValue: objectList, defaultValue: <PayslipLine>[]) List<PayslipLine> deductions,@JsonKey(defaultValue: 0) num deductionsTotal,@JsonKey(defaultValue: 0) num netAmount, num? roundedNetAmount,@JsonKey(fromJson: nonEmptyString) String? fullName,@JsonKey(fromJson: nonEmptyString) String? centerName,@JsonKey(fromJson: parseDate) DateTime? approvedDate,@JsonKey(fromJson: parseDate) DateTime? paidDate, int plannedWorkDays, int workedDays
});




}
/// @nodoc
class __$PayslipCopyWithImpl<$Res>
    implements _$PayslipCopyWith<$Res> {
  __$PayslipCopyWithImpl(this._self, this._then);

  final _Payslip _self;
  final $Res Function(_Payslip) _then;

/// Create a copy of Payslip
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? recordId = null,Object? month = null,Object? year = null,Object? status = null,Object? isFinal = null,Object? accruals = null,Object? accrualsTotal = null,Object? deductions = null,Object? deductionsTotal = null,Object? netAmount = null,Object? roundedNetAmount = freezed,Object? fullName = freezed,Object? centerName = freezed,Object? approvedDate = freezed,Object? paidDate = freezed,Object? plannedWorkDays = null,Object? workedDays = null,}) {
  return _then(_Payslip(
recordId: null == recordId ? _self.recordId : recordId // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PayrollStatus,isFinal: null == isFinal ? _self.isFinal : isFinal // ignore: cast_nullable_to_non_nullable
as bool,accruals: null == accruals ? _self._accruals : accruals // ignore: cast_nullable_to_non_nullable
as List<PayslipLine>,accrualsTotal: null == accrualsTotal ? _self.accrualsTotal : accrualsTotal // ignore: cast_nullable_to_non_nullable
as num,deductions: null == deductions ? _self._deductions : deductions // ignore: cast_nullable_to_non_nullable
as List<PayslipLine>,deductionsTotal: null == deductionsTotal ? _self.deductionsTotal : deductionsTotal // ignore: cast_nullable_to_non_nullable
as num,netAmount: null == netAmount ? _self.netAmount : netAmount // ignore: cast_nullable_to_non_nullable
as num,roundedNetAmount: freezed == roundedNetAmount ? _self.roundedNetAmount : roundedNetAmount // ignore: cast_nullable_to_non_nullable
as num?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,approvedDate: freezed == approvedDate ? _self.approvedDate : approvedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,paidDate: freezed == paidDate ? _self.paidDate : paidDate // ignore: cast_nullable_to_non_nullable
as DateTime?,plannedWorkDays: null == plannedWorkDays ? _self.plannedWorkDays : plannedWorkDays // ignore: cast_nullable_to_non_nullable
as int,workedDays: null == workedDays ? _self.workedDays : workedDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

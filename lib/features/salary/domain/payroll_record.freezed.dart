// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollRecord {

@JsonKey(defaultValue: 0) int get id; int? get mentorId; int? get employeeUserId;@JsonKey(fromJson: trimmedString) String get fullName;@JsonKey(name: 'imagePath', fromJson: fileUrl) String? get imageUrl;@JsonKey(fromJson: nonEmptyString) String? get centerName; int get month; int get year;@JsonKey(fromJson: PayrollStatus.fromValue) PayrollStatus get status;/// Calculated, and the data changed after: "Recalculate".
 bool get isStale;/// Line corrections the calculation has moved away from.
 int get correctionWarnings; int? get plannedWorkDays; int? get workedDays; num get fixedAmount; num get dailyAmount; num get hourlyAmount; num get perLessonAmount; num get perGroupAmount;/// This month's percent and the late payments' one.
 num get percentageAmount;/// The hours of [hourlyAmount], the groups of [perGroupAmount], the payments
/// [percentageAmount] is taken of (the late ones not among them).
 num get totalHours; num get totalGroup; num get totalStudentPayments; num get bonusAmount; num get fineAmount; num get advanceDeduction; num get debtCarriedIn; num get debtCarriedOut;/// Line corrections, lines of one's own and the rounding, signed; a part of [grossAmount].
 num get correctionsAmount; num get grossAmount; num get netAmount;/// [netAmount] in whole somoni: what "approve" pays unless the exact sum is chosen. `null` from
/// an older server.
 num? get roundedNetAmount;@JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? get paymentMethod;@JsonKey(fromJson: parseDate) DateTime? get approvedDate;@JsonKey(fromJson: parseDate) DateTime? get paidDate;/// The page of the online receipt, once it is paid.
@JsonKey(fromJson: nonEmptyString) String? get receiptCode;@JsonKey(readValue: _knownLines) List<PayrollLine> get lines;@JsonKey(readValue: _knownAdjustments) List<PayrollAdjustment> get adjustments;/// The newest first.
@JsonKey(readValue: _knownEvents) List<PayrollEvent> get events;/// Only a teacher has these two.
@JsonKey(readValue: objectList) List<PayrollGroup> get groups;@JsonKey(readValue: objectList) List<PayrollSubstitution> get substitutions;
/// Create a copy of PayrollRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollRecordCopyWith<PayrollRecord> get copyWith => _$PayrollRecordCopyWithImpl<PayrollRecord>(this as PayrollRecord, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.mentorId, _this.mentorId) || other.mentorId == _this.mentorId)&&(identical(other.employeeUserId, _this.employeeUserId) || other.employeeUserId == _this.employeeUserId)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.centerName, _this.centerName) || other.centerName == _this.centerName)&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isStale, _this.isStale) || other.isStale == _this.isStale)&&(identical(other.correctionWarnings, _this.correctionWarnings) || other.correctionWarnings == _this.correctionWarnings)&&(identical(other.plannedWorkDays, _this.plannedWorkDays) || other.plannedWorkDays == _this.plannedWorkDays)&&(identical(other.workedDays, _this.workedDays) || other.workedDays == _this.workedDays)&&(identical(other.fixedAmount, _this.fixedAmount) || other.fixedAmount == _this.fixedAmount)&&(identical(other.dailyAmount, _this.dailyAmount) || other.dailyAmount == _this.dailyAmount)&&(identical(other.hourlyAmount, _this.hourlyAmount) || other.hourlyAmount == _this.hourlyAmount)&&(identical(other.perLessonAmount, _this.perLessonAmount) || other.perLessonAmount == _this.perLessonAmount)&&(identical(other.perGroupAmount, _this.perGroupAmount) || other.perGroupAmount == _this.perGroupAmount)&&(identical(other.percentageAmount, _this.percentageAmount) || other.percentageAmount == _this.percentageAmount)&&(identical(other.totalHours, _this.totalHours) || other.totalHours == _this.totalHours)&&(identical(other.totalGroup, _this.totalGroup) || other.totalGroup == _this.totalGroup)&&(identical(other.totalStudentPayments, _this.totalStudentPayments) || other.totalStudentPayments == _this.totalStudentPayments)&&(identical(other.bonusAmount, _this.bonusAmount) || other.bonusAmount == _this.bonusAmount)&&(identical(other.fineAmount, _this.fineAmount) || other.fineAmount == _this.fineAmount)&&(identical(other.advanceDeduction, _this.advanceDeduction) || other.advanceDeduction == _this.advanceDeduction)&&(identical(other.debtCarriedIn, _this.debtCarriedIn) || other.debtCarriedIn == _this.debtCarriedIn)&&(identical(other.debtCarriedOut, _this.debtCarriedOut) || other.debtCarriedOut == _this.debtCarriedOut)&&(identical(other.correctionsAmount, _this.correctionsAmount) || other.correctionsAmount == _this.correctionsAmount)&&(identical(other.grossAmount, _this.grossAmount) || other.grossAmount == _this.grossAmount)&&(identical(other.netAmount, _this.netAmount) || other.netAmount == _this.netAmount)&&(identical(other.roundedNetAmount, _this.roundedNetAmount) || other.roundedNetAmount == _this.roundedNetAmount)&&(identical(other.paymentMethod, _this.paymentMethod) || other.paymentMethod == _this.paymentMethod)&&(identical(other.approvedDate, _this.approvedDate) || other.approvedDate == _this.approvedDate)&&(identical(other.paidDate, _this.paidDate) || other.paidDate == _this.paidDate)&&(identical(other.receiptCode, _this.receiptCode) || other.receiptCode == _this.receiptCode)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&const DeepCollectionEquality().equals(other.adjustments, _this.adjustments)&&const DeepCollectionEquality().equals(other.events, _this.events)&&const DeepCollectionEquality().equals(other.groups, _this.groups)&&const DeepCollectionEquality().equals(other.substitutions, _this.substitutions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollRecord;
  return Object.hashAll([runtimeType,_this.id,_this.mentorId,_this.employeeUserId,_this.fullName,_this.imageUrl,_this.centerName,_this.month,_this.year,_this.status,_this.isStale,_this.correctionWarnings,_this.plannedWorkDays,_this.workedDays,_this.fixedAmount,_this.dailyAmount,_this.hourlyAmount,_this.perLessonAmount,_this.perGroupAmount,_this.percentageAmount,_this.totalHours,_this.totalGroup,_this.totalStudentPayments,_this.bonusAmount,_this.fineAmount,_this.advanceDeduction,_this.debtCarriedIn,_this.debtCarriedOut,_this.correctionsAmount,_this.grossAmount,_this.netAmount,_this.roundedNetAmount,_this.paymentMethod,_this.approvedDate,_this.paidDate,_this.receiptCode,const DeepCollectionEquality().hash(_this.lines),const DeepCollectionEquality().hash(_this.adjustments),const DeepCollectionEquality().hash(_this.events),const DeepCollectionEquality().hash(_this.groups),const DeepCollectionEquality().hash(_this.substitutions)]);
}

@override
String toString() {
  final _this = this as PayrollRecord;
  return 'PayrollRecord(id: ${_this.id}, mentorId: ${_this.mentorId}, employeeUserId: ${_this.employeeUserId}, fullName: ${_this.fullName}, imageUrl: ${_this.imageUrl}, centerName: ${_this.centerName}, month: ${_this.month}, year: ${_this.year}, status: ${_this.status}, isStale: ${_this.isStale}, correctionWarnings: ${_this.correctionWarnings}, plannedWorkDays: ${_this.plannedWorkDays}, workedDays: ${_this.workedDays}, fixedAmount: ${_this.fixedAmount}, dailyAmount: ${_this.dailyAmount}, hourlyAmount: ${_this.hourlyAmount}, perLessonAmount: ${_this.perLessonAmount}, perGroupAmount: ${_this.perGroupAmount}, percentageAmount: ${_this.percentageAmount}, totalHours: ${_this.totalHours}, totalGroup: ${_this.totalGroup}, totalStudentPayments: ${_this.totalStudentPayments}, bonusAmount: ${_this.bonusAmount}, fineAmount: ${_this.fineAmount}, advanceDeduction: ${_this.advanceDeduction}, debtCarriedIn: ${_this.debtCarriedIn}, debtCarriedOut: ${_this.debtCarriedOut}, correctionsAmount: ${_this.correctionsAmount}, grossAmount: ${_this.grossAmount}, netAmount: ${_this.netAmount}, roundedNetAmount: ${_this.roundedNetAmount}, paymentMethod: ${_this.paymentMethod}, approvedDate: ${_this.approvedDate}, paidDate: ${_this.paidDate}, receiptCode: ${_this.receiptCode}, lines: ${_this.lines}, adjustments: ${_this.adjustments}, events: ${_this.events}, groups: ${_this.groups}, substitutions: ${_this.substitutions})';
}


}

/// @nodoc
abstract mixin class $PayrollRecordCopyWith<$Res>  {
  factory $PayrollRecordCopyWith(PayrollRecord value, $Res Function(PayrollRecord) _then) = _$PayrollRecordCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id, int? mentorId, int? employeeUserId,@JsonKey(fromJson: trimmedString) String fullName,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(fromJson: nonEmptyString) String? centerName, int month, int year,@JsonKey(fromJson: PayrollStatus.fromValue) PayrollStatus status, bool isStale, int correctionWarnings, int? plannedWorkDays, int? workedDays, num fixedAmount, num dailyAmount, num hourlyAmount, num perLessonAmount, num perGroupAmount, num percentageAmount, num totalHours, num totalGroup, num totalStudentPayments, num bonusAmount, num fineAmount, num advanceDeduction, num debtCarriedIn, num debtCarriedOut, num correctionsAmount, num grossAmount, num netAmount, num? roundedNetAmount,@JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? paymentMethod,@JsonKey(fromJson: parseDate) DateTime? approvedDate,@JsonKey(fromJson: parseDate) DateTime? paidDate,@JsonKey(fromJson: nonEmptyString) String? receiptCode,@JsonKey(readValue: _knownLines) List<PayrollLine> lines,@JsonKey(readValue: _knownAdjustments) List<PayrollAdjustment> adjustments,@JsonKey(readValue: _knownEvents) List<PayrollEvent> events,@JsonKey(readValue: objectList) List<PayrollGroup> groups,@JsonKey(readValue: objectList) List<PayrollSubstitution> substitutions
});




}
/// @nodoc
class _$PayrollRecordCopyWithImpl<$Res>
    implements $PayrollRecordCopyWith<$Res> {
  _$PayrollRecordCopyWithImpl(this._self, this._then);

  final PayrollRecord _self;
  final $Res Function(PayrollRecord) _then;

/// Create a copy of PayrollRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? mentorId = freezed,Object? employeeUserId = freezed,Object? fullName = null,Object? imageUrl = freezed,Object? centerName = freezed,Object? month = null,Object? year = null,Object? status = null,Object? isStale = null,Object? correctionWarnings = null,Object? plannedWorkDays = freezed,Object? workedDays = freezed,Object? fixedAmount = null,Object? dailyAmount = null,Object? hourlyAmount = null,Object? perLessonAmount = null,Object? perGroupAmount = null,Object? percentageAmount = null,Object? totalHours = null,Object? totalGroup = null,Object? totalStudentPayments = null,Object? bonusAmount = null,Object? fineAmount = null,Object? advanceDeduction = null,Object? debtCarriedIn = null,Object? debtCarriedOut = null,Object? correctionsAmount = null,Object? grossAmount = null,Object? netAmount = null,Object? roundedNetAmount = freezed,Object? paymentMethod = freezed,Object? approvedDate = freezed,Object? paidDate = freezed,Object? receiptCode = freezed,Object? lines = null,Object? adjustments = null,Object? events = null,Object? groups = null,Object? substitutions = null,}) {
  return _then(PayrollRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,mentorId: freezed == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int?,employeeUserId: freezed == employeeUserId ? _self.employeeUserId : employeeUserId // ignore: cast_nullable_to_non_nullable
as int?,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PayrollStatus,isStale: null == isStale ? _self.isStale : isStale // ignore: cast_nullable_to_non_nullable
as bool,correctionWarnings: null == correctionWarnings ? _self.correctionWarnings : correctionWarnings // ignore: cast_nullable_to_non_nullable
as int,plannedWorkDays: freezed == plannedWorkDays ? _self.plannedWorkDays : plannedWorkDays // ignore: cast_nullable_to_non_nullable
as int?,workedDays: freezed == workedDays ? _self.workedDays : workedDays // ignore: cast_nullable_to_non_nullable
as int?,fixedAmount: null == fixedAmount ? _self.fixedAmount : fixedAmount // ignore: cast_nullable_to_non_nullable
as num,dailyAmount: null == dailyAmount ? _self.dailyAmount : dailyAmount // ignore: cast_nullable_to_non_nullable
as num,hourlyAmount: null == hourlyAmount ? _self.hourlyAmount : hourlyAmount // ignore: cast_nullable_to_non_nullable
as num,perLessonAmount: null == perLessonAmount ? _self.perLessonAmount : perLessonAmount // ignore: cast_nullable_to_non_nullable
as num,perGroupAmount: null == perGroupAmount ? _self.perGroupAmount : perGroupAmount // ignore: cast_nullable_to_non_nullable
as num,percentageAmount: null == percentageAmount ? _self.percentageAmount : percentageAmount // ignore: cast_nullable_to_non_nullable
as num,totalHours: null == totalHours ? _self.totalHours : totalHours // ignore: cast_nullable_to_non_nullable
as num,totalGroup: null == totalGroup ? _self.totalGroup : totalGroup // ignore: cast_nullable_to_non_nullable
as num,totalStudentPayments: null == totalStudentPayments ? _self.totalStudentPayments : totalStudentPayments // ignore: cast_nullable_to_non_nullable
as num,bonusAmount: null == bonusAmount ? _self.bonusAmount : bonusAmount // ignore: cast_nullable_to_non_nullable
as num,fineAmount: null == fineAmount ? _self.fineAmount : fineAmount // ignore: cast_nullable_to_non_nullable
as num,advanceDeduction: null == advanceDeduction ? _self.advanceDeduction : advanceDeduction // ignore: cast_nullable_to_non_nullable
as num,debtCarriedIn: null == debtCarriedIn ? _self.debtCarriedIn : debtCarriedIn // ignore: cast_nullable_to_non_nullable
as num,debtCarriedOut: null == debtCarriedOut ? _self.debtCarriedOut : debtCarriedOut // ignore: cast_nullable_to_non_nullable
as num,correctionsAmount: null == correctionsAmount ? _self.correctionsAmount : correctionsAmount // ignore: cast_nullable_to_non_nullable
as num,grossAmount: null == grossAmount ? _self.grossAmount : grossAmount // ignore: cast_nullable_to_non_nullable
as num,netAmount: null == netAmount ? _self.netAmount : netAmount // ignore: cast_nullable_to_non_nullable
as num,roundedNetAmount: freezed == roundedNetAmount ? _self.roundedNetAmount : roundedNetAmount // ignore: cast_nullable_to_non_nullable
as num?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod?,approvedDate: freezed == approvedDate ? _self.approvedDate : approvedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,paidDate: freezed == paidDate ? _self.paidDate : paidDate // ignore: cast_nullable_to_non_nullable
as DateTime?,receiptCode: freezed == receiptCode ? _self.receiptCode : receiptCode // ignore: cast_nullable_to_non_nullable
as String?,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<PayrollLine>,adjustments: null == adjustments ? _self.adjustments : adjustments // ignore: cast_nullable_to_non_nullable
as List<PayrollAdjustment>,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<PayrollEvent>,groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<PayrollGroup>,substitutions: null == substitutions ? _self.substitutions : substitutions // ignore: cast_nullable_to_non_nullable
as List<PayrollSubstitution>,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollRecord].
extension PayrollRecordPatterns on PayrollRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollRecord value)  $default,){
final _that = this;
switch (_that) {
case _PayrollRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollRecord value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id,  int? mentorId,  int? employeeUserId, @JsonKey(fromJson: trimmedString)  String fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: nonEmptyString)  String? centerName,  int month,  int year, @JsonKey(fromJson: PayrollStatus.fromValue)  PayrollStatus status,  bool isStale,  int correctionWarnings,  int? plannedWorkDays,  int? workedDays,  num fixedAmount,  num dailyAmount,  num hourlyAmount,  num perLessonAmount,  num perGroupAmount,  num percentageAmount,  num totalHours,  num totalGroup,  num totalStudentPayments,  num bonusAmount,  num fineAmount,  num advanceDeduction,  num debtCarriedIn,  num debtCarriedOut,  num correctionsAmount,  num grossAmount,  num netAmount,  num? roundedNetAmount, @JsonKey(fromJson: PaymentMethod.fromValue)  PaymentMethod? paymentMethod, @JsonKey(fromJson: parseDate)  DateTime? approvedDate, @JsonKey(fromJson: parseDate)  DateTime? paidDate, @JsonKey(fromJson: nonEmptyString)  String? receiptCode, @JsonKey(readValue: _knownLines)  List<PayrollLine> lines, @JsonKey(readValue: _knownAdjustments)  List<PayrollAdjustment> adjustments, @JsonKey(readValue: _knownEvents)  List<PayrollEvent> events, @JsonKey(readValue: objectList)  List<PayrollGroup> groups, @JsonKey(readValue: objectList)  List<PayrollSubstitution> substitutions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollRecord() when $default != null:
return $default(_that.id,_that.mentorId,_that.employeeUserId,_that.fullName,_that.imageUrl,_that.centerName,_that.month,_that.year,_that.status,_that.isStale,_that.correctionWarnings,_that.plannedWorkDays,_that.workedDays,_that.fixedAmount,_that.dailyAmount,_that.hourlyAmount,_that.perLessonAmount,_that.perGroupAmount,_that.percentageAmount,_that.totalHours,_that.totalGroup,_that.totalStudentPayments,_that.bonusAmount,_that.fineAmount,_that.advanceDeduction,_that.debtCarriedIn,_that.debtCarriedOut,_that.correctionsAmount,_that.grossAmount,_that.netAmount,_that.roundedNetAmount,_that.paymentMethod,_that.approvedDate,_that.paidDate,_that.receiptCode,_that.lines,_that.adjustments,_that.events,_that.groups,_that.substitutions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id,  int? mentorId,  int? employeeUserId, @JsonKey(fromJson: trimmedString)  String fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: nonEmptyString)  String? centerName,  int month,  int year, @JsonKey(fromJson: PayrollStatus.fromValue)  PayrollStatus status,  bool isStale,  int correctionWarnings,  int? plannedWorkDays,  int? workedDays,  num fixedAmount,  num dailyAmount,  num hourlyAmount,  num perLessonAmount,  num perGroupAmount,  num percentageAmount,  num totalHours,  num totalGroup,  num totalStudentPayments,  num bonusAmount,  num fineAmount,  num advanceDeduction,  num debtCarriedIn,  num debtCarriedOut,  num correctionsAmount,  num grossAmount,  num netAmount,  num? roundedNetAmount, @JsonKey(fromJson: PaymentMethod.fromValue)  PaymentMethod? paymentMethod, @JsonKey(fromJson: parseDate)  DateTime? approvedDate, @JsonKey(fromJson: parseDate)  DateTime? paidDate, @JsonKey(fromJson: nonEmptyString)  String? receiptCode, @JsonKey(readValue: _knownLines)  List<PayrollLine> lines, @JsonKey(readValue: _knownAdjustments)  List<PayrollAdjustment> adjustments, @JsonKey(readValue: _knownEvents)  List<PayrollEvent> events, @JsonKey(readValue: objectList)  List<PayrollGroup> groups, @JsonKey(readValue: objectList)  List<PayrollSubstitution> substitutions)  $default,) {final _that = this;
switch (_that) {
case _PayrollRecord():
return $default(_that.id,_that.mentorId,_that.employeeUserId,_that.fullName,_that.imageUrl,_that.centerName,_that.month,_that.year,_that.status,_that.isStale,_that.correctionWarnings,_that.plannedWorkDays,_that.workedDays,_that.fixedAmount,_that.dailyAmount,_that.hourlyAmount,_that.perLessonAmount,_that.perGroupAmount,_that.percentageAmount,_that.totalHours,_that.totalGroup,_that.totalStudentPayments,_that.bonusAmount,_that.fineAmount,_that.advanceDeduction,_that.debtCarriedIn,_that.debtCarriedOut,_that.correctionsAmount,_that.grossAmount,_that.netAmount,_that.roundedNetAmount,_that.paymentMethod,_that.approvedDate,_that.paidDate,_that.receiptCode,_that.lines,_that.adjustments,_that.events,_that.groups,_that.substitutions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id,  int? mentorId,  int? employeeUserId, @JsonKey(fromJson: trimmedString)  String fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: nonEmptyString)  String? centerName,  int month,  int year, @JsonKey(fromJson: PayrollStatus.fromValue)  PayrollStatus status,  bool isStale,  int correctionWarnings,  int? plannedWorkDays,  int? workedDays,  num fixedAmount,  num dailyAmount,  num hourlyAmount,  num perLessonAmount,  num perGroupAmount,  num percentageAmount,  num totalHours,  num totalGroup,  num totalStudentPayments,  num bonusAmount,  num fineAmount,  num advanceDeduction,  num debtCarriedIn,  num debtCarriedOut,  num correctionsAmount,  num grossAmount,  num netAmount,  num? roundedNetAmount, @JsonKey(fromJson: PaymentMethod.fromValue)  PaymentMethod? paymentMethod, @JsonKey(fromJson: parseDate)  DateTime? approvedDate, @JsonKey(fromJson: parseDate)  DateTime? paidDate, @JsonKey(fromJson: nonEmptyString)  String? receiptCode, @JsonKey(readValue: _knownLines)  List<PayrollLine> lines, @JsonKey(readValue: _knownAdjustments)  List<PayrollAdjustment> adjustments, @JsonKey(readValue: _knownEvents)  List<PayrollEvent> events, @JsonKey(readValue: objectList)  List<PayrollGroup> groups, @JsonKey(readValue: objectList)  List<PayrollSubstitution> substitutions)?  $default,) {final _that = this;
switch (_that) {
case _PayrollRecord() when $default != null:
return $default(_that.id,_that.mentorId,_that.employeeUserId,_that.fullName,_that.imageUrl,_that.centerName,_that.month,_that.year,_that.status,_that.isStale,_that.correctionWarnings,_that.plannedWorkDays,_that.workedDays,_that.fixedAmount,_that.dailyAmount,_that.hourlyAmount,_that.perLessonAmount,_that.perGroupAmount,_that.percentageAmount,_that.totalHours,_that.totalGroup,_that.totalStudentPayments,_that.bonusAmount,_that.fineAmount,_that.advanceDeduction,_that.debtCarriedIn,_that.debtCarriedOut,_that.correctionsAmount,_that.grossAmount,_that.netAmount,_that.roundedNetAmount,_that.paymentMethod,_that.approvedDate,_that.paidDate,_that.receiptCode,_that.lines,_that.adjustments,_that.events,_that.groups,_that.substitutions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollRecord extends PayrollRecord {
  const _PayrollRecord({@JsonKey(defaultValue: 0) required this.id, this.mentorId, this.employeeUserId, @JsonKey(fromJson: trimmedString) required this.fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl) this.imageUrl, @JsonKey(fromJson: nonEmptyString) this.centerName, this.month = 0, this.year = 0, @JsonKey(fromJson: PayrollStatus.fromValue) required this.status, this.isStale = false, this.correctionWarnings = 0, this.plannedWorkDays, this.workedDays, this.fixedAmount = 0, this.dailyAmount = 0, this.hourlyAmount = 0, this.perLessonAmount = 0, this.perGroupAmount = 0, this.percentageAmount = 0, this.totalHours = 0, this.totalGroup = 0, this.totalStudentPayments = 0, this.bonusAmount = 0, this.fineAmount = 0, this.advanceDeduction = 0, this.debtCarriedIn = 0, this.debtCarriedOut = 0, this.correctionsAmount = 0, this.grossAmount = 0, this.netAmount = 0, this.roundedNetAmount, @JsonKey(fromJson: PaymentMethod.fromValue) this.paymentMethod, @JsonKey(fromJson: parseDate) this.approvedDate, @JsonKey(fromJson: parseDate) this.paidDate, @JsonKey(fromJson: nonEmptyString) this.receiptCode, @JsonKey(readValue: _knownLines)  List<PayrollLine> lines = const <PayrollLine>[], @JsonKey(readValue: _knownAdjustments)  List<PayrollAdjustment> adjustments = const <PayrollAdjustment>[], @JsonKey(readValue: _knownEvents)  List<PayrollEvent> events = const <PayrollEvent>[], @JsonKey(readValue: objectList)  List<PayrollGroup> groups = const <PayrollGroup>[], @JsonKey(readValue: objectList)  List<PayrollSubstitution> substitutions = const <PayrollSubstitution>[]}): _lines = lines,_adjustments = adjustments,_events = events,_groups = groups,_substitutions = substitutions,super._();
  factory _PayrollRecord.fromJson(Map<String, dynamic> json) => _$PayrollRecordFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override final  int? mentorId;
@override final  int? employeeUserId;
@override@JsonKey(fromJson: trimmedString) final  String fullName;
@override@JsonKey(name: 'imagePath', fromJson: fileUrl) final  String? imageUrl;
@override@JsonKey(fromJson: nonEmptyString) final  String? centerName;
@override@JsonKey() final  int month;
@override@JsonKey() final  int year;
@override@JsonKey(fromJson: PayrollStatus.fromValue) final  PayrollStatus status;
/// Calculated, and the data changed after: "Recalculate".
@override@JsonKey() final  bool isStale;
/// Line corrections the calculation has moved away from.
@override@JsonKey() final  int correctionWarnings;
@override final  int? plannedWorkDays;
@override final  int? workedDays;
@override@JsonKey() final  num fixedAmount;
@override@JsonKey() final  num dailyAmount;
@override@JsonKey() final  num hourlyAmount;
@override@JsonKey() final  num perLessonAmount;
@override@JsonKey() final  num perGroupAmount;
/// This month's percent and the late payments' one.
@override@JsonKey() final  num percentageAmount;
/// The hours of [hourlyAmount], the groups of [perGroupAmount], the payments
/// [percentageAmount] is taken of (the late ones not among them).
@override@JsonKey() final  num totalHours;
@override@JsonKey() final  num totalGroup;
@override@JsonKey() final  num totalStudentPayments;
@override@JsonKey() final  num bonusAmount;
@override@JsonKey() final  num fineAmount;
@override@JsonKey() final  num advanceDeduction;
@override@JsonKey() final  num debtCarriedIn;
@override@JsonKey() final  num debtCarriedOut;
/// Line corrections, lines of one's own and the rounding, signed; a part of [grossAmount].
@override@JsonKey() final  num correctionsAmount;
@override@JsonKey() final  num grossAmount;
@override@JsonKey() final  num netAmount;
/// [netAmount] in whole somoni: what "approve" pays unless the exact sum is chosen. `null` from
/// an older server.
@override final  num? roundedNetAmount;
@override@JsonKey(fromJson: PaymentMethod.fromValue) final  PaymentMethod? paymentMethod;
@override@JsonKey(fromJson: parseDate) final  DateTime? approvedDate;
@override@JsonKey(fromJson: parseDate) final  DateTime? paidDate;
/// The page of the online receipt, once it is paid.
@override@JsonKey(fromJson: nonEmptyString) final  String? receiptCode;
 final  List<PayrollLine> _lines;
@override@JsonKey(readValue: _knownLines) List<PayrollLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

 final  List<PayrollAdjustment> _adjustments;
@override@JsonKey(readValue: _knownAdjustments) List<PayrollAdjustment> get adjustments {
  if (_adjustments is EqualUnmodifiableListView) return _adjustments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_adjustments);
}

/// The newest first.
 final  List<PayrollEvent> _events;
/// The newest first.
@override@JsonKey(readValue: _knownEvents) List<PayrollEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

/// Only a teacher has these two.
 final  List<PayrollGroup> _groups;
/// Only a teacher has these two.
@override@JsonKey(readValue: objectList) List<PayrollGroup> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}

 final  List<PayrollSubstitution> _substitutions;
@override@JsonKey(readValue: objectList) List<PayrollSubstitution> get substitutions {
  if (_substitutions is EqualUnmodifiableListView) return _substitutions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_substitutions);
}


/// Create a copy of PayrollRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollRecordCopyWith<_PayrollRecord> get copyWith => __$PayrollRecordCopyWithImpl<_PayrollRecord>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.mentorId, mentorId) || other.mentorId == mentorId)&&(identical(other.employeeUserId, employeeUserId) || other.employeeUserId == employeeUserId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.centerName, centerName) || other.centerName == centerName)&&(identical(other.month, month) || other.month == month)&&(identical(other.year, year) || other.year == year)&&(identical(other.status, status) || other.status == status)&&(identical(other.isStale, isStale) || other.isStale == isStale)&&(identical(other.correctionWarnings, correctionWarnings) || other.correctionWarnings == correctionWarnings)&&(identical(other.plannedWorkDays, plannedWorkDays) || other.plannedWorkDays == plannedWorkDays)&&(identical(other.workedDays, workedDays) || other.workedDays == workedDays)&&(identical(other.fixedAmount, fixedAmount) || other.fixedAmount == fixedAmount)&&(identical(other.dailyAmount, dailyAmount) || other.dailyAmount == dailyAmount)&&(identical(other.hourlyAmount, hourlyAmount) || other.hourlyAmount == hourlyAmount)&&(identical(other.perLessonAmount, perLessonAmount) || other.perLessonAmount == perLessonAmount)&&(identical(other.perGroupAmount, perGroupAmount) || other.perGroupAmount == perGroupAmount)&&(identical(other.percentageAmount, percentageAmount) || other.percentageAmount == percentageAmount)&&(identical(other.totalHours, totalHours) || other.totalHours == totalHours)&&(identical(other.totalGroup, totalGroup) || other.totalGroup == totalGroup)&&(identical(other.totalStudentPayments, totalStudentPayments) || other.totalStudentPayments == totalStudentPayments)&&(identical(other.bonusAmount, bonusAmount) || other.bonusAmount == bonusAmount)&&(identical(other.fineAmount, fineAmount) || other.fineAmount == fineAmount)&&(identical(other.advanceDeduction, advanceDeduction) || other.advanceDeduction == advanceDeduction)&&(identical(other.debtCarriedIn, debtCarriedIn) || other.debtCarriedIn == debtCarriedIn)&&(identical(other.debtCarriedOut, debtCarriedOut) || other.debtCarriedOut == debtCarriedOut)&&(identical(other.correctionsAmount, correctionsAmount) || other.correctionsAmount == correctionsAmount)&&(identical(other.grossAmount, grossAmount) || other.grossAmount == grossAmount)&&(identical(other.netAmount, netAmount) || other.netAmount == netAmount)&&(identical(other.roundedNetAmount, roundedNetAmount) || other.roundedNetAmount == roundedNetAmount)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.approvedDate, approvedDate) || other.approvedDate == approvedDate)&&(identical(other.paidDate, paidDate) || other.paidDate == paidDate)&&(identical(other.receiptCode, receiptCode) || other.receiptCode == receiptCode)&&const DeepCollectionEquality().equals(other.lines, _lines)&&const DeepCollectionEquality().equals(other.adjustments, _adjustments)&&const DeepCollectionEquality().equals(other.events, _events)&&const DeepCollectionEquality().equals(other.groups, _groups)&&const DeepCollectionEquality().equals(other.substitutions, _substitutions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,mentorId,employeeUserId,fullName,imageUrl,centerName,month,year,status,isStale,correctionWarnings,plannedWorkDays,workedDays,fixedAmount,dailyAmount,hourlyAmount,perLessonAmount,perGroupAmount,percentageAmount,totalHours,totalGroup,totalStudentPayments,bonusAmount,fineAmount,advanceDeduction,debtCarriedIn,debtCarriedOut,correctionsAmount,grossAmount,netAmount,roundedNetAmount,paymentMethod,approvedDate,paidDate,receiptCode,const DeepCollectionEquality().hash(_lines),const DeepCollectionEquality().hash(_adjustments),const DeepCollectionEquality().hash(_events),const DeepCollectionEquality().hash(_groups),const DeepCollectionEquality().hash(_substitutions)]);
}

@override
String toString() {
    return 'PayrollRecord(id: $id, mentorId: $mentorId, employeeUserId: $employeeUserId, fullName: $fullName, imageUrl: $imageUrl, centerName: $centerName, month: $month, year: $year, status: $status, isStale: $isStale, correctionWarnings: $correctionWarnings, plannedWorkDays: $plannedWorkDays, workedDays: $workedDays, fixedAmount: $fixedAmount, dailyAmount: $dailyAmount, hourlyAmount: $hourlyAmount, perLessonAmount: $perLessonAmount, perGroupAmount: $perGroupAmount, percentageAmount: $percentageAmount, totalHours: $totalHours, totalGroup: $totalGroup, totalStudentPayments: $totalStudentPayments, bonusAmount: $bonusAmount, fineAmount: $fineAmount, advanceDeduction: $advanceDeduction, debtCarriedIn: $debtCarriedIn, debtCarriedOut: $debtCarriedOut, correctionsAmount: $correctionsAmount, grossAmount: $grossAmount, netAmount: $netAmount, roundedNetAmount: $roundedNetAmount, paymentMethod: $paymentMethod, approvedDate: $approvedDate, paidDate: $paidDate, receiptCode: $receiptCode, lines: $lines, adjustments: $adjustments, events: $events, groups: $groups, substitutions: $substitutions)';
}


}

/// @nodoc
abstract mixin class _$PayrollRecordCopyWith<$Res> implements $PayrollRecordCopyWith<$Res> {
  factory _$PayrollRecordCopyWith(_PayrollRecord value, $Res Function(_PayrollRecord) _then) = __$PayrollRecordCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id, int? mentorId, int? employeeUserId,@JsonKey(fromJson: trimmedString) String fullName,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(fromJson: nonEmptyString) String? centerName, int month, int year,@JsonKey(fromJson: PayrollStatus.fromValue) PayrollStatus status, bool isStale, int correctionWarnings, int? plannedWorkDays, int? workedDays, num fixedAmount, num dailyAmount, num hourlyAmount, num perLessonAmount, num perGroupAmount, num percentageAmount, num totalHours, num totalGroup, num totalStudentPayments, num bonusAmount, num fineAmount, num advanceDeduction, num debtCarriedIn, num debtCarriedOut, num correctionsAmount, num grossAmount, num netAmount, num? roundedNetAmount,@JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? paymentMethod,@JsonKey(fromJson: parseDate) DateTime? approvedDate,@JsonKey(fromJson: parseDate) DateTime? paidDate,@JsonKey(fromJson: nonEmptyString) String? receiptCode,@JsonKey(readValue: _knownLines) List<PayrollLine> lines,@JsonKey(readValue: _knownAdjustments) List<PayrollAdjustment> adjustments,@JsonKey(readValue: _knownEvents) List<PayrollEvent> events,@JsonKey(readValue: objectList) List<PayrollGroup> groups,@JsonKey(readValue: objectList) List<PayrollSubstitution> substitutions
});




}
/// @nodoc
class __$PayrollRecordCopyWithImpl<$Res>
    implements _$PayrollRecordCopyWith<$Res> {
  __$PayrollRecordCopyWithImpl(this._self, this._then);

  final _PayrollRecord _self;
  final $Res Function(_PayrollRecord) _then;

/// Create a copy of PayrollRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? mentorId = freezed,Object? employeeUserId = freezed,Object? fullName = null,Object? imageUrl = freezed,Object? centerName = freezed,Object? month = null,Object? year = null,Object? status = null,Object? isStale = null,Object? correctionWarnings = null,Object? plannedWorkDays = freezed,Object? workedDays = freezed,Object? fixedAmount = null,Object? dailyAmount = null,Object? hourlyAmount = null,Object? perLessonAmount = null,Object? perGroupAmount = null,Object? percentageAmount = null,Object? totalHours = null,Object? totalGroup = null,Object? totalStudentPayments = null,Object? bonusAmount = null,Object? fineAmount = null,Object? advanceDeduction = null,Object? debtCarriedIn = null,Object? debtCarriedOut = null,Object? correctionsAmount = null,Object? grossAmount = null,Object? netAmount = null,Object? roundedNetAmount = freezed,Object? paymentMethod = freezed,Object? approvedDate = freezed,Object? paidDate = freezed,Object? receiptCode = freezed,Object? lines = null,Object? adjustments = null,Object? events = null,Object? groups = null,Object? substitutions = null,}) {
  return _then(_PayrollRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,mentorId: freezed == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int?,employeeUserId: freezed == employeeUserId ? _self.employeeUserId : employeeUserId // ignore: cast_nullable_to_non_nullable
as int?,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PayrollStatus,isStale: null == isStale ? _self.isStale : isStale // ignore: cast_nullable_to_non_nullable
as bool,correctionWarnings: null == correctionWarnings ? _self.correctionWarnings : correctionWarnings // ignore: cast_nullable_to_non_nullable
as int,plannedWorkDays: freezed == plannedWorkDays ? _self.plannedWorkDays : plannedWorkDays // ignore: cast_nullable_to_non_nullable
as int?,workedDays: freezed == workedDays ? _self.workedDays : workedDays // ignore: cast_nullable_to_non_nullable
as int?,fixedAmount: null == fixedAmount ? _self.fixedAmount : fixedAmount // ignore: cast_nullable_to_non_nullable
as num,dailyAmount: null == dailyAmount ? _self.dailyAmount : dailyAmount // ignore: cast_nullable_to_non_nullable
as num,hourlyAmount: null == hourlyAmount ? _self.hourlyAmount : hourlyAmount // ignore: cast_nullable_to_non_nullable
as num,perLessonAmount: null == perLessonAmount ? _self.perLessonAmount : perLessonAmount // ignore: cast_nullable_to_non_nullable
as num,perGroupAmount: null == perGroupAmount ? _self.perGroupAmount : perGroupAmount // ignore: cast_nullable_to_non_nullable
as num,percentageAmount: null == percentageAmount ? _self.percentageAmount : percentageAmount // ignore: cast_nullable_to_non_nullable
as num,totalHours: null == totalHours ? _self.totalHours : totalHours // ignore: cast_nullable_to_non_nullable
as num,totalGroup: null == totalGroup ? _self.totalGroup : totalGroup // ignore: cast_nullable_to_non_nullable
as num,totalStudentPayments: null == totalStudentPayments ? _self.totalStudentPayments : totalStudentPayments // ignore: cast_nullable_to_non_nullable
as num,bonusAmount: null == bonusAmount ? _self.bonusAmount : bonusAmount // ignore: cast_nullable_to_non_nullable
as num,fineAmount: null == fineAmount ? _self.fineAmount : fineAmount // ignore: cast_nullable_to_non_nullable
as num,advanceDeduction: null == advanceDeduction ? _self.advanceDeduction : advanceDeduction // ignore: cast_nullable_to_non_nullable
as num,debtCarriedIn: null == debtCarriedIn ? _self.debtCarriedIn : debtCarriedIn // ignore: cast_nullable_to_non_nullable
as num,debtCarriedOut: null == debtCarriedOut ? _self.debtCarriedOut : debtCarriedOut // ignore: cast_nullable_to_non_nullable
as num,correctionsAmount: null == correctionsAmount ? _self.correctionsAmount : correctionsAmount // ignore: cast_nullable_to_non_nullable
as num,grossAmount: null == grossAmount ? _self.grossAmount : grossAmount // ignore: cast_nullable_to_non_nullable
as num,netAmount: null == netAmount ? _self.netAmount : netAmount // ignore: cast_nullable_to_non_nullable
as num,roundedNetAmount: freezed == roundedNetAmount ? _self.roundedNetAmount : roundedNetAmount // ignore: cast_nullable_to_non_nullable
as num?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod?,approvedDate: freezed == approvedDate ? _self.approvedDate : approvedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,paidDate: freezed == paidDate ? _self.paidDate : paidDate // ignore: cast_nullable_to_non_nullable
as DateTime?,receiptCode: freezed == receiptCode ? _self.receiptCode : receiptCode // ignore: cast_nullable_to_non_nullable
as String?,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<PayrollLine>,adjustments: null == adjustments ? _self._adjustments : adjustments // ignore: cast_nullable_to_non_nullable
as List<PayrollAdjustment>,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<PayrollEvent>,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<PayrollGroup>,substitutions: null == substitutions ? _self._substitutions : substitutions // ignore: cast_nullable_to_non_nullable
as List<PayrollSubstitution>,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debt_row.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DebtRow {

@JsonKey(defaultValue: 0) int get studentId;@JsonKey(defaultValue: '') String get studentName;@JsonKey(fromJson: nonEmptyString) String? get phoneNumber;/// The first parent's phone.
@JsonKey(fromJson: nonEmptyString) String? get guardianPhone;/// The course group, or the cohort of a cluster.
@JsonKey(defaultValue: '') String get groupName;/// What is left to pay: charged minus the discount minus what was paid.
 num get balance;/// The same before it was rounded to a whole somoni on a transfer; `null` when it was not.
 num? get exactBalance;@JsonKey(fromJson: parseDate) DateTime? get dueDate; bool get isOverdue;
/// Create a copy of DebtRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebtRowCopyWith<DebtRow> get copyWith => _$DebtRowCopyWithImpl<DebtRow>(this as DebtRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DebtRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebtRow&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.studentName, _this.studentName) || other.studentName == _this.studentName)&&(identical(other.phoneNumber, _this.phoneNumber) || other.phoneNumber == _this.phoneNumber)&&(identical(other.guardianPhone, _this.guardianPhone) || other.guardianPhone == _this.guardianPhone)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.balance, _this.balance) || other.balance == _this.balance)&&(identical(other.exactBalance, _this.exactBalance) || other.exactBalance == _this.exactBalance)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.isOverdue, _this.isOverdue) || other.isOverdue == _this.isOverdue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DebtRow;
  return Object.hash(runtimeType,_this.studentId,_this.studentName,_this.phoneNumber,_this.guardianPhone,_this.groupName,_this.balance,_this.exactBalance,_this.dueDate,_this.isOverdue);
}

@override
String toString() {
  final _this = this as DebtRow;
  return 'DebtRow(studentId: ${_this.studentId}, studentName: ${_this.studentName}, phoneNumber: ${_this.phoneNumber}, guardianPhone: ${_this.guardianPhone}, groupName: ${_this.groupName}, balance: ${_this.balance}, exactBalance: ${_this.exactBalance}, dueDate: ${_this.dueDate}, isOverdue: ${_this.isOverdue})';
}


}

/// @nodoc
abstract mixin class $DebtRowCopyWith<$Res>  {
  factory $DebtRowCopyWith(DebtRow value, $Res Function(DebtRow) _then) = _$DebtRowCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(defaultValue: '') String studentName,@JsonKey(fromJson: nonEmptyString) String? phoneNumber,@JsonKey(fromJson: nonEmptyString) String? guardianPhone,@JsonKey(defaultValue: '') String groupName, num balance, num? exactBalance,@JsonKey(fromJson: parseDate) DateTime? dueDate, bool isOverdue
});




}
/// @nodoc
class _$DebtRowCopyWithImpl<$Res>
    implements $DebtRowCopyWith<$Res> {
  _$DebtRowCopyWithImpl(this._self, this._then);

  final DebtRow _self;
  final $Res Function(DebtRow) _then;

/// Create a copy of DebtRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,Object? studentName = null,Object? phoneNumber = freezed,Object? guardianPhone = freezed,Object? groupName = null,Object? balance = null,Object? exactBalance = freezed,Object? dueDate = freezed,Object? isOverdue = null,}) {
  return _then(DebtRow(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,studentName: null == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,guardianPhone: freezed == guardianPhone ? _self.guardianPhone : guardianPhone // ignore: cast_nullable_to_non_nullable
as String?,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as num,exactBalance: freezed == exactBalance ? _self.exactBalance : exactBalance // ignore: cast_nullable_to_non_nullable
as num?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isOverdue: null == isOverdue ? _self.isOverdue : isOverdue // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DebtRow].
extension DebtRowPatterns on DebtRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DebtRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DebtRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DebtRow value)  $default,){
final _that = this;
switch (_that) {
case _DebtRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DebtRow value)?  $default,){
final _that = this;
switch (_that) {
case _DebtRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String studentName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(fromJson: nonEmptyString)  String? guardianPhone, @JsonKey(defaultValue: '')  String groupName,  num balance,  num? exactBalance, @JsonKey(fromJson: parseDate)  DateTime? dueDate,  bool isOverdue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DebtRow() when $default != null:
return $default(_that.studentId,_that.studentName,_that.phoneNumber,_that.guardianPhone,_that.groupName,_that.balance,_that.exactBalance,_that.dueDate,_that.isOverdue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String studentName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(fromJson: nonEmptyString)  String? guardianPhone, @JsonKey(defaultValue: '')  String groupName,  num balance,  num? exactBalance, @JsonKey(fromJson: parseDate)  DateTime? dueDate,  bool isOverdue)  $default,) {final _that = this;
switch (_that) {
case _DebtRow():
return $default(_that.studentId,_that.studentName,_that.phoneNumber,_that.guardianPhone,_that.groupName,_that.balance,_that.exactBalance,_that.dueDate,_that.isOverdue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String studentName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(fromJson: nonEmptyString)  String? guardianPhone, @JsonKey(defaultValue: '')  String groupName,  num balance,  num? exactBalance, @JsonKey(fromJson: parseDate)  DateTime? dueDate,  bool isOverdue)?  $default,) {final _that = this;
switch (_that) {
case _DebtRow() when $default != null:
return $default(_that.studentId,_that.studentName,_that.phoneNumber,_that.guardianPhone,_that.groupName,_that.balance,_that.exactBalance,_that.dueDate,_that.isOverdue);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _DebtRow implements DebtRow {
  const _DebtRow({@JsonKey(defaultValue: 0) required this.studentId, @JsonKey(defaultValue: '') required this.studentName, @JsonKey(fromJson: nonEmptyString) this.phoneNumber, @JsonKey(fromJson: nonEmptyString) this.guardianPhone, @JsonKey(defaultValue: '') required this.groupName, this.balance = 0, this.exactBalance, @JsonKey(fromJson: parseDate) this.dueDate, this.isOverdue = false});
  factory _DebtRow.fromJson(Map<String, dynamic> json) => _$DebtRowFromJson(json);

@override@JsonKey(defaultValue: 0) final  int studentId;
@override@JsonKey(defaultValue: '') final  String studentName;
@override@JsonKey(fromJson: nonEmptyString) final  String? phoneNumber;
/// The first parent's phone.
@override@JsonKey(fromJson: nonEmptyString) final  String? guardianPhone;
/// The course group, or the cohort of a cluster.
@override@JsonKey(defaultValue: '') final  String groupName;
/// What is left to pay: charged minus the discount minus what was paid.
@override@JsonKey() final  num balance;
/// The same before it was rounded to a whole somoni on a transfer; `null` when it was not.
@override final  num? exactBalance;
@override@JsonKey(fromJson: parseDate) final  DateTime? dueDate;
@override@JsonKey() final  bool isOverdue;

/// Create a copy of DebtRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebtRowCopyWith<_DebtRow> get copyWith => __$DebtRowCopyWithImpl<_DebtRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DebtRow&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.studentName, studentName) || other.studentName == studentName)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.guardianPhone, guardianPhone) || other.guardianPhone == guardianPhone)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.exactBalance, exactBalance) || other.exactBalance == exactBalance)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.isOverdue, isOverdue) || other.isOverdue == isOverdue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId,studentName,phoneNumber,guardianPhone,groupName,balance,exactBalance,dueDate,isOverdue);
}

@override
String toString() {
    return 'DebtRow(studentId: $studentId, studentName: $studentName, phoneNumber: $phoneNumber, guardianPhone: $guardianPhone, groupName: $groupName, balance: $balance, exactBalance: $exactBalance, dueDate: $dueDate, isOverdue: $isOverdue)';
}


}

/// @nodoc
abstract mixin class _$DebtRowCopyWith<$Res> implements $DebtRowCopyWith<$Res> {
  factory _$DebtRowCopyWith(_DebtRow value, $Res Function(_DebtRow) _then) = __$DebtRowCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(defaultValue: '') String studentName,@JsonKey(fromJson: nonEmptyString) String? phoneNumber,@JsonKey(fromJson: nonEmptyString) String? guardianPhone,@JsonKey(defaultValue: '') String groupName, num balance, num? exactBalance,@JsonKey(fromJson: parseDate) DateTime? dueDate, bool isOverdue
});




}
/// @nodoc
class __$DebtRowCopyWithImpl<$Res>
    implements _$DebtRowCopyWith<$Res> {
  __$DebtRowCopyWithImpl(this._self, this._then);

  final _DebtRow _self;
  final $Res Function(_DebtRow) _then;

/// Create a copy of DebtRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,Object? studentName = null,Object? phoneNumber = freezed,Object? guardianPhone = freezed,Object? groupName = null,Object? balance = null,Object? exactBalance = freezed,Object? dueDate = freezed,Object? isOverdue = null,}) {
  return _then(_DebtRow(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,studentName: null == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,guardianPhone: freezed == guardianPhone ? _self.guardianPhone : guardianPhone // ignore: cast_nullable_to_non_nullable
as String?,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as num,exactBalance: freezed == exactBalance ? _self.exactBalance : exactBalance // ignore: cast_nullable_to_non_nullable
as num?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isOverdue: null == isOverdue ? _self.isOverdue : isOverdue // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$DebtSummary {

 int get uniqueDebtors; num get totalBalance; int get overdueCount;
/// Create a copy of DebtSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebtSummaryCopyWith<DebtSummary> get copyWith => _$DebtSummaryCopyWithImpl<DebtSummary>(this as DebtSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DebtSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebtSummary&&(identical(other.uniqueDebtors, _this.uniqueDebtors) || other.uniqueDebtors == _this.uniqueDebtors)&&(identical(other.totalBalance, _this.totalBalance) || other.totalBalance == _this.totalBalance)&&(identical(other.overdueCount, _this.overdueCount) || other.overdueCount == _this.overdueCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DebtSummary;
  return Object.hash(runtimeType,_this.uniqueDebtors,_this.totalBalance,_this.overdueCount);
}

@override
String toString() {
  final _this = this as DebtSummary;
  return 'DebtSummary(uniqueDebtors: ${_this.uniqueDebtors}, totalBalance: ${_this.totalBalance}, overdueCount: ${_this.overdueCount})';
}


}

/// @nodoc
abstract mixin class $DebtSummaryCopyWith<$Res>  {
  factory $DebtSummaryCopyWith(DebtSummary value, $Res Function(DebtSummary) _then) = _$DebtSummaryCopyWithImpl;
@useResult
$Res call({
 int uniqueDebtors, num totalBalance, int overdueCount
});




}
/// @nodoc
class _$DebtSummaryCopyWithImpl<$Res>
    implements $DebtSummaryCopyWith<$Res> {
  _$DebtSummaryCopyWithImpl(this._self, this._then);

  final DebtSummary _self;
  final $Res Function(DebtSummary) _then;

/// Create a copy of DebtSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uniqueDebtors = null,Object? totalBalance = null,Object? overdueCount = null,}) {
  return _then(DebtSummary(
uniqueDebtors: null == uniqueDebtors ? _self.uniqueDebtors : uniqueDebtors // ignore: cast_nullable_to_non_nullable
as int,totalBalance: null == totalBalance ? _self.totalBalance : totalBalance // ignore: cast_nullable_to_non_nullable
as num,overdueCount: null == overdueCount ? _self.overdueCount : overdueCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DebtSummary].
extension DebtSummaryPatterns on DebtSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DebtSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DebtSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DebtSummary value)  $default,){
final _that = this;
switch (_that) {
case _DebtSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DebtSummary value)?  $default,){
final _that = this;
switch (_that) {
case _DebtSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int uniqueDebtors,  num totalBalance,  int overdueCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DebtSummary() when $default != null:
return $default(_that.uniqueDebtors,_that.totalBalance,_that.overdueCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int uniqueDebtors,  num totalBalance,  int overdueCount)  $default,) {final _that = this;
switch (_that) {
case _DebtSummary():
return $default(_that.uniqueDebtors,_that.totalBalance,_that.overdueCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int uniqueDebtors,  num totalBalance,  int overdueCount)?  $default,) {final _that = this;
switch (_that) {
case _DebtSummary() when $default != null:
return $default(_that.uniqueDebtors,_that.totalBalance,_that.overdueCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _DebtSummary implements DebtSummary {
  const _DebtSummary({this.uniqueDebtors = 0, this.totalBalance = 0, this.overdueCount = 0});
  factory _DebtSummary.fromJson(Map<String, dynamic> json) => _$DebtSummaryFromJson(json);

@override@JsonKey() final  int uniqueDebtors;
@override@JsonKey() final  num totalBalance;
@override@JsonKey() final  int overdueCount;

/// Create a copy of DebtSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebtSummaryCopyWith<_DebtSummary> get copyWith => __$DebtSummaryCopyWithImpl<_DebtSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DebtSummary&&(identical(other.uniqueDebtors, uniqueDebtors) || other.uniqueDebtors == uniqueDebtors)&&(identical(other.totalBalance, totalBalance) || other.totalBalance == totalBalance)&&(identical(other.overdueCount, overdueCount) || other.overdueCount == overdueCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,uniqueDebtors,totalBalance,overdueCount);
}

@override
String toString() {
    return 'DebtSummary(uniqueDebtors: $uniqueDebtors, totalBalance: $totalBalance, overdueCount: $overdueCount)';
}


}

/// @nodoc
abstract mixin class _$DebtSummaryCopyWith<$Res> implements $DebtSummaryCopyWith<$Res> {
  factory _$DebtSummaryCopyWith(_DebtSummary value, $Res Function(_DebtSummary) _then) = __$DebtSummaryCopyWithImpl;
@override @useResult
$Res call({
 int uniqueDebtors, num totalBalance, int overdueCount
});




}
/// @nodoc
class __$DebtSummaryCopyWithImpl<$Res>
    implements _$DebtSummaryCopyWith<$Res> {
  __$DebtSummaryCopyWithImpl(this._self, this._then);

  final _DebtSummary _self;
  final $Res Function(_DebtSummary) _then;

/// Create a copy of DebtSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uniqueDebtors = null,Object? totalBalance = null,Object? overdueCount = null,}) {
  return _then(_DebtSummary(
uniqueDebtors: null == uniqueDebtors ? _self.uniqueDebtors : uniqueDebtors // ignore: cast_nullable_to_non_nullable
as int,totalBalance: null == totalBalance ? _self.totalBalance : totalBalance // ignore: cast_nullable_to_non_nullable
as num,overdueCount: null == overdueCount ? _self.overdueCount : overdueCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

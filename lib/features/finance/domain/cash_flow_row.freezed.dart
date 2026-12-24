// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_flow_row.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashFlowRow {

/// The id in its own table: a wallet line and a manual transaction may share one.
@JsonKey(defaultValue: 0) int get id; int? get studentId;/// A student's, a mentor's or an employee's name, or the text of a manual line; `null` for a
/// manual line without a description (its category names it then).
@JsonKey(fromJson: nonEmptyString) String? get fullName;@JsonKey(fromJson: nonEmptyString) String? get accountCode;/// Signed: an expense comes negative, a cancellation of an income too.
@JsonKey(defaultValue: 0) num get amount;/// The stable kind of the line (`TopUp`, `ManualExpense`, `Salary`…); the server's `type` is
/// only its caption.
@JsonKey(defaultValue: '') String get typeKey;@JsonKey(fromJson: nonEmptyString) String? get type;@JsonKey(fromJson: nonEmptyString) String? get note;@JsonKey(fromJson: parseDate) DateTime? get createdAt;/// `false`: the line has only a day (a manual transaction), its time is not shown.
@JsonKey(defaultValue: true) bool get hasTime;@JsonKey(fromJson: TransactionCategory.fromValue) TransactionCategory? get category; int? get performedByUserId;@JsonKey(fromJson: nonEmptyString) String? get performedByName;@JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? get paymentMethod;@JsonKey(defaultValue: false) bool get isReversed;/// Only on a cancellation: the id of the operation it cancelled.
 int? get reversesTransactionId;@JsonKey(fromJson: nonEmptyString) String? get reversalReason;@JsonKey(fromJson: nonEmptyString) String? get receiptCode;/// Who paid or got the money; both `null` for a manual line and when the server cannot tell.
@JsonKey(fromJson: CashRecipientType.fromKey) CashRecipientType? get recipientType; int? get recipientId;/// The student's groups and cohorts now: not what the money was for, a top-up goes to the
/// wallet.
@JsonKey(readValue: objectList) List<StudentGroupLink> get groups;/// The record whose history this line has: lines come from several tables, so [id] is not it.
@JsonKey(fromJson: nonEmptyString) String? get auditEntityType; int? get auditEntityId;
/// Create a copy of CashFlowRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashFlowRowCopyWith<CashFlowRow> get copyWith => _$CashFlowRowCopyWithImpl<CashFlowRow>(this as CashFlowRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CashFlowRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashFlowRow&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.accountCode, _this.accountCode) || other.accountCode == _this.accountCode)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.typeKey, _this.typeKey) || other.typeKey == _this.typeKey)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.hasTime, _this.hasTime) || other.hasTime == _this.hasTime)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.performedByUserId, _this.performedByUserId) || other.performedByUserId == _this.performedByUserId)&&(identical(other.performedByName, _this.performedByName) || other.performedByName == _this.performedByName)&&(identical(other.paymentMethod, _this.paymentMethod) || other.paymentMethod == _this.paymentMethod)&&(identical(other.isReversed, _this.isReversed) || other.isReversed == _this.isReversed)&&(identical(other.reversesTransactionId, _this.reversesTransactionId) || other.reversesTransactionId == _this.reversesTransactionId)&&(identical(other.reversalReason, _this.reversalReason) || other.reversalReason == _this.reversalReason)&&(identical(other.receiptCode, _this.receiptCode) || other.receiptCode == _this.receiptCode)&&(identical(other.recipientType, _this.recipientType) || other.recipientType == _this.recipientType)&&(identical(other.recipientId, _this.recipientId) || other.recipientId == _this.recipientId)&&const DeepCollectionEquality().equals(other.groups, _this.groups)&&(identical(other.auditEntityType, _this.auditEntityType) || other.auditEntityType == _this.auditEntityType)&&(identical(other.auditEntityId, _this.auditEntityId) || other.auditEntityId == _this.auditEntityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CashFlowRow;
  return Object.hashAll([runtimeType,_this.id,_this.studentId,_this.fullName,_this.accountCode,_this.amount,_this.typeKey,_this.type,_this.note,_this.createdAt,_this.hasTime,_this.category,_this.performedByUserId,_this.performedByName,_this.paymentMethod,_this.isReversed,_this.reversesTransactionId,_this.reversalReason,_this.receiptCode,_this.recipientType,_this.recipientId,const DeepCollectionEquality().hash(_this.groups),_this.auditEntityType,_this.auditEntityId]);
}

@override
String toString() {
  final _this = this as CashFlowRow;
  return 'CashFlowRow(id: ${_this.id}, studentId: ${_this.studentId}, fullName: ${_this.fullName}, accountCode: ${_this.accountCode}, amount: ${_this.amount}, typeKey: ${_this.typeKey}, type: ${_this.type}, note: ${_this.note}, createdAt: ${_this.createdAt}, hasTime: ${_this.hasTime}, category: ${_this.category}, performedByUserId: ${_this.performedByUserId}, performedByName: ${_this.performedByName}, paymentMethod: ${_this.paymentMethod}, isReversed: ${_this.isReversed}, reversesTransactionId: ${_this.reversesTransactionId}, reversalReason: ${_this.reversalReason}, receiptCode: ${_this.receiptCode}, recipientType: ${_this.recipientType}, recipientId: ${_this.recipientId}, groups: ${_this.groups}, auditEntityType: ${_this.auditEntityType}, auditEntityId: ${_this.auditEntityId})';
}


}

/// @nodoc
abstract mixin class $CashFlowRowCopyWith<$Res>  {
  factory $CashFlowRowCopyWith(CashFlowRow value, $Res Function(CashFlowRow) _then) = _$CashFlowRowCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id, int? studentId,@JsonKey(fromJson: nonEmptyString) String? fullName,@JsonKey(fromJson: nonEmptyString) String? accountCode,@JsonKey(defaultValue: 0) num amount,@JsonKey(defaultValue: '') String typeKey,@JsonKey(fromJson: nonEmptyString) String? type,@JsonKey(fromJson: nonEmptyString) String? note,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(defaultValue: true) bool hasTime,@JsonKey(fromJson: TransactionCategory.fromValue) TransactionCategory? category, int? performedByUserId,@JsonKey(fromJson: nonEmptyString) String? performedByName,@JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? paymentMethod,@JsonKey(defaultValue: false) bool isReversed, int? reversesTransactionId,@JsonKey(fromJson: nonEmptyString) String? reversalReason,@JsonKey(fromJson: nonEmptyString) String? receiptCode,@JsonKey(fromJson: CashRecipientType.fromKey) CashRecipientType? recipientType, int? recipientId,@JsonKey(readValue: objectList) List<StudentGroupLink> groups,@JsonKey(fromJson: nonEmptyString) String? auditEntityType, int? auditEntityId
});




}
/// @nodoc
class _$CashFlowRowCopyWithImpl<$Res>
    implements $CashFlowRowCopyWith<$Res> {
  _$CashFlowRowCopyWithImpl(this._self, this._then);

  final CashFlowRow _self;
  final $Res Function(CashFlowRow) _then;

/// Create a copy of CashFlowRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? studentId = freezed,Object? fullName = freezed,Object? accountCode = freezed,Object? amount = null,Object? typeKey = null,Object? type = freezed,Object? note = freezed,Object? createdAt = freezed,Object? hasTime = null,Object? category = freezed,Object? performedByUserId = freezed,Object? performedByName = freezed,Object? paymentMethod = freezed,Object? isReversed = null,Object? reversesTransactionId = freezed,Object? reversalReason = freezed,Object? receiptCode = freezed,Object? recipientType = freezed,Object? recipientId = freezed,Object? groups = null,Object? auditEntityType = freezed,Object? auditEntityId = freezed,}) {
  return _then(CashFlowRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,accountCode: freezed == accountCode ? _self.accountCode : accountCode // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,typeKey: null == typeKey ? _self.typeKey : typeKey // ignore: cast_nullable_to_non_nullable
as String,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hasTime: null == hasTime ? _self.hasTime : hasTime // ignore: cast_nullable_to_non_nullable
as bool,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TransactionCategory?,performedByUserId: freezed == performedByUserId ? _self.performedByUserId : performedByUserId // ignore: cast_nullable_to_non_nullable
as int?,performedByName: freezed == performedByName ? _self.performedByName : performedByName // ignore: cast_nullable_to_non_nullable
as String?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod?,isReversed: null == isReversed ? _self.isReversed : isReversed // ignore: cast_nullable_to_non_nullable
as bool,reversesTransactionId: freezed == reversesTransactionId ? _self.reversesTransactionId : reversesTransactionId // ignore: cast_nullable_to_non_nullable
as int?,reversalReason: freezed == reversalReason ? _self.reversalReason : reversalReason // ignore: cast_nullable_to_non_nullable
as String?,receiptCode: freezed == receiptCode ? _self.receiptCode : receiptCode // ignore: cast_nullable_to_non_nullable
as String?,recipientType: freezed == recipientType ? _self.recipientType : recipientType // ignore: cast_nullable_to_non_nullable
as CashRecipientType?,recipientId: freezed == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as int?,groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<StudentGroupLink>,auditEntityType: freezed == auditEntityType ? _self.auditEntityType : auditEntityType // ignore: cast_nullable_to_non_nullable
as String?,auditEntityId: freezed == auditEntityId ? _self.auditEntityId : auditEntityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [CashFlowRow].
extension CashFlowRowPatterns on CashFlowRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CashFlowRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CashFlowRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CashFlowRow value)  $default,){
final _that = this;
switch (_that) {
case _CashFlowRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CashFlowRow value)?  $default,){
final _that = this;
switch (_that) {
case _CashFlowRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? fullName, @JsonKey(fromJson: nonEmptyString)  String? accountCode, @JsonKey(defaultValue: 0)  num amount, @JsonKey(defaultValue: '')  String typeKey, @JsonKey(fromJson: nonEmptyString)  String? type, @JsonKey(fromJson: nonEmptyString)  String? note, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(defaultValue: true)  bool hasTime, @JsonKey(fromJson: TransactionCategory.fromValue)  TransactionCategory? category,  int? performedByUserId, @JsonKey(fromJson: nonEmptyString)  String? performedByName, @JsonKey(fromJson: PaymentMethod.fromValue)  PaymentMethod? paymentMethod, @JsonKey(defaultValue: false)  bool isReversed,  int? reversesTransactionId, @JsonKey(fromJson: nonEmptyString)  String? reversalReason, @JsonKey(fromJson: nonEmptyString)  String? receiptCode, @JsonKey(fromJson: CashRecipientType.fromKey)  CashRecipientType? recipientType,  int? recipientId, @JsonKey(readValue: objectList)  List<StudentGroupLink> groups, @JsonKey(fromJson: nonEmptyString)  String? auditEntityType,  int? auditEntityId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CashFlowRow() when $default != null:
return $default(_that.id,_that.studentId,_that.fullName,_that.accountCode,_that.amount,_that.typeKey,_that.type,_that.note,_that.createdAt,_that.hasTime,_that.category,_that.performedByUserId,_that.performedByName,_that.paymentMethod,_that.isReversed,_that.reversesTransactionId,_that.reversalReason,_that.receiptCode,_that.recipientType,_that.recipientId,_that.groups,_that.auditEntityType,_that.auditEntityId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? fullName, @JsonKey(fromJson: nonEmptyString)  String? accountCode, @JsonKey(defaultValue: 0)  num amount, @JsonKey(defaultValue: '')  String typeKey, @JsonKey(fromJson: nonEmptyString)  String? type, @JsonKey(fromJson: nonEmptyString)  String? note, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(defaultValue: true)  bool hasTime, @JsonKey(fromJson: TransactionCategory.fromValue)  TransactionCategory? category,  int? performedByUserId, @JsonKey(fromJson: nonEmptyString)  String? performedByName, @JsonKey(fromJson: PaymentMethod.fromValue)  PaymentMethod? paymentMethod, @JsonKey(defaultValue: false)  bool isReversed,  int? reversesTransactionId, @JsonKey(fromJson: nonEmptyString)  String? reversalReason, @JsonKey(fromJson: nonEmptyString)  String? receiptCode, @JsonKey(fromJson: CashRecipientType.fromKey)  CashRecipientType? recipientType,  int? recipientId, @JsonKey(readValue: objectList)  List<StudentGroupLink> groups, @JsonKey(fromJson: nonEmptyString)  String? auditEntityType,  int? auditEntityId)  $default,) {final _that = this;
switch (_that) {
case _CashFlowRow():
return $default(_that.id,_that.studentId,_that.fullName,_that.accountCode,_that.amount,_that.typeKey,_that.type,_that.note,_that.createdAt,_that.hasTime,_that.category,_that.performedByUserId,_that.performedByName,_that.paymentMethod,_that.isReversed,_that.reversesTransactionId,_that.reversalReason,_that.receiptCode,_that.recipientType,_that.recipientId,_that.groups,_that.auditEntityType,_that.auditEntityId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? fullName, @JsonKey(fromJson: nonEmptyString)  String? accountCode, @JsonKey(defaultValue: 0)  num amount, @JsonKey(defaultValue: '')  String typeKey, @JsonKey(fromJson: nonEmptyString)  String? type, @JsonKey(fromJson: nonEmptyString)  String? note, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(defaultValue: true)  bool hasTime, @JsonKey(fromJson: TransactionCategory.fromValue)  TransactionCategory? category,  int? performedByUserId, @JsonKey(fromJson: nonEmptyString)  String? performedByName, @JsonKey(fromJson: PaymentMethod.fromValue)  PaymentMethod? paymentMethod, @JsonKey(defaultValue: false)  bool isReversed,  int? reversesTransactionId, @JsonKey(fromJson: nonEmptyString)  String? reversalReason, @JsonKey(fromJson: nonEmptyString)  String? receiptCode, @JsonKey(fromJson: CashRecipientType.fromKey)  CashRecipientType? recipientType,  int? recipientId, @JsonKey(readValue: objectList)  List<StudentGroupLink> groups, @JsonKey(fromJson: nonEmptyString)  String? auditEntityType,  int? auditEntityId)?  $default,) {final _that = this;
switch (_that) {
case _CashFlowRow() when $default != null:
return $default(_that.id,_that.studentId,_that.fullName,_that.accountCode,_that.amount,_that.typeKey,_that.type,_that.note,_that.createdAt,_that.hasTime,_that.category,_that.performedByUserId,_that.performedByName,_that.paymentMethod,_that.isReversed,_that.reversesTransactionId,_that.reversalReason,_that.receiptCode,_that.recipientType,_that.recipientId,_that.groups,_that.auditEntityType,_that.auditEntityId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CashFlowRow extends CashFlowRow {
  const _CashFlowRow({@JsonKey(defaultValue: 0) required this.id, this.studentId, @JsonKey(fromJson: nonEmptyString) this.fullName, @JsonKey(fromJson: nonEmptyString) this.accountCode, @JsonKey(defaultValue: 0) required this.amount, @JsonKey(defaultValue: '') required this.typeKey, @JsonKey(fromJson: nonEmptyString) this.type, @JsonKey(fromJson: nonEmptyString) this.note, @JsonKey(fromJson: parseDate) this.createdAt, @JsonKey(defaultValue: true) required this.hasTime, @JsonKey(fromJson: TransactionCategory.fromValue) this.category, this.performedByUserId, @JsonKey(fromJson: nonEmptyString) this.performedByName, @JsonKey(fromJson: PaymentMethod.fromValue) this.paymentMethod, @JsonKey(defaultValue: false) required this.isReversed, this.reversesTransactionId, @JsonKey(fromJson: nonEmptyString) this.reversalReason, @JsonKey(fromJson: nonEmptyString) this.receiptCode, @JsonKey(fromJson: CashRecipientType.fromKey) this.recipientType, this.recipientId, @JsonKey(readValue: objectList)  List<StudentGroupLink> groups = const <StudentGroupLink>[], @JsonKey(fromJson: nonEmptyString) this.auditEntityType, this.auditEntityId}): _groups = groups,super._();
  factory _CashFlowRow.fromJson(Map<String, dynamic> json) => _$CashFlowRowFromJson(json);

/// The id in its own table: a wallet line and a manual transaction may share one.
@override@JsonKey(defaultValue: 0) final  int id;
@override final  int? studentId;
/// A student's, a mentor's or an employee's name, or the text of a manual line; `null` for a
/// manual line without a description (its category names it then).
@override@JsonKey(fromJson: nonEmptyString) final  String? fullName;
@override@JsonKey(fromJson: nonEmptyString) final  String? accountCode;
/// Signed: an expense comes negative, a cancellation of an income too.
@override@JsonKey(defaultValue: 0) final  num amount;
/// The stable kind of the line (`TopUp`, `ManualExpense`, `Salary`…); the server's `type` is
/// only its caption.
@override@JsonKey(defaultValue: '') final  String typeKey;
@override@JsonKey(fromJson: nonEmptyString) final  String? type;
@override@JsonKey(fromJson: nonEmptyString) final  String? note;
@override@JsonKey(fromJson: parseDate) final  DateTime? createdAt;
/// `false`: the line has only a day (a manual transaction), its time is not shown.
@override@JsonKey(defaultValue: true) final  bool hasTime;
@override@JsonKey(fromJson: TransactionCategory.fromValue) final  TransactionCategory? category;
@override final  int? performedByUserId;
@override@JsonKey(fromJson: nonEmptyString) final  String? performedByName;
@override@JsonKey(fromJson: PaymentMethod.fromValue) final  PaymentMethod? paymentMethod;
@override@JsonKey(defaultValue: false) final  bool isReversed;
/// Only on a cancellation: the id of the operation it cancelled.
@override final  int? reversesTransactionId;
@override@JsonKey(fromJson: nonEmptyString) final  String? reversalReason;
@override@JsonKey(fromJson: nonEmptyString) final  String? receiptCode;
/// Who paid or got the money; both `null` for a manual line and when the server cannot tell.
@override@JsonKey(fromJson: CashRecipientType.fromKey) final  CashRecipientType? recipientType;
@override final  int? recipientId;
/// The student's groups and cohorts now: not what the money was for, a top-up goes to the
/// wallet.
 final  List<StudentGroupLink> _groups;
/// The student's groups and cohorts now: not what the money was for, a top-up goes to the
/// wallet.
@override@JsonKey(readValue: objectList) List<StudentGroupLink> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}

/// The record whose history this line has: lines come from several tables, so [id] is not it.
@override@JsonKey(fromJson: nonEmptyString) final  String? auditEntityType;
@override final  int? auditEntityId;

/// Create a copy of CashFlowRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashFlowRowCopyWith<_CashFlowRow> get copyWith => __$CashFlowRowCopyWithImpl<_CashFlowRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashFlowRow&&(identical(other.id, id) || other.id == id)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.accountCode, accountCode) || other.accountCode == accountCode)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.typeKey, typeKey) || other.typeKey == typeKey)&&(identical(other.type, type) || other.type == type)&&(identical(other.note, note) || other.note == note)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.hasTime, hasTime) || other.hasTime == hasTime)&&(identical(other.category, category) || other.category == category)&&(identical(other.performedByUserId, performedByUserId) || other.performedByUserId == performedByUserId)&&(identical(other.performedByName, performedByName) || other.performedByName == performedByName)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.isReversed, isReversed) || other.isReversed == isReversed)&&(identical(other.reversesTransactionId, reversesTransactionId) || other.reversesTransactionId == reversesTransactionId)&&(identical(other.reversalReason, reversalReason) || other.reversalReason == reversalReason)&&(identical(other.receiptCode, receiptCode) || other.receiptCode == receiptCode)&&(identical(other.recipientType, recipientType) || other.recipientType == recipientType)&&(identical(other.recipientId, recipientId) || other.recipientId == recipientId)&&const DeepCollectionEquality().equals(other.groups, _groups)&&(identical(other.auditEntityType, auditEntityType) || other.auditEntityType == auditEntityType)&&(identical(other.auditEntityId, auditEntityId) || other.auditEntityId == auditEntityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,studentId,fullName,accountCode,amount,typeKey,type,note,createdAt,hasTime,category,performedByUserId,performedByName,paymentMethod,isReversed,reversesTransactionId,reversalReason,receiptCode,recipientType,recipientId,const DeepCollectionEquality().hash(_groups),auditEntityType,auditEntityId]);
}

@override
String toString() {
    return 'CashFlowRow(id: $id, studentId: $studentId, fullName: $fullName, accountCode: $accountCode, amount: $amount, typeKey: $typeKey, type: $type, note: $note, createdAt: $createdAt, hasTime: $hasTime, category: $category, performedByUserId: $performedByUserId, performedByName: $performedByName, paymentMethod: $paymentMethod, isReversed: $isReversed, reversesTransactionId: $reversesTransactionId, reversalReason: $reversalReason, receiptCode: $receiptCode, recipientType: $recipientType, recipientId: $recipientId, groups: $groups, auditEntityType: $auditEntityType, auditEntityId: $auditEntityId)';
}


}

/// @nodoc
abstract mixin class _$CashFlowRowCopyWith<$Res> implements $CashFlowRowCopyWith<$Res> {
  factory _$CashFlowRowCopyWith(_CashFlowRow value, $Res Function(_CashFlowRow) _then) = __$CashFlowRowCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id, int? studentId,@JsonKey(fromJson: nonEmptyString) String? fullName,@JsonKey(fromJson: nonEmptyString) String? accountCode,@JsonKey(defaultValue: 0) num amount,@JsonKey(defaultValue: '') String typeKey,@JsonKey(fromJson: nonEmptyString) String? type,@JsonKey(fromJson: nonEmptyString) String? note,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(defaultValue: true) bool hasTime,@JsonKey(fromJson: TransactionCategory.fromValue) TransactionCategory? category, int? performedByUserId,@JsonKey(fromJson: nonEmptyString) String? performedByName,@JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? paymentMethod,@JsonKey(defaultValue: false) bool isReversed, int? reversesTransactionId,@JsonKey(fromJson: nonEmptyString) String? reversalReason,@JsonKey(fromJson: nonEmptyString) String? receiptCode,@JsonKey(fromJson: CashRecipientType.fromKey) CashRecipientType? recipientType, int? recipientId,@JsonKey(readValue: objectList) List<StudentGroupLink> groups,@JsonKey(fromJson: nonEmptyString) String? auditEntityType, int? auditEntityId
});




}
/// @nodoc
class __$CashFlowRowCopyWithImpl<$Res>
    implements _$CashFlowRowCopyWith<$Res> {
  __$CashFlowRowCopyWithImpl(this._self, this._then);

  final _CashFlowRow _self;
  final $Res Function(_CashFlowRow) _then;

/// Create a copy of CashFlowRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? studentId = freezed,Object? fullName = freezed,Object? accountCode = freezed,Object? amount = null,Object? typeKey = null,Object? type = freezed,Object? note = freezed,Object? createdAt = freezed,Object? hasTime = null,Object? category = freezed,Object? performedByUserId = freezed,Object? performedByName = freezed,Object? paymentMethod = freezed,Object? isReversed = null,Object? reversesTransactionId = freezed,Object? reversalReason = freezed,Object? receiptCode = freezed,Object? recipientType = freezed,Object? recipientId = freezed,Object? groups = null,Object? auditEntityType = freezed,Object? auditEntityId = freezed,}) {
  return _then(_CashFlowRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,accountCode: freezed == accountCode ? _self.accountCode : accountCode // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,typeKey: null == typeKey ? _self.typeKey : typeKey // ignore: cast_nullable_to_non_nullable
as String,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hasTime: null == hasTime ? _self.hasTime : hasTime // ignore: cast_nullable_to_non_nullable
as bool,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TransactionCategory?,performedByUserId: freezed == performedByUserId ? _self.performedByUserId : performedByUserId // ignore: cast_nullable_to_non_nullable
as int?,performedByName: freezed == performedByName ? _self.performedByName : performedByName // ignore: cast_nullable_to_non_nullable
as String?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod?,isReversed: null == isReversed ? _self.isReversed : isReversed // ignore: cast_nullable_to_non_nullable
as bool,reversesTransactionId: freezed == reversesTransactionId ? _self.reversesTransactionId : reversesTransactionId // ignore: cast_nullable_to_non_nullable
as int?,reversalReason: freezed == reversalReason ? _self.reversalReason : reversalReason // ignore: cast_nullable_to_non_nullable
as String?,receiptCode: freezed == receiptCode ? _self.receiptCode : receiptCode // ignore: cast_nullable_to_non_nullable
as String?,recipientType: freezed == recipientType ? _self.recipientType : recipientType // ignore: cast_nullable_to_non_nullable
as CashRecipientType?,recipientId: freezed == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as int?,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<StudentGroupLink>,auditEntityType: freezed == auditEntityType ? _self.auditEntityType : auditEntityType // ignore: cast_nullable_to_non_nullable
as String?,auditEntityId: freezed == auditEntityId ? _self.auditEntityId : auditEntityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_payment_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudentPaymentSummary {

@JsonKey(fromJson: parseDate) DateTime? get dueDate;/// `totals.isOverdue` in the response.
@JsonKey(readValue: _readTotalsOverdue) bool get isOverdue; num get previousDebt; num get totalDue;@JsonKey(readValue: objectList) List<StudentPaymentItem> get items;/// The unpaid months before this one, oldest first; their [StudentPaymentItem.balance] add up
/// to [previousDebt].
@JsonKey(readValue: objectList) List<StudentPaymentItem> get previousDebtItems;
/// Create a copy of StudentPaymentSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentPaymentSummaryCopyWith<StudentPaymentSummary> get copyWith => _$StudentPaymentSummaryCopyWithImpl<StudentPaymentSummary>(this as StudentPaymentSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudentPaymentSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentPaymentSummary&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.isOverdue, _this.isOverdue) || other.isOverdue == _this.isOverdue)&&(identical(other.previousDebt, _this.previousDebt) || other.previousDebt == _this.previousDebt)&&(identical(other.totalDue, _this.totalDue) || other.totalDue == _this.totalDue)&&const DeepCollectionEquality().equals(other.items, _this.items)&&const DeepCollectionEquality().equals(other.previousDebtItems, _this.previousDebtItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudentPaymentSummary;
  return Object.hash(runtimeType,_this.dueDate,_this.isOverdue,_this.previousDebt,_this.totalDue,const DeepCollectionEquality().hash(_this.items),const DeepCollectionEquality().hash(_this.previousDebtItems));
}

@override
String toString() {
  final _this = this as StudentPaymentSummary;
  return 'StudentPaymentSummary(dueDate: ${_this.dueDate}, isOverdue: ${_this.isOverdue}, previousDebt: ${_this.previousDebt}, totalDue: ${_this.totalDue}, items: ${_this.items}, previousDebtItems: ${_this.previousDebtItems})';
}


}

/// @nodoc
abstract mixin class $StudentPaymentSummaryCopyWith<$Res>  {
  factory $StudentPaymentSummaryCopyWith(StudentPaymentSummary value, $Res Function(StudentPaymentSummary) _then) = _$StudentPaymentSummaryCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? dueDate,@JsonKey(readValue: _readTotalsOverdue) bool isOverdue, num previousDebt, num totalDue,@JsonKey(readValue: objectList) List<StudentPaymentItem> items,@JsonKey(readValue: objectList) List<StudentPaymentItem> previousDebtItems
});




}
/// @nodoc
class _$StudentPaymentSummaryCopyWithImpl<$Res>
    implements $StudentPaymentSummaryCopyWith<$Res> {
  _$StudentPaymentSummaryCopyWithImpl(this._self, this._then);

  final StudentPaymentSummary _self;
  final $Res Function(StudentPaymentSummary) _then;

/// Create a copy of StudentPaymentSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dueDate = freezed,Object? isOverdue = null,Object? previousDebt = null,Object? totalDue = null,Object? items = null,Object? previousDebtItems = null,}) {
  return _then(StudentPaymentSummary(
dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isOverdue: null == isOverdue ? _self.isOverdue : isOverdue // ignore: cast_nullable_to_non_nullable
as bool,previousDebt: null == previousDebt ? _self.previousDebt : previousDebt // ignore: cast_nullable_to_non_nullable
as num,totalDue: null == totalDue ? _self.totalDue : totalDue // ignore: cast_nullable_to_non_nullable
as num,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<StudentPaymentItem>,previousDebtItems: null == previousDebtItems ? _self.previousDebtItems : previousDebtItems // ignore: cast_nullable_to_non_nullable
as List<StudentPaymentItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentPaymentSummary].
extension StudentPaymentSummaryPatterns on StudentPaymentSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentPaymentSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentPaymentSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentPaymentSummary value)  $default,){
final _that = this;
switch (_that) {
case _StudentPaymentSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentPaymentSummary value)?  $default,){
final _that = this;
switch (_that) {
case _StudentPaymentSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? dueDate, @JsonKey(readValue: _readTotalsOverdue)  bool isOverdue,  num previousDebt,  num totalDue, @JsonKey(readValue: objectList)  List<StudentPaymentItem> items, @JsonKey(readValue: objectList)  List<StudentPaymentItem> previousDebtItems)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentPaymentSummary() when $default != null:
return $default(_that.dueDate,_that.isOverdue,_that.previousDebt,_that.totalDue,_that.items,_that.previousDebtItems);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? dueDate, @JsonKey(readValue: _readTotalsOverdue)  bool isOverdue,  num previousDebt,  num totalDue, @JsonKey(readValue: objectList)  List<StudentPaymentItem> items, @JsonKey(readValue: objectList)  List<StudentPaymentItem> previousDebtItems)  $default,) {final _that = this;
switch (_that) {
case _StudentPaymentSummary():
return $default(_that.dueDate,_that.isOverdue,_that.previousDebt,_that.totalDue,_that.items,_that.previousDebtItems);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: parseDate)  DateTime? dueDate, @JsonKey(readValue: _readTotalsOverdue)  bool isOverdue,  num previousDebt,  num totalDue, @JsonKey(readValue: objectList)  List<StudentPaymentItem> items, @JsonKey(readValue: objectList)  List<StudentPaymentItem> previousDebtItems)?  $default,) {final _that = this;
switch (_that) {
case _StudentPaymentSummary() when $default != null:
return $default(_that.dueDate,_that.isOverdue,_that.previousDebt,_that.totalDue,_that.items,_that.previousDebtItems);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StudentPaymentSummary implements StudentPaymentSummary {
  const _StudentPaymentSummary({@JsonKey(fromJson: parseDate) this.dueDate, @JsonKey(readValue: _readTotalsOverdue) this.isOverdue = false, this.previousDebt = 0, this.totalDue = 0, @JsonKey(readValue: objectList)  List<StudentPaymentItem> items = const [], @JsonKey(readValue: objectList)  List<StudentPaymentItem> previousDebtItems = const []}): _items = items,_previousDebtItems = previousDebtItems;
  factory _StudentPaymentSummary.fromJson(Map<String, dynamic> json) => _$StudentPaymentSummaryFromJson(json);

@override@JsonKey(fromJson: parseDate) final  DateTime? dueDate;
/// `totals.isOverdue` in the response.
@override@JsonKey(readValue: _readTotalsOverdue) final  bool isOverdue;
@override@JsonKey() final  num previousDebt;
@override@JsonKey() final  num totalDue;
 final  List<StudentPaymentItem> _items;
@override@JsonKey(readValue: objectList) List<StudentPaymentItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// The unpaid months before this one, oldest first; their [StudentPaymentItem.balance] add up
/// to [previousDebt].
 final  List<StudentPaymentItem> _previousDebtItems;
/// The unpaid months before this one, oldest first; their [StudentPaymentItem.balance] add up
/// to [previousDebt].
@override@JsonKey(readValue: objectList) List<StudentPaymentItem> get previousDebtItems {
  if (_previousDebtItems is EqualUnmodifiableListView) return _previousDebtItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_previousDebtItems);
}


/// Create a copy of StudentPaymentSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentPaymentSummaryCopyWith<_StudentPaymentSummary> get copyWith => __$StudentPaymentSummaryCopyWithImpl<_StudentPaymentSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentPaymentSummary&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.isOverdue, isOverdue) || other.isOverdue == isOverdue)&&(identical(other.previousDebt, previousDebt) || other.previousDebt == previousDebt)&&(identical(other.totalDue, totalDue) || other.totalDue == totalDue)&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.previousDebtItems, _previousDebtItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dueDate,isOverdue,previousDebt,totalDue,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_previousDebtItems));
}

@override
String toString() {
    return 'StudentPaymentSummary(dueDate: $dueDate, isOverdue: $isOverdue, previousDebt: $previousDebt, totalDue: $totalDue, items: $items, previousDebtItems: $previousDebtItems)';
}


}

/// @nodoc
abstract mixin class _$StudentPaymentSummaryCopyWith<$Res> implements $StudentPaymentSummaryCopyWith<$Res> {
  factory _$StudentPaymentSummaryCopyWith(_StudentPaymentSummary value, $Res Function(_StudentPaymentSummary) _then) = __$StudentPaymentSummaryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? dueDate,@JsonKey(readValue: _readTotalsOverdue) bool isOverdue, num previousDebt, num totalDue,@JsonKey(readValue: objectList) List<StudentPaymentItem> items,@JsonKey(readValue: objectList) List<StudentPaymentItem> previousDebtItems
});




}
/// @nodoc
class __$StudentPaymentSummaryCopyWithImpl<$Res>
    implements _$StudentPaymentSummaryCopyWith<$Res> {
  __$StudentPaymentSummaryCopyWithImpl(this._self, this._then);

  final _StudentPaymentSummary _self;
  final $Res Function(_StudentPaymentSummary) _then;

/// Create a copy of StudentPaymentSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dueDate = freezed,Object? isOverdue = null,Object? previousDebt = null,Object? totalDue = null,Object? items = null,Object? previousDebtItems = null,}) {
  return _then(_StudentPaymentSummary(
dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isOverdue: null == isOverdue ? _self.isOverdue : isOverdue // ignore: cast_nullable_to_non_nullable
as bool,previousDebt: null == previousDebt ? _self.previousDebt : previousDebt // ignore: cast_nullable_to_non_nullable
as num,totalDue: null == totalDue ? _self.totalDue : totalDue // ignore: cast_nullable_to_non_nullable
as num,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<StudentPaymentItem>,previousDebtItems: null == previousDebtItems ? _self._previousDebtItems : previousDebtItems // ignore: cast_nullable_to_non_nullable
as List<StudentPaymentItem>,
  ));
}


}


/// @nodoc
mixin _$StudentPaymentItem {

@JsonKey(defaultValue: '') String get groupName;@JsonKey(defaultValue: 0) num get originalAmount;@JsonKey(defaultValue: 0) num get discountAmount;@JsonKey(defaultValue: 0) num get paidAmount;/// What was charged for the month (since 2026-11-27): less than [netAmount] for a first month
/// joined late or after a transfer. `null` from an older server.
 num? get amount;/// What is still to pay for the month (`amount - paidAmount`); `0` once paid.
@JsonKey(defaultValue: 0) num get balance; int? get groupId; int? get clusterGroupId; bool get isCluster;@JsonKey(fromJson: parseDate) DateTime? get dueDate; bool get isOverdue;/// The days the charge is for (since 2026-12-21); [periodEnd] is the day the next period
/// starts. They tell two charges of one group in one month apart. `null`: not charged yet.
@JsonKey(fromJson: parseDate) DateTime? get periodStart;@JsonKey(fromJson: parseDate) DateTime? get periodEnd;/// The month of the charge (since 2026-12-02); `null` from an older server.
 int? get year; int? get month;/// The unpaid month's id, for forgiving it (`POST /api/DebtWriteOffs`); `null` from an older
/// server.
 int? get cycleId;/// The same for a month of a cluster group; a row has one of the two.
 int? get clusterCycleId;/// The server allows forgiving this month: unpaid, no money moved, the group over or the
/// student gone from it (`nizom-docs/api/debt-write-offs.md`).
 bool get canWriteOff;
/// Create a copy of StudentPaymentItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentPaymentItemCopyWith<StudentPaymentItem> get copyWith => _$StudentPaymentItemCopyWithImpl<StudentPaymentItem>(this as StudentPaymentItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudentPaymentItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentPaymentItem&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.originalAmount, _this.originalAmount) || other.originalAmount == _this.originalAmount)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.paidAmount, _this.paidAmount) || other.paidAmount == _this.paidAmount)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.balance, _this.balance) || other.balance == _this.balance)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.clusterGroupId, _this.clusterGroupId) || other.clusterGroupId == _this.clusterGroupId)&&(identical(other.isCluster, _this.isCluster) || other.isCluster == _this.isCluster)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.isOverdue, _this.isOverdue) || other.isOverdue == _this.isOverdue)&&(identical(other.periodStart, _this.periodStart) || other.periodStart == _this.periodStart)&&(identical(other.periodEnd, _this.periodEnd) || other.periodEnd == _this.periodEnd)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.cycleId, _this.cycleId) || other.cycleId == _this.cycleId)&&(identical(other.clusterCycleId, _this.clusterCycleId) || other.clusterCycleId == _this.clusterCycleId)&&(identical(other.canWriteOff, _this.canWriteOff) || other.canWriteOff == _this.canWriteOff));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudentPaymentItem;
  return Object.hash(runtimeType,_this.groupName,_this.originalAmount,_this.discountAmount,_this.paidAmount,_this.amount,_this.balance,_this.groupId,_this.clusterGroupId,_this.isCluster,_this.dueDate,_this.isOverdue,_this.periodStart,_this.periodEnd,_this.year,_this.month,_this.cycleId,_this.clusterCycleId,_this.canWriteOff);
}

@override
String toString() {
  final _this = this as StudentPaymentItem;
  return 'StudentPaymentItem(groupName: ${_this.groupName}, originalAmount: ${_this.originalAmount}, discountAmount: ${_this.discountAmount}, paidAmount: ${_this.paidAmount}, amount: ${_this.amount}, balance: ${_this.balance}, groupId: ${_this.groupId}, clusterGroupId: ${_this.clusterGroupId}, isCluster: ${_this.isCluster}, dueDate: ${_this.dueDate}, isOverdue: ${_this.isOverdue}, periodStart: ${_this.periodStart}, periodEnd: ${_this.periodEnd}, year: ${_this.year}, month: ${_this.month}, cycleId: ${_this.cycleId}, clusterCycleId: ${_this.clusterCycleId}, canWriteOff: ${_this.canWriteOff})';
}


}

/// @nodoc
abstract mixin class $StudentPaymentItemCopyWith<$Res>  {
  factory $StudentPaymentItemCopyWith(StudentPaymentItem value, $Res Function(StudentPaymentItem) _then) = _$StudentPaymentItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: 0) num originalAmount,@JsonKey(defaultValue: 0) num discountAmount,@JsonKey(defaultValue: 0) num paidAmount, num? amount,@JsonKey(defaultValue: 0) num balance, int? groupId, int? clusterGroupId, bool isCluster,@JsonKey(fromJson: parseDate) DateTime? dueDate, bool isOverdue,@JsonKey(fromJson: parseDate) DateTime? periodStart,@JsonKey(fromJson: parseDate) DateTime? periodEnd, int? year, int? month, int? cycleId, int? clusterCycleId, bool canWriteOff
});




}
/// @nodoc
class _$StudentPaymentItemCopyWithImpl<$Res>
    implements $StudentPaymentItemCopyWith<$Res> {
  _$StudentPaymentItemCopyWithImpl(this._self, this._then);

  final StudentPaymentItem _self;
  final $Res Function(StudentPaymentItem) _then;

/// Create a copy of StudentPaymentItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groupName = null,Object? originalAmount = null,Object? discountAmount = null,Object? paidAmount = null,Object? amount = freezed,Object? balance = null,Object? groupId = freezed,Object? clusterGroupId = freezed,Object? isCluster = null,Object? dueDate = freezed,Object? isOverdue = null,Object? periodStart = freezed,Object? periodEnd = freezed,Object? year = freezed,Object? month = freezed,Object? cycleId = freezed,Object? clusterCycleId = freezed,Object? canWriteOff = null,}) {
  return _then(StudentPaymentItem(
groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,originalAmount: null == originalAmount ? _self.originalAmount : originalAmount // ignore: cast_nullable_to_non_nullable
as num,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num,paidAmount: null == paidAmount ? _self.paidAmount : paidAmount // ignore: cast_nullable_to_non_nullable
as num,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num?,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as num,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,isCluster: null == isCluster ? _self.isCluster : isCluster // ignore: cast_nullable_to_non_nullable
as bool,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isOverdue: null == isOverdue ? _self.isOverdue : isOverdue // ignore: cast_nullable_to_non_nullable
as bool,periodStart: freezed == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,periodEnd: freezed == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int?,cycleId: freezed == cycleId ? _self.cycleId : cycleId // ignore: cast_nullable_to_non_nullable
as int?,clusterCycleId: freezed == clusterCycleId ? _self.clusterCycleId : clusterCycleId // ignore: cast_nullable_to_non_nullable
as int?,canWriteOff: null == canWriteOff ? _self.canWriteOff : canWriteOff // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentPaymentItem].
extension StudentPaymentItemPatterns on StudentPaymentItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentPaymentItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentPaymentItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentPaymentItem value)  $default,){
final _that = this;
switch (_that) {
case _StudentPaymentItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentPaymentItem value)?  $default,){
final _that = this;
switch (_that) {
case _StudentPaymentItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: 0)  num originalAmount, @JsonKey(defaultValue: 0)  num discountAmount, @JsonKey(defaultValue: 0)  num paidAmount,  num? amount, @JsonKey(defaultValue: 0)  num balance,  int? groupId,  int? clusterGroupId,  bool isCluster, @JsonKey(fromJson: parseDate)  DateTime? dueDate,  bool isOverdue, @JsonKey(fromJson: parseDate)  DateTime? periodStart, @JsonKey(fromJson: parseDate)  DateTime? periodEnd,  int? year,  int? month,  int? cycleId,  int? clusterCycleId,  bool canWriteOff)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentPaymentItem() when $default != null:
return $default(_that.groupName,_that.originalAmount,_that.discountAmount,_that.paidAmount,_that.amount,_that.balance,_that.groupId,_that.clusterGroupId,_that.isCluster,_that.dueDate,_that.isOverdue,_that.periodStart,_that.periodEnd,_that.year,_that.month,_that.cycleId,_that.clusterCycleId,_that.canWriteOff);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: 0)  num originalAmount, @JsonKey(defaultValue: 0)  num discountAmount, @JsonKey(defaultValue: 0)  num paidAmount,  num? amount, @JsonKey(defaultValue: 0)  num balance,  int? groupId,  int? clusterGroupId,  bool isCluster, @JsonKey(fromJson: parseDate)  DateTime? dueDate,  bool isOverdue, @JsonKey(fromJson: parseDate)  DateTime? periodStart, @JsonKey(fromJson: parseDate)  DateTime? periodEnd,  int? year,  int? month,  int? cycleId,  int? clusterCycleId,  bool canWriteOff)  $default,) {final _that = this;
switch (_that) {
case _StudentPaymentItem():
return $default(_that.groupName,_that.originalAmount,_that.discountAmount,_that.paidAmount,_that.amount,_that.balance,_that.groupId,_that.clusterGroupId,_that.isCluster,_that.dueDate,_that.isOverdue,_that.periodStart,_that.periodEnd,_that.year,_that.month,_that.cycleId,_that.clusterCycleId,_that.canWriteOff);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: 0)  num originalAmount, @JsonKey(defaultValue: 0)  num discountAmount, @JsonKey(defaultValue: 0)  num paidAmount,  num? amount, @JsonKey(defaultValue: 0)  num balance,  int? groupId,  int? clusterGroupId,  bool isCluster, @JsonKey(fromJson: parseDate)  DateTime? dueDate,  bool isOverdue, @JsonKey(fromJson: parseDate)  DateTime? periodStart, @JsonKey(fromJson: parseDate)  DateTime? periodEnd,  int? year,  int? month,  int? cycleId,  int? clusterCycleId,  bool canWriteOff)?  $default,) {final _that = this;
switch (_that) {
case _StudentPaymentItem() when $default != null:
return $default(_that.groupName,_that.originalAmount,_that.discountAmount,_that.paidAmount,_that.amount,_that.balance,_that.groupId,_that.clusterGroupId,_that.isCluster,_that.dueDate,_that.isOverdue,_that.periodStart,_that.periodEnd,_that.year,_that.month,_that.cycleId,_that.clusterCycleId,_that.canWriteOff);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StudentPaymentItem extends StudentPaymentItem {
  const _StudentPaymentItem({@JsonKey(defaultValue: '') required this.groupName, @JsonKey(defaultValue: 0) required this.originalAmount, @JsonKey(defaultValue: 0) required this.discountAmount, @JsonKey(defaultValue: 0) required this.paidAmount, this.amount, @JsonKey(defaultValue: 0) required this.balance, this.groupId, this.clusterGroupId, this.isCluster = false, @JsonKey(fromJson: parseDate) this.dueDate, this.isOverdue = false, @JsonKey(fromJson: parseDate) this.periodStart, @JsonKey(fromJson: parseDate) this.periodEnd, this.year, this.month, this.cycleId, this.clusterCycleId, this.canWriteOff = false}): super._();
  factory _StudentPaymentItem.fromJson(Map<String, dynamic> json) => _$StudentPaymentItemFromJson(json);

@override@JsonKey(defaultValue: '') final  String groupName;
@override@JsonKey(defaultValue: 0) final  num originalAmount;
@override@JsonKey(defaultValue: 0) final  num discountAmount;
@override@JsonKey(defaultValue: 0) final  num paidAmount;
/// What was charged for the month (since 2026-11-27): less than [netAmount] for a first month
/// joined late or after a transfer. `null` from an older server.
@override final  num? amount;
/// What is still to pay for the month (`amount - paidAmount`); `0` once paid.
@override@JsonKey(defaultValue: 0) final  num balance;
@override final  int? groupId;
@override final  int? clusterGroupId;
@override@JsonKey() final  bool isCluster;
@override@JsonKey(fromJson: parseDate) final  DateTime? dueDate;
@override@JsonKey() final  bool isOverdue;
/// The days the charge is for (since 2026-12-21); [periodEnd] is the day the next period
/// starts. They tell two charges of one group in one month apart. `null`: not charged yet.
@override@JsonKey(fromJson: parseDate) final  DateTime? periodStart;
@override@JsonKey(fromJson: parseDate) final  DateTime? periodEnd;
/// The month of the charge (since 2026-12-02); `null` from an older server.
@override final  int? year;
@override final  int? month;
/// The unpaid month's id, for forgiving it (`POST /api/DebtWriteOffs`); `null` from an older
/// server.
@override final  int? cycleId;
/// The same for a month of a cluster group; a row has one of the two.
@override final  int? clusterCycleId;
/// The server allows forgiving this month: unpaid, no money moved, the group over or the
/// student gone from it (`nizom-docs/api/debt-write-offs.md`).
@override@JsonKey() final  bool canWriteOff;

/// Create a copy of StudentPaymentItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentPaymentItemCopyWith<_StudentPaymentItem> get copyWith => __$StudentPaymentItemCopyWithImpl<_StudentPaymentItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentPaymentItem&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.originalAmount, originalAmount) || other.originalAmount == originalAmount)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.paidAmount, paidAmount) || other.paidAmount == paidAmount)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.clusterGroupId, clusterGroupId) || other.clusterGroupId == clusterGroupId)&&(identical(other.isCluster, isCluster) || other.isCluster == isCluster)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.isOverdue, isOverdue) || other.isOverdue == isOverdue)&&(identical(other.periodStart, periodStart) || other.periodStart == periodStart)&&(identical(other.periodEnd, periodEnd) || other.periodEnd == periodEnd)&&(identical(other.year, year) || other.year == year)&&(identical(other.month, month) || other.month == month)&&(identical(other.cycleId, cycleId) || other.cycleId == cycleId)&&(identical(other.clusterCycleId, clusterCycleId) || other.clusterCycleId == clusterCycleId)&&(identical(other.canWriteOff, canWriteOff) || other.canWriteOff == canWriteOff));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,groupName,originalAmount,discountAmount,paidAmount,amount,balance,groupId,clusterGroupId,isCluster,dueDate,isOverdue,periodStart,periodEnd,year,month,cycleId,clusterCycleId,canWriteOff);
}

@override
String toString() {
    return 'StudentPaymentItem(groupName: $groupName, originalAmount: $originalAmount, discountAmount: $discountAmount, paidAmount: $paidAmount, amount: $amount, balance: $balance, groupId: $groupId, clusterGroupId: $clusterGroupId, isCluster: $isCluster, dueDate: $dueDate, isOverdue: $isOverdue, periodStart: $periodStart, periodEnd: $periodEnd, year: $year, month: $month, cycleId: $cycleId, clusterCycleId: $clusterCycleId, canWriteOff: $canWriteOff)';
}


}

/// @nodoc
abstract mixin class _$StudentPaymentItemCopyWith<$Res> implements $StudentPaymentItemCopyWith<$Res> {
  factory _$StudentPaymentItemCopyWith(_StudentPaymentItem value, $Res Function(_StudentPaymentItem) _then) = __$StudentPaymentItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: 0) num originalAmount,@JsonKey(defaultValue: 0) num discountAmount,@JsonKey(defaultValue: 0) num paidAmount, num? amount,@JsonKey(defaultValue: 0) num balance, int? groupId, int? clusterGroupId, bool isCluster,@JsonKey(fromJson: parseDate) DateTime? dueDate, bool isOverdue,@JsonKey(fromJson: parseDate) DateTime? periodStart,@JsonKey(fromJson: parseDate) DateTime? periodEnd, int? year, int? month, int? cycleId, int? clusterCycleId, bool canWriteOff
});




}
/// @nodoc
class __$StudentPaymentItemCopyWithImpl<$Res>
    implements _$StudentPaymentItemCopyWith<$Res> {
  __$StudentPaymentItemCopyWithImpl(this._self, this._then);

  final _StudentPaymentItem _self;
  final $Res Function(_StudentPaymentItem) _then;

/// Create a copy of StudentPaymentItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groupName = null,Object? originalAmount = null,Object? discountAmount = null,Object? paidAmount = null,Object? amount = freezed,Object? balance = null,Object? groupId = freezed,Object? clusterGroupId = freezed,Object? isCluster = null,Object? dueDate = freezed,Object? isOverdue = null,Object? periodStart = freezed,Object? periodEnd = freezed,Object? year = freezed,Object? month = freezed,Object? cycleId = freezed,Object? clusterCycleId = freezed,Object? canWriteOff = null,}) {
  return _then(_StudentPaymentItem(
groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,originalAmount: null == originalAmount ? _self.originalAmount : originalAmount // ignore: cast_nullable_to_non_nullable
as num,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num,paidAmount: null == paidAmount ? _self.paidAmount : paidAmount // ignore: cast_nullable_to_non_nullable
as num,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num?,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as num,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,isCluster: null == isCluster ? _self.isCluster : isCluster // ignore: cast_nullable_to_non_nullable
as bool,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isOverdue: null == isOverdue ? _self.isOverdue : isOverdue // ignore: cast_nullable_to_non_nullable
as bool,periodStart: freezed == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,periodEnd: freezed == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int?,cycleId: freezed == cycleId ? _self.cycleId : cycleId // ignore: cast_nullable_to_non_nullable
as int?,clusterCycleId: freezed == clusterCycleId ? _self.clusterCycleId : clusterCycleId // ignore: cast_nullable_to_non_nullable
as int?,canWriteOff: null == canWriteOff ? _self.canWriteOff : canWriteOff // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debt_write_off.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DebtWriteOff {

@JsonKey(defaultValue: 0) int get id; int? get studentId;@JsonKey(defaultValue: '') String get studentName;/// A course group or a cluster group (cohort): one of the two.
 int? get groupId; int? get clusterGroupId;@JsonKey(fromJson: nonEmptyString) String? get groupName; int? get month; int? get year; num get amount;/// The sum before a transfer rounded it to whole somoni; `null` — it was not rounded.
 num? get exactAmount;@JsonKey(defaultValue: '') String get reason;@JsonKey(fromJson: parseDate) DateTime? get writtenOffAt;@JsonKey(fromJson: nonEmptyString) String? get performedByName;
/// Create a copy of DebtWriteOff
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebtWriteOffCopyWith<DebtWriteOff> get copyWith => _$DebtWriteOffCopyWithImpl<DebtWriteOff>(this as DebtWriteOff, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DebtWriteOff;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebtWriteOff&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.studentName, _this.studentName) || other.studentName == _this.studentName)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.clusterGroupId, _this.clusterGroupId) || other.clusterGroupId == _this.clusterGroupId)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.exactAmount, _this.exactAmount) || other.exactAmount == _this.exactAmount)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.writtenOffAt, _this.writtenOffAt) || other.writtenOffAt == _this.writtenOffAt)&&(identical(other.performedByName, _this.performedByName) || other.performedByName == _this.performedByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DebtWriteOff;
  return Object.hash(runtimeType,_this.id,_this.studentId,_this.studentName,_this.groupId,_this.clusterGroupId,_this.groupName,_this.month,_this.year,_this.amount,_this.exactAmount,_this.reason,_this.writtenOffAt,_this.performedByName);
}

@override
String toString() {
  final _this = this as DebtWriteOff;
  return 'DebtWriteOff(id: ${_this.id}, studentId: ${_this.studentId}, studentName: ${_this.studentName}, groupId: ${_this.groupId}, clusterGroupId: ${_this.clusterGroupId}, groupName: ${_this.groupName}, month: ${_this.month}, year: ${_this.year}, amount: ${_this.amount}, exactAmount: ${_this.exactAmount}, reason: ${_this.reason}, writtenOffAt: ${_this.writtenOffAt}, performedByName: ${_this.performedByName})';
}


}

/// @nodoc
abstract mixin class $DebtWriteOffCopyWith<$Res>  {
  factory $DebtWriteOffCopyWith(DebtWriteOff value, $Res Function(DebtWriteOff) _then) = _$DebtWriteOffCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id, int? studentId,@JsonKey(defaultValue: '') String studentName, int? groupId, int? clusterGroupId,@JsonKey(fromJson: nonEmptyString) String? groupName, int? month, int? year, num amount, num? exactAmount,@JsonKey(defaultValue: '') String reason,@JsonKey(fromJson: parseDate) DateTime? writtenOffAt,@JsonKey(fromJson: nonEmptyString) String? performedByName
});




}
/// @nodoc
class _$DebtWriteOffCopyWithImpl<$Res>
    implements $DebtWriteOffCopyWith<$Res> {
  _$DebtWriteOffCopyWithImpl(this._self, this._then);

  final DebtWriteOff _self;
  final $Res Function(DebtWriteOff) _then;

/// Create a copy of DebtWriteOff
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? studentId = freezed,Object? studentName = null,Object? groupId = freezed,Object? clusterGroupId = freezed,Object? groupName = freezed,Object? month = freezed,Object? year = freezed,Object? amount = null,Object? exactAmount = freezed,Object? reason = null,Object? writtenOffAt = freezed,Object? performedByName = freezed,}) {
  return _then(DebtWriteOff(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,studentName: null == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,groupName: freezed == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String?,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,exactAmount: freezed == exactAmount ? _self.exactAmount : exactAmount // ignore: cast_nullable_to_non_nullable
as num?,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,writtenOffAt: freezed == writtenOffAt ? _self.writtenOffAt : writtenOffAt // ignore: cast_nullable_to_non_nullable
as DateTime?,performedByName: freezed == performedByName ? _self.performedByName : performedByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DebtWriteOff].
extension DebtWriteOffPatterns on DebtWriteOff {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DebtWriteOff value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DebtWriteOff() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DebtWriteOff value)  $default,){
final _that = this;
switch (_that) {
case _DebtWriteOff():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DebtWriteOff value)?  $default,){
final _that = this;
switch (_that) {
case _DebtWriteOff() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id,  int? studentId, @JsonKey(defaultValue: '')  String studentName,  int? groupId,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? groupName,  int? month,  int? year,  num amount,  num? exactAmount, @JsonKey(defaultValue: '')  String reason, @JsonKey(fromJson: parseDate)  DateTime? writtenOffAt, @JsonKey(fromJson: nonEmptyString)  String? performedByName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DebtWriteOff() when $default != null:
return $default(_that.id,_that.studentId,_that.studentName,_that.groupId,_that.clusterGroupId,_that.groupName,_that.month,_that.year,_that.amount,_that.exactAmount,_that.reason,_that.writtenOffAt,_that.performedByName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id,  int? studentId, @JsonKey(defaultValue: '')  String studentName,  int? groupId,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? groupName,  int? month,  int? year,  num amount,  num? exactAmount, @JsonKey(defaultValue: '')  String reason, @JsonKey(fromJson: parseDate)  DateTime? writtenOffAt, @JsonKey(fromJson: nonEmptyString)  String? performedByName)  $default,) {final _that = this;
switch (_that) {
case _DebtWriteOff():
return $default(_that.id,_that.studentId,_that.studentName,_that.groupId,_that.clusterGroupId,_that.groupName,_that.month,_that.year,_that.amount,_that.exactAmount,_that.reason,_that.writtenOffAt,_that.performedByName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id,  int? studentId, @JsonKey(defaultValue: '')  String studentName,  int? groupId,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? groupName,  int? month,  int? year,  num amount,  num? exactAmount, @JsonKey(defaultValue: '')  String reason, @JsonKey(fromJson: parseDate)  DateTime? writtenOffAt, @JsonKey(fromJson: nonEmptyString)  String? performedByName)?  $default,) {final _that = this;
switch (_that) {
case _DebtWriteOff() when $default != null:
return $default(_that.id,_that.studentId,_that.studentName,_that.groupId,_that.clusterGroupId,_that.groupName,_that.month,_that.year,_that.amount,_that.exactAmount,_that.reason,_that.writtenOffAt,_that.performedByName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _DebtWriteOff implements DebtWriteOff {
  const _DebtWriteOff({@JsonKey(defaultValue: 0) required this.id, this.studentId, @JsonKey(defaultValue: '') required this.studentName, this.groupId, this.clusterGroupId, @JsonKey(fromJson: nonEmptyString) this.groupName, this.month, this.year, this.amount = 0, this.exactAmount, @JsonKey(defaultValue: '') required this.reason, @JsonKey(fromJson: parseDate) this.writtenOffAt, @JsonKey(fromJson: nonEmptyString) this.performedByName});
  factory _DebtWriteOff.fromJson(Map<String, dynamic> json) => _$DebtWriteOffFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override final  int? studentId;
@override@JsonKey(defaultValue: '') final  String studentName;
/// A course group or a cluster group (cohort): one of the two.
@override final  int? groupId;
@override final  int? clusterGroupId;
@override@JsonKey(fromJson: nonEmptyString) final  String? groupName;
@override final  int? month;
@override final  int? year;
@override@JsonKey() final  num amount;
/// The sum before a transfer rounded it to whole somoni; `null` — it was not rounded.
@override final  num? exactAmount;
@override@JsonKey(defaultValue: '') final  String reason;
@override@JsonKey(fromJson: parseDate) final  DateTime? writtenOffAt;
@override@JsonKey(fromJson: nonEmptyString) final  String? performedByName;

/// Create a copy of DebtWriteOff
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebtWriteOffCopyWith<_DebtWriteOff> get copyWith => __$DebtWriteOffCopyWithImpl<_DebtWriteOff>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DebtWriteOff&&(identical(other.id, id) || other.id == id)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.studentName, studentName) || other.studentName == studentName)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.clusterGroupId, clusterGroupId) || other.clusterGroupId == clusterGroupId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.month, month) || other.month == month)&&(identical(other.year, year) || other.year == year)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.exactAmount, exactAmount) || other.exactAmount == exactAmount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.writtenOffAt, writtenOffAt) || other.writtenOffAt == writtenOffAt)&&(identical(other.performedByName, performedByName) || other.performedByName == performedByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,studentId,studentName,groupId,clusterGroupId,groupName,month,year,amount,exactAmount,reason,writtenOffAt,performedByName);
}

@override
String toString() {
    return 'DebtWriteOff(id: $id, studentId: $studentId, studentName: $studentName, groupId: $groupId, clusterGroupId: $clusterGroupId, groupName: $groupName, month: $month, year: $year, amount: $amount, exactAmount: $exactAmount, reason: $reason, writtenOffAt: $writtenOffAt, performedByName: $performedByName)';
}


}

/// @nodoc
abstract mixin class _$DebtWriteOffCopyWith<$Res> implements $DebtWriteOffCopyWith<$Res> {
  factory _$DebtWriteOffCopyWith(_DebtWriteOff value, $Res Function(_DebtWriteOff) _then) = __$DebtWriteOffCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id, int? studentId,@JsonKey(defaultValue: '') String studentName, int? groupId, int? clusterGroupId,@JsonKey(fromJson: nonEmptyString) String? groupName, int? month, int? year, num amount, num? exactAmount,@JsonKey(defaultValue: '') String reason,@JsonKey(fromJson: parseDate) DateTime? writtenOffAt,@JsonKey(fromJson: nonEmptyString) String? performedByName
});




}
/// @nodoc
class __$DebtWriteOffCopyWithImpl<$Res>
    implements _$DebtWriteOffCopyWith<$Res> {
  __$DebtWriteOffCopyWithImpl(this._self, this._then);

  final _DebtWriteOff _self;
  final $Res Function(_DebtWriteOff) _then;

/// Create a copy of DebtWriteOff
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? studentId = freezed,Object? studentName = null,Object? groupId = freezed,Object? clusterGroupId = freezed,Object? groupName = freezed,Object? month = freezed,Object? year = freezed,Object? amount = null,Object? exactAmount = freezed,Object? reason = null,Object? writtenOffAt = freezed,Object? performedByName = freezed,}) {
  return _then(_DebtWriteOff(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,studentName: null == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,groupName: freezed == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String?,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,exactAmount: freezed == exactAmount ? _self.exactAmount : exactAmount // ignore: cast_nullable_to_non_nullable
as num?,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,writtenOffAt: freezed == writtenOffAt ? _self.writtenOffAt : writtenOffAt // ignore: cast_nullable_to_non_nullable
as DateTime?,performedByName: freezed == performedByName ? _self.performedByName : performedByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

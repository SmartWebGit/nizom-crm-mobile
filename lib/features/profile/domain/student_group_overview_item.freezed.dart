// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_group_overview_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudentGroupOverviewItem {

@JsonKey(defaultValue: 0) int get groupId;@JsonKey(defaultValue: '') String get groupName;@JsonKey(defaultValue: '') String get courseName; bool get isActiveMembership;/// `leaveDate`, or `leftDate` in some responses.
@JsonKey(readValue: _readLeaveDate, fromJson: parseDate) DateTime? get leaveDate;@JsonKey(fromJson: PaymentStatus.fromValue) PaymentStatus? get paymentStatus; num get averageScore; num get attendanceRatePercent; bool get isCluster; int? get clusterGroupId;@JsonKey(fromJson: nonEmptyString) String? get clusterGroupName;/// The next unpaid due date of this group and its sum; `null` when nothing is coming.
@JsonKey(fromJson: parseDate) DateTime? get upcomingDueDate; num? get upcomingAmount;
/// Create a copy of StudentGroupOverviewItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentGroupOverviewItemCopyWith<StudentGroupOverviewItem> get copyWith => _$StudentGroupOverviewItemCopyWithImpl<StudentGroupOverviewItem>(this as StudentGroupOverviewItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudentGroupOverviewItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentGroupOverviewItem&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.courseName, _this.courseName) || other.courseName == _this.courseName)&&(identical(other.isActiveMembership, _this.isActiveMembership) || other.isActiveMembership == _this.isActiveMembership)&&(identical(other.leaveDate, _this.leaveDate) || other.leaveDate == _this.leaveDate)&&(identical(other.paymentStatus, _this.paymentStatus) || other.paymentStatus == _this.paymentStatus)&&(identical(other.averageScore, _this.averageScore) || other.averageScore == _this.averageScore)&&(identical(other.attendanceRatePercent, _this.attendanceRatePercent) || other.attendanceRatePercent == _this.attendanceRatePercent)&&(identical(other.isCluster, _this.isCluster) || other.isCluster == _this.isCluster)&&(identical(other.clusterGroupId, _this.clusterGroupId) || other.clusterGroupId == _this.clusterGroupId)&&(identical(other.clusterGroupName, _this.clusterGroupName) || other.clusterGroupName == _this.clusterGroupName)&&(identical(other.upcomingDueDate, _this.upcomingDueDate) || other.upcomingDueDate == _this.upcomingDueDate)&&(identical(other.upcomingAmount, _this.upcomingAmount) || other.upcomingAmount == _this.upcomingAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudentGroupOverviewItem;
  return Object.hash(runtimeType,_this.groupId,_this.groupName,_this.courseName,_this.isActiveMembership,_this.leaveDate,_this.paymentStatus,_this.averageScore,_this.attendanceRatePercent,_this.isCluster,_this.clusterGroupId,_this.clusterGroupName,_this.upcomingDueDate,_this.upcomingAmount);
}

@override
String toString() {
  final _this = this as StudentGroupOverviewItem;
  return 'StudentGroupOverviewItem(groupId: ${_this.groupId}, groupName: ${_this.groupName}, courseName: ${_this.courseName}, isActiveMembership: ${_this.isActiveMembership}, leaveDate: ${_this.leaveDate}, paymentStatus: ${_this.paymentStatus}, averageScore: ${_this.averageScore}, attendanceRatePercent: ${_this.attendanceRatePercent}, isCluster: ${_this.isCluster}, clusterGroupId: ${_this.clusterGroupId}, clusterGroupName: ${_this.clusterGroupName}, upcomingDueDate: ${_this.upcomingDueDate}, upcomingAmount: ${_this.upcomingAmount})';
}


}

/// @nodoc
abstract mixin class $StudentGroupOverviewItemCopyWith<$Res>  {
  factory $StudentGroupOverviewItemCopyWith(StudentGroupOverviewItem value, $Res Function(StudentGroupOverviewItem) _then) = _$StudentGroupOverviewItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: '') String courseName, bool isActiveMembership,@JsonKey(readValue: _readLeaveDate, fromJson: parseDate) DateTime? leaveDate,@JsonKey(fromJson: PaymentStatus.fromValue) PaymentStatus? paymentStatus, num averageScore, num attendanceRatePercent, bool isCluster, int? clusterGroupId,@JsonKey(fromJson: nonEmptyString) String? clusterGroupName,@JsonKey(fromJson: parseDate) DateTime? upcomingDueDate, num? upcomingAmount
});




}
/// @nodoc
class _$StudentGroupOverviewItemCopyWithImpl<$Res>
    implements $StudentGroupOverviewItemCopyWith<$Res> {
  _$StudentGroupOverviewItemCopyWithImpl(this._self, this._then);

  final StudentGroupOverviewItem _self;
  final $Res Function(StudentGroupOverviewItem) _then;

/// Create a copy of StudentGroupOverviewItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groupId = null,Object? groupName = null,Object? courseName = null,Object? isActiveMembership = null,Object? leaveDate = freezed,Object? paymentStatus = freezed,Object? averageScore = null,Object? attendanceRatePercent = null,Object? isCluster = null,Object? clusterGroupId = freezed,Object? clusterGroupName = freezed,Object? upcomingDueDate = freezed,Object? upcomingAmount = freezed,}) {
  return _then(StudentGroupOverviewItem(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,courseName: null == courseName ? _self.courseName : courseName // ignore: cast_nullable_to_non_nullable
as String,isActiveMembership: null == isActiveMembership ? _self.isActiveMembership : isActiveMembership // ignore: cast_nullable_to_non_nullable
as bool,leaveDate: freezed == leaveDate ? _self.leaveDate : leaveDate // ignore: cast_nullable_to_non_nullable
as DateTime?,paymentStatus: freezed == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as PaymentStatus?,averageScore: null == averageScore ? _self.averageScore : averageScore // ignore: cast_nullable_to_non_nullable
as num,attendanceRatePercent: null == attendanceRatePercent ? _self.attendanceRatePercent : attendanceRatePercent // ignore: cast_nullable_to_non_nullable
as num,isCluster: null == isCluster ? _self.isCluster : isCluster // ignore: cast_nullable_to_non_nullable
as bool,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupName: freezed == clusterGroupName ? _self.clusterGroupName : clusterGroupName // ignore: cast_nullable_to_non_nullable
as String?,upcomingDueDate: freezed == upcomingDueDate ? _self.upcomingDueDate : upcomingDueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,upcomingAmount: freezed == upcomingAmount ? _self.upcomingAmount : upcomingAmount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentGroupOverviewItem].
extension StudentGroupOverviewItemPatterns on StudentGroupOverviewItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentGroupOverviewItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentGroupOverviewItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentGroupOverviewItem value)  $default,){
final _that = this;
switch (_that) {
case _StudentGroupOverviewItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentGroupOverviewItem value)?  $default,){
final _that = this;
switch (_that) {
case _StudentGroupOverviewItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: '')  String courseName,  bool isActiveMembership, @JsonKey(readValue: _readLeaveDate, fromJson: parseDate)  DateTime? leaveDate, @JsonKey(fromJson: PaymentStatus.fromValue)  PaymentStatus? paymentStatus,  num averageScore,  num attendanceRatePercent,  bool isCluster,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? clusterGroupName, @JsonKey(fromJson: parseDate)  DateTime? upcomingDueDate,  num? upcomingAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentGroupOverviewItem() when $default != null:
return $default(_that.groupId,_that.groupName,_that.courseName,_that.isActiveMembership,_that.leaveDate,_that.paymentStatus,_that.averageScore,_that.attendanceRatePercent,_that.isCluster,_that.clusterGroupId,_that.clusterGroupName,_that.upcomingDueDate,_that.upcomingAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: '')  String courseName,  bool isActiveMembership, @JsonKey(readValue: _readLeaveDate, fromJson: parseDate)  DateTime? leaveDate, @JsonKey(fromJson: PaymentStatus.fromValue)  PaymentStatus? paymentStatus,  num averageScore,  num attendanceRatePercent,  bool isCluster,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? clusterGroupName, @JsonKey(fromJson: parseDate)  DateTime? upcomingDueDate,  num? upcomingAmount)  $default,) {final _that = this;
switch (_that) {
case _StudentGroupOverviewItem():
return $default(_that.groupId,_that.groupName,_that.courseName,_that.isActiveMembership,_that.leaveDate,_that.paymentStatus,_that.averageScore,_that.attendanceRatePercent,_that.isCluster,_that.clusterGroupId,_that.clusterGroupName,_that.upcomingDueDate,_that.upcomingAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: '')  String courseName,  bool isActiveMembership, @JsonKey(readValue: _readLeaveDate, fromJson: parseDate)  DateTime? leaveDate, @JsonKey(fromJson: PaymentStatus.fromValue)  PaymentStatus? paymentStatus,  num averageScore,  num attendanceRatePercent,  bool isCluster,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? clusterGroupName, @JsonKey(fromJson: parseDate)  DateTime? upcomingDueDate,  num? upcomingAmount)?  $default,) {final _that = this;
switch (_that) {
case _StudentGroupOverviewItem() when $default != null:
return $default(_that.groupId,_that.groupName,_that.courseName,_that.isActiveMembership,_that.leaveDate,_that.paymentStatus,_that.averageScore,_that.attendanceRatePercent,_that.isCluster,_that.clusterGroupId,_that.clusterGroupName,_that.upcomingDueDate,_that.upcomingAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StudentGroupOverviewItem implements StudentGroupOverviewItem {
  const _StudentGroupOverviewItem({@JsonKey(defaultValue: 0) required this.groupId, @JsonKey(defaultValue: '') required this.groupName, @JsonKey(defaultValue: '') required this.courseName, this.isActiveMembership = true, @JsonKey(readValue: _readLeaveDate, fromJson: parseDate) this.leaveDate, @JsonKey(fromJson: PaymentStatus.fromValue) this.paymentStatus, this.averageScore = 0, this.attendanceRatePercent = 0, this.isCluster = false, this.clusterGroupId, @JsonKey(fromJson: nonEmptyString) this.clusterGroupName, @JsonKey(fromJson: parseDate) this.upcomingDueDate, this.upcomingAmount});
  factory _StudentGroupOverviewItem.fromJson(Map<String, dynamic> json) => _$StudentGroupOverviewItemFromJson(json);

@override@JsonKey(defaultValue: 0) final  int groupId;
@override@JsonKey(defaultValue: '') final  String groupName;
@override@JsonKey(defaultValue: '') final  String courseName;
@override@JsonKey() final  bool isActiveMembership;
/// `leaveDate`, or `leftDate` in some responses.
@override@JsonKey(readValue: _readLeaveDate, fromJson: parseDate) final  DateTime? leaveDate;
@override@JsonKey(fromJson: PaymentStatus.fromValue) final  PaymentStatus? paymentStatus;
@override@JsonKey() final  num averageScore;
@override@JsonKey() final  num attendanceRatePercent;
@override@JsonKey() final  bool isCluster;
@override final  int? clusterGroupId;
@override@JsonKey(fromJson: nonEmptyString) final  String? clusterGroupName;
/// The next unpaid due date of this group and its sum; `null` when nothing is coming.
@override@JsonKey(fromJson: parseDate) final  DateTime? upcomingDueDate;
@override final  num? upcomingAmount;

/// Create a copy of StudentGroupOverviewItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentGroupOverviewItemCopyWith<_StudentGroupOverviewItem> get copyWith => __$StudentGroupOverviewItemCopyWithImpl<_StudentGroupOverviewItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentGroupOverviewItem&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.courseName, courseName) || other.courseName == courseName)&&(identical(other.isActiveMembership, isActiveMembership) || other.isActiveMembership == isActiveMembership)&&(identical(other.leaveDate, leaveDate) || other.leaveDate == leaveDate)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.averageScore, averageScore) || other.averageScore == averageScore)&&(identical(other.attendanceRatePercent, attendanceRatePercent) || other.attendanceRatePercent == attendanceRatePercent)&&(identical(other.isCluster, isCluster) || other.isCluster == isCluster)&&(identical(other.clusterGroupId, clusterGroupId) || other.clusterGroupId == clusterGroupId)&&(identical(other.clusterGroupName, clusterGroupName) || other.clusterGroupName == clusterGroupName)&&(identical(other.upcomingDueDate, upcomingDueDate) || other.upcomingDueDate == upcomingDueDate)&&(identical(other.upcomingAmount, upcomingAmount) || other.upcomingAmount == upcomingAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,groupId,groupName,courseName,isActiveMembership,leaveDate,paymentStatus,averageScore,attendanceRatePercent,isCluster,clusterGroupId,clusterGroupName,upcomingDueDate,upcomingAmount);
}

@override
String toString() {
    return 'StudentGroupOverviewItem(groupId: $groupId, groupName: $groupName, courseName: $courseName, isActiveMembership: $isActiveMembership, leaveDate: $leaveDate, paymentStatus: $paymentStatus, averageScore: $averageScore, attendanceRatePercent: $attendanceRatePercent, isCluster: $isCluster, clusterGroupId: $clusterGroupId, clusterGroupName: $clusterGroupName, upcomingDueDate: $upcomingDueDate, upcomingAmount: $upcomingAmount)';
}


}

/// @nodoc
abstract mixin class _$StudentGroupOverviewItemCopyWith<$Res> implements $StudentGroupOverviewItemCopyWith<$Res> {
  factory _$StudentGroupOverviewItemCopyWith(_StudentGroupOverviewItem value, $Res Function(_StudentGroupOverviewItem) _then) = __$StudentGroupOverviewItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: '') String courseName, bool isActiveMembership,@JsonKey(readValue: _readLeaveDate, fromJson: parseDate) DateTime? leaveDate,@JsonKey(fromJson: PaymentStatus.fromValue) PaymentStatus? paymentStatus, num averageScore, num attendanceRatePercent, bool isCluster, int? clusterGroupId,@JsonKey(fromJson: nonEmptyString) String? clusterGroupName,@JsonKey(fromJson: parseDate) DateTime? upcomingDueDate, num? upcomingAmount
});




}
/// @nodoc
class __$StudentGroupOverviewItemCopyWithImpl<$Res>
    implements _$StudentGroupOverviewItemCopyWith<$Res> {
  __$StudentGroupOverviewItemCopyWithImpl(this._self, this._then);

  final _StudentGroupOverviewItem _self;
  final $Res Function(_StudentGroupOverviewItem) _then;

/// Create a copy of StudentGroupOverviewItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groupId = null,Object? groupName = null,Object? courseName = null,Object? isActiveMembership = null,Object? leaveDate = freezed,Object? paymentStatus = freezed,Object? averageScore = null,Object? attendanceRatePercent = null,Object? isCluster = null,Object? clusterGroupId = freezed,Object? clusterGroupName = freezed,Object? upcomingDueDate = freezed,Object? upcomingAmount = freezed,}) {
  return _then(_StudentGroupOverviewItem(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,courseName: null == courseName ? _self.courseName : courseName // ignore: cast_nullable_to_non_nullable
as String,isActiveMembership: null == isActiveMembership ? _self.isActiveMembership : isActiveMembership // ignore: cast_nullable_to_non_nullable
as bool,leaveDate: freezed == leaveDate ? _self.leaveDate : leaveDate // ignore: cast_nullable_to_non_nullable
as DateTime?,paymentStatus: freezed == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as PaymentStatus?,averageScore: null == averageScore ? _self.averageScore : averageScore // ignore: cast_nullable_to_non_nullable
as num,attendanceRatePercent: null == attendanceRatePercent ? _self.attendanceRatePercent : attendanceRatePercent // ignore: cast_nullable_to_non_nullable
as num,isCluster: null == isCluster ? _self.isCluster : isCluster // ignore: cast_nullable_to_non_nullable
as bool,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupName: freezed == clusterGroupName ? _self.clusterGroupName : clusterGroupName // ignore: cast_nullable_to_non_nullable
as String?,upcomingDueDate: freezed == upcomingDueDate ? _self.upcomingDueDate : upcomingDueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,upcomingAmount: freezed == upcomingAmount ? _self.upcomingAmount : upcomingAmount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on

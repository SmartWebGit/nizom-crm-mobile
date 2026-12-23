// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_student.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GroupStudent {

/// Matches `studentId` of the journal; never shown.
@JsonKey(readValue: _readStudentField, defaultValue: 0) int get studentId;@JsonKey(readValue: _readStudentField, defaultValue: '') String get fullName;@JsonKey(readValue: _readStudentField, fromJson: fileUrl) String? get imageUrl;/// The day the student joined this group.
@JsonKey(readValue: _readJoinDate, fromJson: parseDate) DateTime? get joinDate; bool get isLeft;/// The student's discount in this group (`student.discount`), so much off each month; `null`
/// without one, or for those who do not see money.
@JsonKey(readValue: _readDiscountField, fromJson: looseInt) int? get discountId;@JsonKey(readValue: _readDiscountField, fromJson: looseNum) num? get discountAmount;/// Only a cluster subgroup says it (`student.paymentState`); `null` in a course group and for
/// those who do not see money.
@JsonKey(readValue: _readStudentField, fromJson: PaymentState.fromValue) PaymentState? get paymentState;@JsonKey(readValue: _readStudentField, fromJson: parseDate) DateTime? get upcomingDueDate;@JsonKey(readValue: _readStudentField, fromJson: looseNum) num? get upcomingAmount;/// What the student pays for now and owes; `null` for those who do not see money.
@JsonKey(readValue: _readStudentField, fromJson: _parseBilling) StudentBilling? get billing;
/// Create a copy of GroupStudent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupStudentCopyWith<GroupStudent> get copyWith => _$GroupStudentCopyWithImpl<GroupStudent>(this as GroupStudent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupStudent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupStudent&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.joinDate, _this.joinDate) || other.joinDate == _this.joinDate)&&(identical(other.isLeft, _this.isLeft) || other.isLeft == _this.isLeft)&&(identical(other.discountId, _this.discountId) || other.discountId == _this.discountId)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.paymentState, _this.paymentState) || other.paymentState == _this.paymentState)&&(identical(other.upcomingDueDate, _this.upcomingDueDate) || other.upcomingDueDate == _this.upcomingDueDate)&&(identical(other.upcomingAmount, _this.upcomingAmount) || other.upcomingAmount == _this.upcomingAmount)&&(identical(other.billing, _this.billing) || other.billing == _this.billing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GroupStudent;
  return Object.hash(runtimeType,_this.studentId,_this.fullName,_this.imageUrl,_this.joinDate,_this.isLeft,_this.discountId,_this.discountAmount,_this.paymentState,_this.upcomingDueDate,_this.upcomingAmount,_this.billing);
}

@override
String toString() {
  final _this = this as GroupStudent;
  return 'GroupStudent(studentId: ${_this.studentId}, fullName: ${_this.fullName}, imageUrl: ${_this.imageUrl}, joinDate: ${_this.joinDate}, isLeft: ${_this.isLeft}, discountId: ${_this.discountId}, discountAmount: ${_this.discountAmount}, paymentState: ${_this.paymentState}, upcomingDueDate: ${_this.upcomingDueDate}, upcomingAmount: ${_this.upcomingAmount}, billing: ${_this.billing})';
}


}

/// @nodoc
abstract mixin class $GroupStudentCopyWith<$Res>  {
  factory $GroupStudentCopyWith(GroupStudent value, $Res Function(GroupStudent) _then) = _$GroupStudentCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: _readStudentField, defaultValue: 0) int studentId,@JsonKey(readValue: _readStudentField, defaultValue: '') String fullName,@JsonKey(readValue: _readStudentField, fromJson: fileUrl) String? imageUrl,@JsonKey(readValue: _readJoinDate, fromJson: parseDate) DateTime? joinDate, bool isLeft,@JsonKey(readValue: _readDiscountField, fromJson: looseInt) int? discountId,@JsonKey(readValue: _readDiscountField, fromJson: looseNum) num? discountAmount,@JsonKey(readValue: _readStudentField, fromJson: PaymentState.fromValue) PaymentState? paymentState,@JsonKey(readValue: _readStudentField, fromJson: parseDate) DateTime? upcomingDueDate,@JsonKey(readValue: _readStudentField, fromJson: looseNum) num? upcomingAmount,@JsonKey(readValue: _readStudentField, fromJson: _parseBilling) StudentBilling? billing
});


$StudentBillingCopyWith<$Res>? get billing;

}
/// @nodoc
class _$GroupStudentCopyWithImpl<$Res>
    implements $GroupStudentCopyWith<$Res> {
  _$GroupStudentCopyWithImpl(this._self, this._then);

  final GroupStudent _self;
  final $Res Function(GroupStudent) _then;

/// Create a copy of GroupStudent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,Object? fullName = null,Object? imageUrl = freezed,Object? joinDate = freezed,Object? isLeft = null,Object? discountId = freezed,Object? discountAmount = freezed,Object? paymentState = freezed,Object? upcomingDueDate = freezed,Object? upcomingAmount = freezed,Object? billing = freezed,}) {
  return _then(GroupStudent(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,joinDate: freezed == joinDate ? _self.joinDate : joinDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isLeft: null == isLeft ? _self.isLeft : isLeft // ignore: cast_nullable_to_non_nullable
as bool,discountId: freezed == discountId ? _self.discountId : discountId // ignore: cast_nullable_to_non_nullable
as int?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num?,paymentState: freezed == paymentState ? _self.paymentState : paymentState // ignore: cast_nullable_to_non_nullable
as PaymentState?,upcomingDueDate: freezed == upcomingDueDate ? _self.upcomingDueDate : upcomingDueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,upcomingAmount: freezed == upcomingAmount ? _self.upcomingAmount : upcomingAmount // ignore: cast_nullable_to_non_nullable
as num?,billing: freezed == billing ? _self.billing : billing // ignore: cast_nullable_to_non_nullable
as StudentBilling?,
  ));
}
/// Create a copy of GroupStudent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StudentBillingCopyWith<$Res>? get billing {
    if (_self.billing == null) {
    return null;
  }

  return $StudentBillingCopyWith<$Res>(_self.billing!, (value) {
    return _then(_self.copyWith(billing: value));
  });
}
}


/// Adds pattern-matching-related methods to [GroupStudent].
extension GroupStudentPatterns on GroupStudent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupStudent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupStudent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupStudent value)  $default,){
final _that = this;
switch (_that) {
case _GroupStudent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupStudent value)?  $default,){
final _that = this;
switch (_that) {
case _GroupStudent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readStudentField, defaultValue: 0)  int studentId, @JsonKey(readValue: _readStudentField, defaultValue: '')  String fullName, @JsonKey(readValue: _readStudentField, fromJson: fileUrl)  String? imageUrl, @JsonKey(readValue: _readJoinDate, fromJson: parseDate)  DateTime? joinDate,  bool isLeft, @JsonKey(readValue: _readDiscountField, fromJson: looseInt)  int? discountId, @JsonKey(readValue: _readDiscountField, fromJson: looseNum)  num? discountAmount, @JsonKey(readValue: _readStudentField, fromJson: PaymentState.fromValue)  PaymentState? paymentState, @JsonKey(readValue: _readStudentField, fromJson: parseDate)  DateTime? upcomingDueDate, @JsonKey(readValue: _readStudentField, fromJson: looseNum)  num? upcomingAmount, @JsonKey(readValue: _readStudentField, fromJson: _parseBilling)  StudentBilling? billing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupStudent() when $default != null:
return $default(_that.studentId,_that.fullName,_that.imageUrl,_that.joinDate,_that.isLeft,_that.discountId,_that.discountAmount,_that.paymentState,_that.upcomingDueDate,_that.upcomingAmount,_that.billing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readStudentField, defaultValue: 0)  int studentId, @JsonKey(readValue: _readStudentField, defaultValue: '')  String fullName, @JsonKey(readValue: _readStudentField, fromJson: fileUrl)  String? imageUrl, @JsonKey(readValue: _readJoinDate, fromJson: parseDate)  DateTime? joinDate,  bool isLeft, @JsonKey(readValue: _readDiscountField, fromJson: looseInt)  int? discountId, @JsonKey(readValue: _readDiscountField, fromJson: looseNum)  num? discountAmount, @JsonKey(readValue: _readStudentField, fromJson: PaymentState.fromValue)  PaymentState? paymentState, @JsonKey(readValue: _readStudentField, fromJson: parseDate)  DateTime? upcomingDueDate, @JsonKey(readValue: _readStudentField, fromJson: looseNum)  num? upcomingAmount, @JsonKey(readValue: _readStudentField, fromJson: _parseBilling)  StudentBilling? billing)  $default,) {final _that = this;
switch (_that) {
case _GroupStudent():
return $default(_that.studentId,_that.fullName,_that.imageUrl,_that.joinDate,_that.isLeft,_that.discountId,_that.discountAmount,_that.paymentState,_that.upcomingDueDate,_that.upcomingAmount,_that.billing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: _readStudentField, defaultValue: 0)  int studentId, @JsonKey(readValue: _readStudentField, defaultValue: '')  String fullName, @JsonKey(readValue: _readStudentField, fromJson: fileUrl)  String? imageUrl, @JsonKey(readValue: _readJoinDate, fromJson: parseDate)  DateTime? joinDate,  bool isLeft, @JsonKey(readValue: _readDiscountField, fromJson: looseInt)  int? discountId, @JsonKey(readValue: _readDiscountField, fromJson: looseNum)  num? discountAmount, @JsonKey(readValue: _readStudentField, fromJson: PaymentState.fromValue)  PaymentState? paymentState, @JsonKey(readValue: _readStudentField, fromJson: parseDate)  DateTime? upcomingDueDate, @JsonKey(readValue: _readStudentField, fromJson: looseNum)  num? upcomingAmount, @JsonKey(readValue: _readStudentField, fromJson: _parseBilling)  StudentBilling? billing)?  $default,) {final _that = this;
switch (_that) {
case _GroupStudent() when $default != null:
return $default(_that.studentId,_that.fullName,_that.imageUrl,_that.joinDate,_that.isLeft,_that.discountId,_that.discountAmount,_that.paymentState,_that.upcomingDueDate,_that.upcomingAmount,_that.billing);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _GroupStudent implements GroupStudent {
  const _GroupStudent({@JsonKey(readValue: _readStudentField, defaultValue: 0) required this.studentId, @JsonKey(readValue: _readStudentField, defaultValue: '') required this.fullName, @JsonKey(readValue: _readStudentField, fromJson: fileUrl) this.imageUrl, @JsonKey(readValue: _readJoinDate, fromJson: parseDate) this.joinDate, this.isLeft = false, @JsonKey(readValue: _readDiscountField, fromJson: looseInt) this.discountId, @JsonKey(readValue: _readDiscountField, fromJson: looseNum) this.discountAmount, @JsonKey(readValue: _readStudentField, fromJson: PaymentState.fromValue) this.paymentState, @JsonKey(readValue: _readStudentField, fromJson: parseDate) this.upcomingDueDate, @JsonKey(readValue: _readStudentField, fromJson: looseNum) this.upcomingAmount, @JsonKey(readValue: _readStudentField, fromJson: _parseBilling) this.billing});
  factory _GroupStudent.fromJson(Map<String, dynamic> json) => _$GroupStudentFromJson(json);

/// Matches `studentId` of the journal; never shown.
@override@JsonKey(readValue: _readStudentField, defaultValue: 0) final  int studentId;
@override@JsonKey(readValue: _readStudentField, defaultValue: '') final  String fullName;
@override@JsonKey(readValue: _readStudentField, fromJson: fileUrl) final  String? imageUrl;
/// The day the student joined this group.
@override@JsonKey(readValue: _readJoinDate, fromJson: parseDate) final  DateTime? joinDate;
@override@JsonKey() final  bool isLeft;
/// The student's discount in this group (`student.discount`), so much off each month; `null`
/// without one, or for those who do not see money.
@override@JsonKey(readValue: _readDiscountField, fromJson: looseInt) final  int? discountId;
@override@JsonKey(readValue: _readDiscountField, fromJson: looseNum) final  num? discountAmount;
/// Only a cluster subgroup says it (`student.paymentState`); `null` in a course group and for
/// those who do not see money.
@override@JsonKey(readValue: _readStudentField, fromJson: PaymentState.fromValue) final  PaymentState? paymentState;
@override@JsonKey(readValue: _readStudentField, fromJson: parseDate) final  DateTime? upcomingDueDate;
@override@JsonKey(readValue: _readStudentField, fromJson: looseNum) final  num? upcomingAmount;
/// What the student pays for now and owes; `null` for those who do not see money.
@override@JsonKey(readValue: _readStudentField, fromJson: _parseBilling) final  StudentBilling? billing;

/// Create a copy of GroupStudent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupStudentCopyWith<_GroupStudent> get copyWith => __$GroupStudentCopyWithImpl<_GroupStudent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupStudent&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.joinDate, joinDate) || other.joinDate == joinDate)&&(identical(other.isLeft, isLeft) || other.isLeft == isLeft)&&(identical(other.discountId, discountId) || other.discountId == discountId)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.paymentState, paymentState) || other.paymentState == paymentState)&&(identical(other.upcomingDueDate, upcomingDueDate) || other.upcomingDueDate == upcomingDueDate)&&(identical(other.upcomingAmount, upcomingAmount) || other.upcomingAmount == upcomingAmount)&&(identical(other.billing, billing) || other.billing == billing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId,fullName,imageUrl,joinDate,isLeft,discountId,discountAmount,paymentState,upcomingDueDate,upcomingAmount,billing);
}

@override
String toString() {
    return 'GroupStudent(studentId: $studentId, fullName: $fullName, imageUrl: $imageUrl, joinDate: $joinDate, isLeft: $isLeft, discountId: $discountId, discountAmount: $discountAmount, paymentState: $paymentState, upcomingDueDate: $upcomingDueDate, upcomingAmount: $upcomingAmount, billing: $billing)';
}


}

/// @nodoc
abstract mixin class _$GroupStudentCopyWith<$Res> implements $GroupStudentCopyWith<$Res> {
  factory _$GroupStudentCopyWith(_GroupStudent value, $Res Function(_GroupStudent) _then) = __$GroupStudentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: _readStudentField, defaultValue: 0) int studentId,@JsonKey(readValue: _readStudentField, defaultValue: '') String fullName,@JsonKey(readValue: _readStudentField, fromJson: fileUrl) String? imageUrl,@JsonKey(readValue: _readJoinDate, fromJson: parseDate) DateTime? joinDate, bool isLeft,@JsonKey(readValue: _readDiscountField, fromJson: looseInt) int? discountId,@JsonKey(readValue: _readDiscountField, fromJson: looseNum) num? discountAmount,@JsonKey(readValue: _readStudentField, fromJson: PaymentState.fromValue) PaymentState? paymentState,@JsonKey(readValue: _readStudentField, fromJson: parseDate) DateTime? upcomingDueDate,@JsonKey(readValue: _readStudentField, fromJson: looseNum) num? upcomingAmount,@JsonKey(readValue: _readStudentField, fromJson: _parseBilling) StudentBilling? billing
});


@override $StudentBillingCopyWith<$Res>? get billing;

}
/// @nodoc
class __$GroupStudentCopyWithImpl<$Res>
    implements _$GroupStudentCopyWith<$Res> {
  __$GroupStudentCopyWithImpl(this._self, this._then);

  final _GroupStudent _self;
  final $Res Function(_GroupStudent) _then;

/// Create a copy of GroupStudent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,Object? fullName = null,Object? imageUrl = freezed,Object? joinDate = freezed,Object? isLeft = null,Object? discountId = freezed,Object? discountAmount = freezed,Object? paymentState = freezed,Object? upcomingDueDate = freezed,Object? upcomingAmount = freezed,Object? billing = freezed,}) {
  return _then(_GroupStudent(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,joinDate: freezed == joinDate ? _self.joinDate : joinDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isLeft: null == isLeft ? _self.isLeft : isLeft // ignore: cast_nullable_to_non_nullable
as bool,discountId: freezed == discountId ? _self.discountId : discountId // ignore: cast_nullable_to_non_nullable
as int?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num?,paymentState: freezed == paymentState ? _self.paymentState : paymentState // ignore: cast_nullable_to_non_nullable
as PaymentState?,upcomingDueDate: freezed == upcomingDueDate ? _self.upcomingDueDate : upcomingDueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,upcomingAmount: freezed == upcomingAmount ? _self.upcomingAmount : upcomingAmount // ignore: cast_nullable_to_non_nullable
as num?,billing: freezed == billing ? _self.billing : billing // ignore: cast_nullable_to_non_nullable
as StudentBilling?,
  ));
}

/// Create a copy of GroupStudent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StudentBillingCopyWith<$Res>? get billing {
    if (_self.billing == null) {
    return null;
  }

  return $StudentBillingCopyWith<$Res>(_self.billing!, (value) {
    return _then(_self.copyWith(billing: value));
  });
}
}


/// @nodoc
mixin _$LeftGroupStudent {

@JsonKey(defaultValue: 0) int get studentId;@JsonKey(defaultValue: '') String get fullName;@JsonKey(name: 'imagePath', fromJson: fileUrl) String? get imageUrl;@JsonKey(fromJson: parseDate) DateTime? get leftDate;@JsonKey(fromJson: nonEmptyString) String? get leftReason;
/// Create a copy of LeftGroupStudent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LeftGroupStudentCopyWith<LeftGroupStudent> get copyWith => _$LeftGroupStudentCopyWithImpl<LeftGroupStudent>(this as LeftGroupStudent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LeftGroupStudent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LeftGroupStudent&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.leftDate, _this.leftDate) || other.leftDate == _this.leftDate)&&(identical(other.leftReason, _this.leftReason) || other.leftReason == _this.leftReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LeftGroupStudent;
  return Object.hash(runtimeType,_this.studentId,_this.fullName,_this.imageUrl,_this.leftDate,_this.leftReason);
}

@override
String toString() {
  final _this = this as LeftGroupStudent;
  return 'LeftGroupStudent(studentId: ${_this.studentId}, fullName: ${_this.fullName}, imageUrl: ${_this.imageUrl}, leftDate: ${_this.leftDate}, leftReason: ${_this.leftReason})';
}


}

/// @nodoc
abstract mixin class $LeftGroupStudentCopyWith<$Res>  {
  factory $LeftGroupStudentCopyWith(LeftGroupStudent value, $Res Function(LeftGroupStudent) _then) = _$LeftGroupStudentCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(defaultValue: '') String fullName,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(fromJson: parseDate) DateTime? leftDate,@JsonKey(fromJson: nonEmptyString) String? leftReason
});




}
/// @nodoc
class _$LeftGroupStudentCopyWithImpl<$Res>
    implements $LeftGroupStudentCopyWith<$Res> {
  _$LeftGroupStudentCopyWithImpl(this._self, this._then);

  final LeftGroupStudent _self;
  final $Res Function(LeftGroupStudent) _then;

/// Create a copy of LeftGroupStudent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,Object? fullName = null,Object? imageUrl = freezed,Object? leftDate = freezed,Object? leftReason = freezed,}) {
  return _then(LeftGroupStudent(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,leftDate: freezed == leftDate ? _self.leftDate : leftDate // ignore: cast_nullable_to_non_nullable
as DateTime?,leftReason: freezed == leftReason ? _self.leftReason : leftReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LeftGroupStudent].
extension LeftGroupStudentPatterns on LeftGroupStudent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LeftGroupStudent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LeftGroupStudent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LeftGroupStudent value)  $default,){
final _that = this;
switch (_that) {
case _LeftGroupStudent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LeftGroupStudent value)?  $default,){
final _that = this;
switch (_that) {
case _LeftGroupStudent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: parseDate)  DateTime? leftDate, @JsonKey(fromJson: nonEmptyString)  String? leftReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LeftGroupStudent() when $default != null:
return $default(_that.studentId,_that.fullName,_that.imageUrl,_that.leftDate,_that.leftReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: parseDate)  DateTime? leftDate, @JsonKey(fromJson: nonEmptyString)  String? leftReason)  $default,) {final _that = this;
switch (_that) {
case _LeftGroupStudent():
return $default(_that.studentId,_that.fullName,_that.imageUrl,_that.leftDate,_that.leftReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: parseDate)  DateTime? leftDate, @JsonKey(fromJson: nonEmptyString)  String? leftReason)?  $default,) {final _that = this;
switch (_that) {
case _LeftGroupStudent() when $default != null:
return $default(_that.studentId,_that.fullName,_that.imageUrl,_that.leftDate,_that.leftReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _LeftGroupStudent implements LeftGroupStudent {
  const _LeftGroupStudent({@JsonKey(defaultValue: 0) required this.studentId, @JsonKey(defaultValue: '') required this.fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl) this.imageUrl, @JsonKey(fromJson: parseDate) this.leftDate, @JsonKey(fromJson: nonEmptyString) this.leftReason});
  factory _LeftGroupStudent.fromJson(Map<String, dynamic> json) => _$LeftGroupStudentFromJson(json);

@override@JsonKey(defaultValue: 0) final  int studentId;
@override@JsonKey(defaultValue: '') final  String fullName;
@override@JsonKey(name: 'imagePath', fromJson: fileUrl) final  String? imageUrl;
@override@JsonKey(fromJson: parseDate) final  DateTime? leftDate;
@override@JsonKey(fromJson: nonEmptyString) final  String? leftReason;

/// Create a copy of LeftGroupStudent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LeftGroupStudentCopyWith<_LeftGroupStudent> get copyWith => __$LeftGroupStudentCopyWithImpl<_LeftGroupStudent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LeftGroupStudent&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.leftDate, leftDate) || other.leftDate == leftDate)&&(identical(other.leftReason, leftReason) || other.leftReason == leftReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId,fullName,imageUrl,leftDate,leftReason);
}

@override
String toString() {
    return 'LeftGroupStudent(studentId: $studentId, fullName: $fullName, imageUrl: $imageUrl, leftDate: $leftDate, leftReason: $leftReason)';
}


}

/// @nodoc
abstract mixin class _$LeftGroupStudentCopyWith<$Res> implements $LeftGroupStudentCopyWith<$Res> {
  factory _$LeftGroupStudentCopyWith(_LeftGroupStudent value, $Res Function(_LeftGroupStudent) _then) = __$LeftGroupStudentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(defaultValue: '') String fullName,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(fromJson: parseDate) DateTime? leftDate,@JsonKey(fromJson: nonEmptyString) String? leftReason
});




}
/// @nodoc
class __$LeftGroupStudentCopyWithImpl<$Res>
    implements _$LeftGroupStudentCopyWith<$Res> {
  __$LeftGroupStudentCopyWithImpl(this._self, this._then);

  final _LeftGroupStudent _self;
  final $Res Function(_LeftGroupStudent) _then;

/// Create a copy of LeftGroupStudent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,Object? fullName = null,Object? imageUrl = freezed,Object? leftDate = freezed,Object? leftReason = freezed,}) {
  return _then(_LeftGroupStudent(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,leftDate: freezed == leftDate ? _self.leftDate : leftDate // ignore: cast_nullable_to_non_nullable
as DateTime?,leftReason: freezed == leftReason ? _self.leftReason : leftReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

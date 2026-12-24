// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_control_issues.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SmsProblem {

@JsonKey(defaultValue: 0) int get smsLogId;@JsonKey(fromJson: parseDate) DateTime? get createdAt;/// `5` top-up, `16` refund, `17` cancellation.
@JsonKey(fromJson: SmsEventType.parse) SmsEventType? get eventType; int? get studentId;/// Already with "Parent: " in front for a parent.
@JsonKey(fromJson: nonEmptyString) String? get recipientName;@JsonKey(fromJson: nonEmptyString) String? get phoneNumber;/// `SmsLogStatus`: `1` failed, `2` blocked (no SMS balance), `4` skipped.
 int? get status;/// `SmsSkipReason`: `0` no phone, `1` and `2` switched off, `3` bad number, `5` demo branch.
 int? get skipReason;/// `SmsDeliveryStatus`: `2` undelivered, `3` expired.
 int? get deliveryStatus;
/// Create a copy of SmsProblem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SmsProblemCopyWith<SmsProblem> get copyWith => _$SmsProblemCopyWithImpl<SmsProblem>(this as SmsProblem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SmsProblem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SmsProblem&&(identical(other.smsLogId, _this.smsLogId) || other.smsLogId == _this.smsLogId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.eventType, _this.eventType) || other.eventType == _this.eventType)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.recipientName, _this.recipientName) || other.recipientName == _this.recipientName)&&(identical(other.phoneNumber, _this.phoneNumber) || other.phoneNumber == _this.phoneNumber)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.skipReason, _this.skipReason) || other.skipReason == _this.skipReason)&&(identical(other.deliveryStatus, _this.deliveryStatus) || other.deliveryStatus == _this.deliveryStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SmsProblem;
  return Object.hash(runtimeType,_this.smsLogId,_this.createdAt,_this.eventType,_this.studentId,_this.recipientName,_this.phoneNumber,_this.status,_this.skipReason,_this.deliveryStatus);
}

@override
String toString() {
  final _this = this as SmsProblem;
  return 'SmsProblem(smsLogId: ${_this.smsLogId}, createdAt: ${_this.createdAt}, eventType: ${_this.eventType}, studentId: ${_this.studentId}, recipientName: ${_this.recipientName}, phoneNumber: ${_this.phoneNumber}, status: ${_this.status}, skipReason: ${_this.skipReason}, deliveryStatus: ${_this.deliveryStatus})';
}


}

/// @nodoc
abstract mixin class $SmsProblemCopyWith<$Res>  {
  factory $SmsProblemCopyWith(SmsProblem value, $Res Function(SmsProblem) _then) = _$SmsProblemCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int smsLogId,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: SmsEventType.parse) SmsEventType? eventType, int? studentId,@JsonKey(fromJson: nonEmptyString) String? recipientName,@JsonKey(fromJson: nonEmptyString) String? phoneNumber, int? status, int? skipReason, int? deliveryStatus
});




}
/// @nodoc
class _$SmsProblemCopyWithImpl<$Res>
    implements $SmsProblemCopyWith<$Res> {
  _$SmsProblemCopyWithImpl(this._self, this._then);

  final SmsProblem _self;
  final $Res Function(SmsProblem) _then;

/// Create a copy of SmsProblem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? smsLogId = null,Object? createdAt = freezed,Object? eventType = freezed,Object? studentId = freezed,Object? recipientName = freezed,Object? phoneNumber = freezed,Object? status = freezed,Object? skipReason = freezed,Object? deliveryStatus = freezed,}) {
  return _then(SmsProblem(
smsLogId: null == smsLogId ? _self.smsLogId : smsLogId // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,eventType: freezed == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as SmsEventType?,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,recipientName: freezed == recipientName ? _self.recipientName : recipientName // ignore: cast_nullable_to_non_nullable
as String?,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as int?,skipReason: freezed == skipReason ? _self.skipReason : skipReason // ignore: cast_nullable_to_non_nullable
as int?,deliveryStatus: freezed == deliveryStatus ? _self.deliveryStatus : deliveryStatus // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [SmsProblem].
extension SmsProblemPatterns on SmsProblem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SmsProblem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SmsProblem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SmsProblem value)  $default,){
final _that = this;
switch (_that) {
case _SmsProblem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SmsProblem value)?  $default,){
final _that = this;
switch (_that) {
case _SmsProblem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int smsLogId, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: SmsEventType.parse)  SmsEventType? eventType,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? recipientName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber,  int? status,  int? skipReason,  int? deliveryStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SmsProblem() when $default != null:
return $default(_that.smsLogId,_that.createdAt,_that.eventType,_that.studentId,_that.recipientName,_that.phoneNumber,_that.status,_that.skipReason,_that.deliveryStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int smsLogId, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: SmsEventType.parse)  SmsEventType? eventType,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? recipientName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber,  int? status,  int? skipReason,  int? deliveryStatus)  $default,) {final _that = this;
switch (_that) {
case _SmsProblem():
return $default(_that.smsLogId,_that.createdAt,_that.eventType,_that.studentId,_that.recipientName,_that.phoneNumber,_that.status,_that.skipReason,_that.deliveryStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int smsLogId, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: SmsEventType.parse)  SmsEventType? eventType,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? recipientName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber,  int? status,  int? skipReason,  int? deliveryStatus)?  $default,) {final _that = this;
switch (_that) {
case _SmsProblem() when $default != null:
return $default(_that.smsLogId,_that.createdAt,_that.eventType,_that.studentId,_that.recipientName,_that.phoneNumber,_that.status,_that.skipReason,_that.deliveryStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _SmsProblem extends SmsProblem {
  const _SmsProblem({@JsonKey(defaultValue: 0) required this.smsLogId, @JsonKey(fromJson: parseDate) this.createdAt, @JsonKey(fromJson: SmsEventType.parse) this.eventType, this.studentId, @JsonKey(fromJson: nonEmptyString) this.recipientName, @JsonKey(fromJson: nonEmptyString) this.phoneNumber, this.status, this.skipReason, this.deliveryStatus}): super._();
  factory _SmsProblem.fromJson(Map<String, dynamic> json) => _$SmsProblemFromJson(json);

@override@JsonKey(defaultValue: 0) final  int smsLogId;
@override@JsonKey(fromJson: parseDate) final  DateTime? createdAt;
/// `5` top-up, `16` refund, `17` cancellation.
@override@JsonKey(fromJson: SmsEventType.parse) final  SmsEventType? eventType;
@override final  int? studentId;
/// Already with "Parent: " in front for a parent.
@override@JsonKey(fromJson: nonEmptyString) final  String? recipientName;
@override@JsonKey(fromJson: nonEmptyString) final  String? phoneNumber;
/// `SmsLogStatus`: `1` failed, `2` blocked (no SMS balance), `4` skipped.
@override final  int? status;
/// `SmsSkipReason`: `0` no phone, `1` and `2` switched off, `3` bad number, `5` demo branch.
@override final  int? skipReason;
/// `SmsDeliveryStatus`: `2` undelivered, `3` expired.
@override final  int? deliveryStatus;

/// Create a copy of SmsProblem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SmsProblemCopyWith<_SmsProblem> get copyWith => __$SmsProblemCopyWithImpl<_SmsProblem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SmsProblem&&(identical(other.smsLogId, smsLogId) || other.smsLogId == smsLogId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.eventType, eventType) || other.eventType == eventType)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.recipientName, recipientName) || other.recipientName == recipientName)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.status, status) || other.status == status)&&(identical(other.skipReason, skipReason) || other.skipReason == skipReason)&&(identical(other.deliveryStatus, deliveryStatus) || other.deliveryStatus == deliveryStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,smsLogId,createdAt,eventType,studentId,recipientName,phoneNumber,status,skipReason,deliveryStatus);
}

@override
String toString() {
    return 'SmsProblem(smsLogId: $smsLogId, createdAt: $createdAt, eventType: $eventType, studentId: $studentId, recipientName: $recipientName, phoneNumber: $phoneNumber, status: $status, skipReason: $skipReason, deliveryStatus: $deliveryStatus)';
}


}

/// @nodoc
abstract mixin class _$SmsProblemCopyWith<$Res> implements $SmsProblemCopyWith<$Res> {
  factory _$SmsProblemCopyWith(_SmsProblem value, $Res Function(_SmsProblem) _then) = __$SmsProblemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int smsLogId,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: SmsEventType.parse) SmsEventType? eventType, int? studentId,@JsonKey(fromJson: nonEmptyString) String? recipientName,@JsonKey(fromJson: nonEmptyString) String? phoneNumber, int? status, int? skipReason, int? deliveryStatus
});




}
/// @nodoc
class __$SmsProblemCopyWithImpl<$Res>
    implements _$SmsProblemCopyWith<$Res> {
  __$SmsProblemCopyWithImpl(this._self, this._then);

  final _SmsProblem _self;
  final $Res Function(_SmsProblem) _then;

/// Create a copy of SmsProblem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? smsLogId = null,Object? createdAt = freezed,Object? eventType = freezed,Object? studentId = freezed,Object? recipientName = freezed,Object? phoneNumber = freezed,Object? status = freezed,Object? skipReason = freezed,Object? deliveryStatus = freezed,}) {
  return _then(_SmsProblem(
smsLogId: null == smsLogId ? _self.smsLogId : smsLogId // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,eventType: freezed == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as SmsEventType?,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,recipientName: freezed == recipientName ? _self.recipientName : recipientName // ignore: cast_nullable_to_non_nullable
as String?,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as int?,skipReason: freezed == skipReason ? _self.skipReason : skipReason // ignore: cast_nullable_to_non_nullable
as int?,deliveryStatus: freezed == deliveryStatus ? _self.deliveryStatus : deliveryStatus // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$SuspiciousPhoneStudent {

 int? get studentId;@JsonKey(fromJson: nonEmptyString) String? get studentName; bool get isGuardianPhone;
/// Create a copy of SuspiciousPhoneStudent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuspiciousPhoneStudentCopyWith<SuspiciousPhoneStudent> get copyWith => _$SuspiciousPhoneStudentCopyWithImpl<SuspiciousPhoneStudent>(this as SuspiciousPhoneStudent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SuspiciousPhoneStudent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SuspiciousPhoneStudent&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.studentName, _this.studentName) || other.studentName == _this.studentName)&&(identical(other.isGuardianPhone, _this.isGuardianPhone) || other.isGuardianPhone == _this.isGuardianPhone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SuspiciousPhoneStudent;
  return Object.hash(runtimeType,_this.studentId,_this.studentName,_this.isGuardianPhone);
}

@override
String toString() {
  final _this = this as SuspiciousPhoneStudent;
  return 'SuspiciousPhoneStudent(studentId: ${_this.studentId}, studentName: ${_this.studentName}, isGuardianPhone: ${_this.isGuardianPhone})';
}


}

/// @nodoc
abstract mixin class $SuspiciousPhoneStudentCopyWith<$Res>  {
  factory $SuspiciousPhoneStudentCopyWith(SuspiciousPhoneStudent value, $Res Function(SuspiciousPhoneStudent) _then) = _$SuspiciousPhoneStudentCopyWithImpl;
@useResult
$Res call({
 int? studentId,@JsonKey(fromJson: nonEmptyString) String? studentName, bool isGuardianPhone
});




}
/// @nodoc
class _$SuspiciousPhoneStudentCopyWithImpl<$Res>
    implements $SuspiciousPhoneStudentCopyWith<$Res> {
  _$SuspiciousPhoneStudentCopyWithImpl(this._self, this._then);

  final SuspiciousPhoneStudent _self;
  final $Res Function(SuspiciousPhoneStudent) _then;

/// Create a copy of SuspiciousPhoneStudent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = freezed,Object? studentName = freezed,Object? isGuardianPhone = null,}) {
  return _then(SuspiciousPhoneStudent(
studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,studentName: freezed == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String?,isGuardianPhone: null == isGuardianPhone ? _self.isGuardianPhone : isGuardianPhone // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SuspiciousPhoneStudent].
extension SuspiciousPhoneStudentPatterns on SuspiciousPhoneStudent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SuspiciousPhoneStudent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SuspiciousPhoneStudent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SuspiciousPhoneStudent value)  $default,){
final _that = this;
switch (_that) {
case _SuspiciousPhoneStudent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SuspiciousPhoneStudent value)?  $default,){
final _that = this;
switch (_that) {
case _SuspiciousPhoneStudent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName,  bool isGuardianPhone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SuspiciousPhoneStudent() when $default != null:
return $default(_that.studentId,_that.studentName,_that.isGuardianPhone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName,  bool isGuardianPhone)  $default,) {final _that = this;
switch (_that) {
case _SuspiciousPhoneStudent():
return $default(_that.studentId,_that.studentName,_that.isGuardianPhone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName,  bool isGuardianPhone)?  $default,) {final _that = this;
switch (_that) {
case _SuspiciousPhoneStudent() when $default != null:
return $default(_that.studentId,_that.studentName,_that.isGuardianPhone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _SuspiciousPhoneStudent implements SuspiciousPhoneStudent {
  const _SuspiciousPhoneStudent({this.studentId, @JsonKey(fromJson: nonEmptyString) this.studentName, this.isGuardianPhone = false});
  factory _SuspiciousPhoneStudent.fromJson(Map<String, dynamic> json) => _$SuspiciousPhoneStudentFromJson(json);

@override final  int? studentId;
@override@JsonKey(fromJson: nonEmptyString) final  String? studentName;
@override@JsonKey() final  bool isGuardianPhone;

/// Create a copy of SuspiciousPhoneStudent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SuspiciousPhoneStudentCopyWith<_SuspiciousPhoneStudent> get copyWith => __$SuspiciousPhoneStudentCopyWithImpl<_SuspiciousPhoneStudent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SuspiciousPhoneStudent&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.studentName, studentName) || other.studentName == studentName)&&(identical(other.isGuardianPhone, isGuardianPhone) || other.isGuardianPhone == isGuardianPhone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId,studentName,isGuardianPhone);
}

@override
String toString() {
    return 'SuspiciousPhoneStudent(studentId: $studentId, studentName: $studentName, isGuardianPhone: $isGuardianPhone)';
}


}

/// @nodoc
abstract mixin class _$SuspiciousPhoneStudentCopyWith<$Res> implements $SuspiciousPhoneStudentCopyWith<$Res> {
  factory _$SuspiciousPhoneStudentCopyWith(_SuspiciousPhoneStudent value, $Res Function(_SuspiciousPhoneStudent) _then) = __$SuspiciousPhoneStudentCopyWithImpl;
@override @useResult
$Res call({
 int? studentId,@JsonKey(fromJson: nonEmptyString) String? studentName, bool isGuardianPhone
});




}
/// @nodoc
class __$SuspiciousPhoneStudentCopyWithImpl<$Res>
    implements _$SuspiciousPhoneStudentCopyWith<$Res> {
  __$SuspiciousPhoneStudentCopyWithImpl(this._self, this._then);

  final _SuspiciousPhoneStudent _self;
  final $Res Function(_SuspiciousPhoneStudent) _then;

/// Create a copy of SuspiciousPhoneStudent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = freezed,Object? studentName = freezed,Object? isGuardianPhone = null,}) {
  return _then(_SuspiciousPhoneStudent(
studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,studentName: freezed == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String?,isGuardianPhone: null == isGuardianPhone ? _self.isGuardianPhone : isGuardianPhone // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$SuspiciousPhone {

@JsonKey(fromJson: nonEmptyString) String? get phone;@JsonKey(fromJson: SuspiciousPhoneReason.fromValue) SuspiciousPhoneReason? get reason;@JsonKey(fromJson: nonEmptyString) String? get employeeName;@JsonKey(fromJson: nonEmptyString) String? get oldPhone;@JsonKey(fromJson: parseDate) DateTime? get changedAt;@JsonKey(fromJson: nonEmptyString) String? get changedByName;@JsonKey(readValue: objectList) List<SuspiciousPhoneStudent> get students;
/// Create a copy of SuspiciousPhone
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuspiciousPhoneCopyWith<SuspiciousPhone> get copyWith => _$SuspiciousPhoneCopyWithImpl<SuspiciousPhone>(this as SuspiciousPhone, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SuspiciousPhone;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SuspiciousPhone&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.employeeName, _this.employeeName) || other.employeeName == _this.employeeName)&&(identical(other.oldPhone, _this.oldPhone) || other.oldPhone == _this.oldPhone)&&(identical(other.changedAt, _this.changedAt) || other.changedAt == _this.changedAt)&&(identical(other.changedByName, _this.changedByName) || other.changedByName == _this.changedByName)&&const DeepCollectionEquality().equals(other.students, _this.students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SuspiciousPhone;
  return Object.hash(runtimeType,_this.phone,_this.reason,_this.employeeName,_this.oldPhone,_this.changedAt,_this.changedByName,const DeepCollectionEquality().hash(_this.students));
}

@override
String toString() {
  final _this = this as SuspiciousPhone;
  return 'SuspiciousPhone(phone: ${_this.phone}, reason: ${_this.reason}, employeeName: ${_this.employeeName}, oldPhone: ${_this.oldPhone}, changedAt: ${_this.changedAt}, changedByName: ${_this.changedByName}, students: ${_this.students})';
}


}

/// @nodoc
abstract mixin class $SuspiciousPhoneCopyWith<$Res>  {
  factory $SuspiciousPhoneCopyWith(SuspiciousPhone value, $Res Function(SuspiciousPhone) _then) = _$SuspiciousPhoneCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: nonEmptyString) String? phone,@JsonKey(fromJson: SuspiciousPhoneReason.fromValue) SuspiciousPhoneReason? reason,@JsonKey(fromJson: nonEmptyString) String? employeeName,@JsonKey(fromJson: nonEmptyString) String? oldPhone,@JsonKey(fromJson: parseDate) DateTime? changedAt,@JsonKey(fromJson: nonEmptyString) String? changedByName,@JsonKey(readValue: objectList) List<SuspiciousPhoneStudent> students
});




}
/// @nodoc
class _$SuspiciousPhoneCopyWithImpl<$Res>
    implements $SuspiciousPhoneCopyWith<$Res> {
  _$SuspiciousPhoneCopyWithImpl(this._self, this._then);

  final SuspiciousPhone _self;
  final $Res Function(SuspiciousPhone) _then;

/// Create a copy of SuspiciousPhone
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phone = freezed,Object? reason = freezed,Object? employeeName = freezed,Object? oldPhone = freezed,Object? changedAt = freezed,Object? changedByName = freezed,Object? students = null,}) {
  return _then(SuspiciousPhone(
phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as SuspiciousPhoneReason?,employeeName: freezed == employeeName ? _self.employeeName : employeeName // ignore: cast_nullable_to_non_nullable
as String?,oldPhone: freezed == oldPhone ? _self.oldPhone : oldPhone // ignore: cast_nullable_to_non_nullable
as String?,changedAt: freezed == changedAt ? _self.changedAt : changedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,changedByName: freezed == changedByName ? _self.changedByName : changedByName // ignore: cast_nullable_to_non_nullable
as String?,students: null == students ? _self.students : students // ignore: cast_nullable_to_non_nullable
as List<SuspiciousPhoneStudent>,
  ));
}

}


/// Adds pattern-matching-related methods to [SuspiciousPhone].
extension SuspiciousPhonePatterns on SuspiciousPhone {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SuspiciousPhone value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SuspiciousPhone() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SuspiciousPhone value)  $default,){
final _that = this;
switch (_that) {
case _SuspiciousPhone():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SuspiciousPhone value)?  $default,){
final _that = this;
switch (_that) {
case _SuspiciousPhone() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: SuspiciousPhoneReason.fromValue)  SuspiciousPhoneReason? reason, @JsonKey(fromJson: nonEmptyString)  String? employeeName, @JsonKey(fromJson: nonEmptyString)  String? oldPhone, @JsonKey(fromJson: parseDate)  DateTime? changedAt, @JsonKey(fromJson: nonEmptyString)  String? changedByName, @JsonKey(readValue: objectList)  List<SuspiciousPhoneStudent> students)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SuspiciousPhone() when $default != null:
return $default(_that.phone,_that.reason,_that.employeeName,_that.oldPhone,_that.changedAt,_that.changedByName,_that.students);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: SuspiciousPhoneReason.fromValue)  SuspiciousPhoneReason? reason, @JsonKey(fromJson: nonEmptyString)  String? employeeName, @JsonKey(fromJson: nonEmptyString)  String? oldPhone, @JsonKey(fromJson: parseDate)  DateTime? changedAt, @JsonKey(fromJson: nonEmptyString)  String? changedByName, @JsonKey(readValue: objectList)  List<SuspiciousPhoneStudent> students)  $default,) {final _that = this;
switch (_that) {
case _SuspiciousPhone():
return $default(_that.phone,_that.reason,_that.employeeName,_that.oldPhone,_that.changedAt,_that.changedByName,_that.students);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: SuspiciousPhoneReason.fromValue)  SuspiciousPhoneReason? reason, @JsonKey(fromJson: nonEmptyString)  String? employeeName, @JsonKey(fromJson: nonEmptyString)  String? oldPhone, @JsonKey(fromJson: parseDate)  DateTime? changedAt, @JsonKey(fromJson: nonEmptyString)  String? changedByName, @JsonKey(readValue: objectList)  List<SuspiciousPhoneStudent> students)?  $default,) {final _that = this;
switch (_that) {
case _SuspiciousPhone() when $default != null:
return $default(_that.phone,_that.reason,_that.employeeName,_that.oldPhone,_that.changedAt,_that.changedByName,_that.students);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _SuspiciousPhone implements SuspiciousPhone {
  const _SuspiciousPhone({@JsonKey(fromJson: nonEmptyString) this.phone, @JsonKey(fromJson: SuspiciousPhoneReason.fromValue) this.reason, @JsonKey(fromJson: nonEmptyString) this.employeeName, @JsonKey(fromJson: nonEmptyString) this.oldPhone, @JsonKey(fromJson: parseDate) this.changedAt, @JsonKey(fromJson: nonEmptyString) this.changedByName, @JsonKey(readValue: objectList)  List<SuspiciousPhoneStudent> students = const <SuspiciousPhoneStudent>[]}): _students = students;
  factory _SuspiciousPhone.fromJson(Map<String, dynamic> json) => _$SuspiciousPhoneFromJson(json);

@override@JsonKey(fromJson: nonEmptyString) final  String? phone;
@override@JsonKey(fromJson: SuspiciousPhoneReason.fromValue) final  SuspiciousPhoneReason? reason;
@override@JsonKey(fromJson: nonEmptyString) final  String? employeeName;
@override@JsonKey(fromJson: nonEmptyString) final  String? oldPhone;
@override@JsonKey(fromJson: parseDate) final  DateTime? changedAt;
@override@JsonKey(fromJson: nonEmptyString) final  String? changedByName;
 final  List<SuspiciousPhoneStudent> _students;
@override@JsonKey(readValue: objectList) List<SuspiciousPhoneStudent> get students {
  if (_students is EqualUnmodifiableListView) return _students;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_students);
}


/// Create a copy of SuspiciousPhone
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SuspiciousPhoneCopyWith<_SuspiciousPhone> get copyWith => __$SuspiciousPhoneCopyWithImpl<_SuspiciousPhone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SuspiciousPhone&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.employeeName, employeeName) || other.employeeName == employeeName)&&(identical(other.oldPhone, oldPhone) || other.oldPhone == oldPhone)&&(identical(other.changedAt, changedAt) || other.changedAt == changedAt)&&(identical(other.changedByName, changedByName) || other.changedByName == changedByName)&&const DeepCollectionEquality().equals(other.students, _students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,phone,reason,employeeName,oldPhone,changedAt,changedByName,const DeepCollectionEquality().hash(_students));
}

@override
String toString() {
    return 'SuspiciousPhone(phone: $phone, reason: $reason, employeeName: $employeeName, oldPhone: $oldPhone, changedAt: $changedAt, changedByName: $changedByName, students: $students)';
}


}

/// @nodoc
abstract mixin class _$SuspiciousPhoneCopyWith<$Res> implements $SuspiciousPhoneCopyWith<$Res> {
  factory _$SuspiciousPhoneCopyWith(_SuspiciousPhone value, $Res Function(_SuspiciousPhone) _then) = __$SuspiciousPhoneCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: nonEmptyString) String? phone,@JsonKey(fromJson: SuspiciousPhoneReason.fromValue) SuspiciousPhoneReason? reason,@JsonKey(fromJson: nonEmptyString) String? employeeName,@JsonKey(fromJson: nonEmptyString) String? oldPhone,@JsonKey(fromJson: parseDate) DateTime? changedAt,@JsonKey(fromJson: nonEmptyString) String? changedByName,@JsonKey(readValue: objectList) List<SuspiciousPhoneStudent> students
});




}
/// @nodoc
class __$SuspiciousPhoneCopyWithImpl<$Res>
    implements _$SuspiciousPhoneCopyWith<$Res> {
  __$SuspiciousPhoneCopyWithImpl(this._self, this._then);

  final _SuspiciousPhone _self;
  final $Res Function(_SuspiciousPhone) _then;

/// Create a copy of SuspiciousPhone
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phone = freezed,Object? reason = freezed,Object? employeeName = freezed,Object? oldPhone = freezed,Object? changedAt = freezed,Object? changedByName = freezed,Object? students = null,}) {
  return _then(_SuspiciousPhone(
phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as SuspiciousPhoneReason?,employeeName: freezed == employeeName ? _self.employeeName : employeeName // ignore: cast_nullable_to_non_nullable
as String?,oldPhone: freezed == oldPhone ? _self.oldPhone : oldPhone // ignore: cast_nullable_to_non_nullable
as String?,changedAt: freezed == changedAt ? _self.changedAt : changedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,changedByName: freezed == changedByName ? _self.changedByName : changedByName // ignore: cast_nullable_to_non_nullable
as String?,students: null == students ? _self._students : students // ignore: cast_nullable_to_non_nullable
as List<SuspiciousPhoneStudent>,
  ));
}


}


/// @nodoc
mixin _$ChargeAnomaly {

@JsonKey(fromJson: ChargeAnomalyKind.fromValue) ChargeAnomalyKind? get kind; int? get studentId;@JsonKey(fromJson: nonEmptyString) String? get studentName;/// A course group or a cluster group: one of the two.
 int? get groupId; int? get clusterGroupId;@JsonKey(fromJson: nonEmptyString) String? get groupName;@JsonKey(fromJson: parseDate) DateTime? get periodStart;/// The day the next period starts.
@JsonKey(fromJson: parseDate) DateTime? get periodEnd; num get cycleAmount;/// [cycleAmount] before a transfer rounded it to whole somoni; `null`: it was not rounded.
 num? get exactCycleAmount; num? get chargedAmount;@JsonKey(fromJson: parseDate) DateTime? get leftDate;@JsonKey(readValue: objectList) List<CashEntry> get charges;
/// Create a copy of ChargeAnomaly
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChargeAnomalyCopyWith<ChargeAnomaly> get copyWith => _$ChargeAnomalyCopyWithImpl<ChargeAnomaly>(this as ChargeAnomaly, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChargeAnomaly;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChargeAnomaly&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.studentName, _this.studentName) || other.studentName == _this.studentName)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.clusterGroupId, _this.clusterGroupId) || other.clusterGroupId == _this.clusterGroupId)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.periodStart, _this.periodStart) || other.periodStart == _this.periodStart)&&(identical(other.periodEnd, _this.periodEnd) || other.periodEnd == _this.periodEnd)&&(identical(other.cycleAmount, _this.cycleAmount) || other.cycleAmount == _this.cycleAmount)&&(identical(other.exactCycleAmount, _this.exactCycleAmount) || other.exactCycleAmount == _this.exactCycleAmount)&&(identical(other.chargedAmount, _this.chargedAmount) || other.chargedAmount == _this.chargedAmount)&&(identical(other.leftDate, _this.leftDate) || other.leftDate == _this.leftDate)&&const DeepCollectionEquality().equals(other.charges, _this.charges));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChargeAnomaly;
  return Object.hash(runtimeType,_this.kind,_this.studentId,_this.studentName,_this.groupId,_this.clusterGroupId,_this.groupName,_this.periodStart,_this.periodEnd,_this.cycleAmount,_this.exactCycleAmount,_this.chargedAmount,_this.leftDate,const DeepCollectionEquality().hash(_this.charges));
}

@override
String toString() {
  final _this = this as ChargeAnomaly;
  return 'ChargeAnomaly(kind: ${_this.kind}, studentId: ${_this.studentId}, studentName: ${_this.studentName}, groupId: ${_this.groupId}, clusterGroupId: ${_this.clusterGroupId}, groupName: ${_this.groupName}, periodStart: ${_this.periodStart}, periodEnd: ${_this.periodEnd}, cycleAmount: ${_this.cycleAmount}, exactCycleAmount: ${_this.exactCycleAmount}, chargedAmount: ${_this.chargedAmount}, leftDate: ${_this.leftDate}, charges: ${_this.charges})';
}


}

/// @nodoc
abstract mixin class $ChargeAnomalyCopyWith<$Res>  {
  factory $ChargeAnomalyCopyWith(ChargeAnomaly value, $Res Function(ChargeAnomaly) _then) = _$ChargeAnomalyCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: ChargeAnomalyKind.fromValue) ChargeAnomalyKind? kind, int? studentId,@JsonKey(fromJson: nonEmptyString) String? studentName, int? groupId, int? clusterGroupId,@JsonKey(fromJson: nonEmptyString) String? groupName,@JsonKey(fromJson: parseDate) DateTime? periodStart,@JsonKey(fromJson: parseDate) DateTime? periodEnd, num cycleAmount, num? exactCycleAmount, num? chargedAmount,@JsonKey(fromJson: parseDate) DateTime? leftDate,@JsonKey(readValue: objectList) List<CashEntry> charges
});




}
/// @nodoc
class _$ChargeAnomalyCopyWithImpl<$Res>
    implements $ChargeAnomalyCopyWith<$Res> {
  _$ChargeAnomalyCopyWithImpl(this._self, this._then);

  final ChargeAnomaly _self;
  final $Res Function(ChargeAnomaly) _then;

/// Create a copy of ChargeAnomaly
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = freezed,Object? studentId = freezed,Object? studentName = freezed,Object? groupId = freezed,Object? clusterGroupId = freezed,Object? groupName = freezed,Object? periodStart = freezed,Object? periodEnd = freezed,Object? cycleAmount = null,Object? exactCycleAmount = freezed,Object? chargedAmount = freezed,Object? leftDate = freezed,Object? charges = null,}) {
  return _then(ChargeAnomaly(
kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ChargeAnomalyKind?,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,studentName: freezed == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,groupName: freezed == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String?,periodStart: freezed == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,periodEnd: freezed == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,cycleAmount: null == cycleAmount ? _self.cycleAmount : cycleAmount // ignore: cast_nullable_to_non_nullable
as num,exactCycleAmount: freezed == exactCycleAmount ? _self.exactCycleAmount : exactCycleAmount // ignore: cast_nullable_to_non_nullable
as num?,chargedAmount: freezed == chargedAmount ? _self.chargedAmount : chargedAmount // ignore: cast_nullable_to_non_nullable
as num?,leftDate: freezed == leftDate ? _self.leftDate : leftDate // ignore: cast_nullable_to_non_nullable
as DateTime?,charges: null == charges ? _self.charges : charges // ignore: cast_nullable_to_non_nullable
as List<CashEntry>,
  ));
}

}


/// Adds pattern-matching-related methods to [ChargeAnomaly].
extension ChargeAnomalyPatterns on ChargeAnomaly {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChargeAnomaly value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChargeAnomaly() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChargeAnomaly value)  $default,){
final _that = this;
switch (_that) {
case _ChargeAnomaly():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChargeAnomaly value)?  $default,){
final _that = this;
switch (_that) {
case _ChargeAnomaly() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: ChargeAnomalyKind.fromValue)  ChargeAnomalyKind? kind,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName,  int? groupId,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? groupName, @JsonKey(fromJson: parseDate)  DateTime? periodStart, @JsonKey(fromJson: parseDate)  DateTime? periodEnd,  num cycleAmount,  num? exactCycleAmount,  num? chargedAmount, @JsonKey(fromJson: parseDate)  DateTime? leftDate, @JsonKey(readValue: objectList)  List<CashEntry> charges)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChargeAnomaly() when $default != null:
return $default(_that.kind,_that.studentId,_that.studentName,_that.groupId,_that.clusterGroupId,_that.groupName,_that.periodStart,_that.periodEnd,_that.cycleAmount,_that.exactCycleAmount,_that.chargedAmount,_that.leftDate,_that.charges);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: ChargeAnomalyKind.fromValue)  ChargeAnomalyKind? kind,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName,  int? groupId,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? groupName, @JsonKey(fromJson: parseDate)  DateTime? periodStart, @JsonKey(fromJson: parseDate)  DateTime? periodEnd,  num cycleAmount,  num? exactCycleAmount,  num? chargedAmount, @JsonKey(fromJson: parseDate)  DateTime? leftDate, @JsonKey(readValue: objectList)  List<CashEntry> charges)  $default,) {final _that = this;
switch (_that) {
case _ChargeAnomaly():
return $default(_that.kind,_that.studentId,_that.studentName,_that.groupId,_that.clusterGroupId,_that.groupName,_that.periodStart,_that.periodEnd,_that.cycleAmount,_that.exactCycleAmount,_that.chargedAmount,_that.leftDate,_that.charges);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: ChargeAnomalyKind.fromValue)  ChargeAnomalyKind? kind,  int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName,  int? groupId,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? groupName, @JsonKey(fromJson: parseDate)  DateTime? periodStart, @JsonKey(fromJson: parseDate)  DateTime? periodEnd,  num cycleAmount,  num? exactCycleAmount,  num? chargedAmount, @JsonKey(fromJson: parseDate)  DateTime? leftDate, @JsonKey(readValue: objectList)  List<CashEntry> charges)?  $default,) {final _that = this;
switch (_that) {
case _ChargeAnomaly() when $default != null:
return $default(_that.kind,_that.studentId,_that.studentName,_that.groupId,_that.clusterGroupId,_that.groupName,_that.periodStart,_that.periodEnd,_that.cycleAmount,_that.exactCycleAmount,_that.chargedAmount,_that.leftDate,_that.charges);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ChargeAnomaly implements ChargeAnomaly {
  const _ChargeAnomaly({@JsonKey(fromJson: ChargeAnomalyKind.fromValue) this.kind, this.studentId, @JsonKey(fromJson: nonEmptyString) this.studentName, this.groupId, this.clusterGroupId, @JsonKey(fromJson: nonEmptyString) this.groupName, @JsonKey(fromJson: parseDate) this.periodStart, @JsonKey(fromJson: parseDate) this.periodEnd, this.cycleAmount = 0, this.exactCycleAmount, this.chargedAmount, @JsonKey(fromJson: parseDate) this.leftDate, @JsonKey(readValue: objectList)  List<CashEntry> charges = const <CashEntry>[]}): _charges = charges;
  factory _ChargeAnomaly.fromJson(Map<String, dynamic> json) => _$ChargeAnomalyFromJson(json);

@override@JsonKey(fromJson: ChargeAnomalyKind.fromValue) final  ChargeAnomalyKind? kind;
@override final  int? studentId;
@override@JsonKey(fromJson: nonEmptyString) final  String? studentName;
/// A course group or a cluster group: one of the two.
@override final  int? groupId;
@override final  int? clusterGroupId;
@override@JsonKey(fromJson: nonEmptyString) final  String? groupName;
@override@JsonKey(fromJson: parseDate) final  DateTime? periodStart;
/// The day the next period starts.
@override@JsonKey(fromJson: parseDate) final  DateTime? periodEnd;
@override@JsonKey() final  num cycleAmount;
/// [cycleAmount] before a transfer rounded it to whole somoni; `null`: it was not rounded.
@override final  num? exactCycleAmount;
@override final  num? chargedAmount;
@override@JsonKey(fromJson: parseDate) final  DateTime? leftDate;
 final  List<CashEntry> _charges;
@override@JsonKey(readValue: objectList) List<CashEntry> get charges {
  if (_charges is EqualUnmodifiableListView) return _charges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_charges);
}


/// Create a copy of ChargeAnomaly
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChargeAnomalyCopyWith<_ChargeAnomaly> get copyWith => __$ChargeAnomalyCopyWithImpl<_ChargeAnomaly>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChargeAnomaly&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.studentName, studentName) || other.studentName == studentName)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.clusterGroupId, clusterGroupId) || other.clusterGroupId == clusterGroupId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.periodStart, periodStart) || other.periodStart == periodStart)&&(identical(other.periodEnd, periodEnd) || other.periodEnd == periodEnd)&&(identical(other.cycleAmount, cycleAmount) || other.cycleAmount == cycleAmount)&&(identical(other.exactCycleAmount, exactCycleAmount) || other.exactCycleAmount == exactCycleAmount)&&(identical(other.chargedAmount, chargedAmount) || other.chargedAmount == chargedAmount)&&(identical(other.leftDate, leftDate) || other.leftDate == leftDate)&&const DeepCollectionEquality().equals(other.charges, _charges));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,studentId,studentName,groupId,clusterGroupId,groupName,periodStart,periodEnd,cycleAmount,exactCycleAmount,chargedAmount,leftDate,const DeepCollectionEquality().hash(_charges));
}

@override
String toString() {
    return 'ChargeAnomaly(kind: $kind, studentId: $studentId, studentName: $studentName, groupId: $groupId, clusterGroupId: $clusterGroupId, groupName: $groupName, periodStart: $periodStart, periodEnd: $periodEnd, cycleAmount: $cycleAmount, exactCycleAmount: $exactCycleAmount, chargedAmount: $chargedAmount, leftDate: $leftDate, charges: $charges)';
}


}

/// @nodoc
abstract mixin class _$ChargeAnomalyCopyWith<$Res> implements $ChargeAnomalyCopyWith<$Res> {
  factory _$ChargeAnomalyCopyWith(_ChargeAnomaly value, $Res Function(_ChargeAnomaly) _then) = __$ChargeAnomalyCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: ChargeAnomalyKind.fromValue) ChargeAnomalyKind? kind, int? studentId,@JsonKey(fromJson: nonEmptyString) String? studentName, int? groupId, int? clusterGroupId,@JsonKey(fromJson: nonEmptyString) String? groupName,@JsonKey(fromJson: parseDate) DateTime? periodStart,@JsonKey(fromJson: parseDate) DateTime? periodEnd, num cycleAmount, num? exactCycleAmount, num? chargedAmount,@JsonKey(fromJson: parseDate) DateTime? leftDate,@JsonKey(readValue: objectList) List<CashEntry> charges
});




}
/// @nodoc
class __$ChargeAnomalyCopyWithImpl<$Res>
    implements _$ChargeAnomalyCopyWith<$Res> {
  __$ChargeAnomalyCopyWithImpl(this._self, this._then);

  final _ChargeAnomaly _self;
  final $Res Function(_ChargeAnomaly) _then;

/// Create a copy of ChargeAnomaly
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = freezed,Object? studentId = freezed,Object? studentName = freezed,Object? groupId = freezed,Object? clusterGroupId = freezed,Object? groupName = freezed,Object? periodStart = freezed,Object? periodEnd = freezed,Object? cycleAmount = null,Object? exactCycleAmount = freezed,Object? chargedAmount = freezed,Object? leftDate = freezed,Object? charges = null,}) {
  return _then(_ChargeAnomaly(
kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ChargeAnomalyKind?,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,studentName: freezed == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,groupName: freezed == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String?,periodStart: freezed == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,periodEnd: freezed == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,cycleAmount: null == cycleAmount ? _self.cycleAmount : cycleAmount // ignore: cast_nullable_to_non_nullable
as num,exactCycleAmount: freezed == exactCycleAmount ? _self.exactCycleAmount : exactCycleAmount // ignore: cast_nullable_to_non_nullable
as num?,chargedAmount: freezed == chargedAmount ? _self.chargedAmount : chargedAmount // ignore: cast_nullable_to_non_nullable
as num?,leftDate: freezed == leftDate ? _self.leftDate : leftDate // ignore: cast_nullable_to_non_nullable
as DateTime?,charges: null == charges ? _self._charges : charges // ignore: cast_nullable_to_non_nullable
as List<CashEntry>,
  ));
}


}


/// @nodoc
mixin _$AttendingNotPaying {

 int? get studentId;@JsonKey(fromJson: nonEmptyString) String? get studentName;/// A course group or a cluster group: one of the two.
 int? get groupId; int? get clusterGroupId;@JsonKey(fromJson: nonEmptyString) String? get groupName; int get attendedLessons; int get unpaidLessons;@JsonKey(fromJson: parseDate) DateTime? get firstUnpaidDate;@JsonKey(fromJson: parseDate) DateTime? get lastUnpaidDate;/// Some of the days have no billing period at all: nothing was charged, the strongest signal.
 bool get hasLessonsWithoutBilling; num get overdueAmount; num get walletBalance;
/// Create a copy of AttendingNotPaying
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendingNotPayingCopyWith<AttendingNotPaying> get copyWith => _$AttendingNotPayingCopyWithImpl<AttendingNotPaying>(this as AttendingNotPaying, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AttendingNotPaying;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendingNotPaying&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.studentName, _this.studentName) || other.studentName == _this.studentName)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.clusterGroupId, _this.clusterGroupId) || other.clusterGroupId == _this.clusterGroupId)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.attendedLessons, _this.attendedLessons) || other.attendedLessons == _this.attendedLessons)&&(identical(other.unpaidLessons, _this.unpaidLessons) || other.unpaidLessons == _this.unpaidLessons)&&(identical(other.firstUnpaidDate, _this.firstUnpaidDate) || other.firstUnpaidDate == _this.firstUnpaidDate)&&(identical(other.lastUnpaidDate, _this.lastUnpaidDate) || other.lastUnpaidDate == _this.lastUnpaidDate)&&(identical(other.hasLessonsWithoutBilling, _this.hasLessonsWithoutBilling) || other.hasLessonsWithoutBilling == _this.hasLessonsWithoutBilling)&&(identical(other.overdueAmount, _this.overdueAmount) || other.overdueAmount == _this.overdueAmount)&&(identical(other.walletBalance, _this.walletBalance) || other.walletBalance == _this.walletBalance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AttendingNotPaying;
  return Object.hash(runtimeType,_this.studentId,_this.studentName,_this.groupId,_this.clusterGroupId,_this.groupName,_this.attendedLessons,_this.unpaidLessons,_this.firstUnpaidDate,_this.lastUnpaidDate,_this.hasLessonsWithoutBilling,_this.overdueAmount,_this.walletBalance);
}

@override
String toString() {
  final _this = this as AttendingNotPaying;
  return 'AttendingNotPaying(studentId: ${_this.studentId}, studentName: ${_this.studentName}, groupId: ${_this.groupId}, clusterGroupId: ${_this.clusterGroupId}, groupName: ${_this.groupName}, attendedLessons: ${_this.attendedLessons}, unpaidLessons: ${_this.unpaidLessons}, firstUnpaidDate: ${_this.firstUnpaidDate}, lastUnpaidDate: ${_this.lastUnpaidDate}, hasLessonsWithoutBilling: ${_this.hasLessonsWithoutBilling}, overdueAmount: ${_this.overdueAmount}, walletBalance: ${_this.walletBalance})';
}


}

/// @nodoc
abstract mixin class $AttendingNotPayingCopyWith<$Res>  {
  factory $AttendingNotPayingCopyWith(AttendingNotPaying value, $Res Function(AttendingNotPaying) _then) = _$AttendingNotPayingCopyWithImpl;
@useResult
$Res call({
 int? studentId,@JsonKey(fromJson: nonEmptyString) String? studentName, int? groupId, int? clusterGroupId,@JsonKey(fromJson: nonEmptyString) String? groupName, int attendedLessons, int unpaidLessons,@JsonKey(fromJson: parseDate) DateTime? firstUnpaidDate,@JsonKey(fromJson: parseDate) DateTime? lastUnpaidDate, bool hasLessonsWithoutBilling, num overdueAmount, num walletBalance
});




}
/// @nodoc
class _$AttendingNotPayingCopyWithImpl<$Res>
    implements $AttendingNotPayingCopyWith<$Res> {
  _$AttendingNotPayingCopyWithImpl(this._self, this._then);

  final AttendingNotPaying _self;
  final $Res Function(AttendingNotPaying) _then;

/// Create a copy of AttendingNotPaying
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = freezed,Object? studentName = freezed,Object? groupId = freezed,Object? clusterGroupId = freezed,Object? groupName = freezed,Object? attendedLessons = null,Object? unpaidLessons = null,Object? firstUnpaidDate = freezed,Object? lastUnpaidDate = freezed,Object? hasLessonsWithoutBilling = null,Object? overdueAmount = null,Object? walletBalance = null,}) {
  return _then(AttendingNotPaying(
studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,studentName: freezed == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,groupName: freezed == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String?,attendedLessons: null == attendedLessons ? _self.attendedLessons : attendedLessons // ignore: cast_nullable_to_non_nullable
as int,unpaidLessons: null == unpaidLessons ? _self.unpaidLessons : unpaidLessons // ignore: cast_nullable_to_non_nullable
as int,firstUnpaidDate: freezed == firstUnpaidDate ? _self.firstUnpaidDate : firstUnpaidDate // ignore: cast_nullable_to_non_nullable
as DateTime?,lastUnpaidDate: freezed == lastUnpaidDate ? _self.lastUnpaidDate : lastUnpaidDate // ignore: cast_nullable_to_non_nullable
as DateTime?,hasLessonsWithoutBilling: null == hasLessonsWithoutBilling ? _self.hasLessonsWithoutBilling : hasLessonsWithoutBilling // ignore: cast_nullable_to_non_nullable
as bool,overdueAmount: null == overdueAmount ? _self.overdueAmount : overdueAmount // ignore: cast_nullable_to_non_nullable
as num,walletBalance: null == walletBalance ? _self.walletBalance : walletBalance // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [AttendingNotPaying].
extension AttendingNotPayingPatterns on AttendingNotPaying {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttendingNotPaying value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttendingNotPaying() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttendingNotPaying value)  $default,){
final _that = this;
switch (_that) {
case _AttendingNotPaying():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttendingNotPaying value)?  $default,){
final _that = this;
switch (_that) {
case _AttendingNotPaying() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName,  int? groupId,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? groupName,  int attendedLessons,  int unpaidLessons, @JsonKey(fromJson: parseDate)  DateTime? firstUnpaidDate, @JsonKey(fromJson: parseDate)  DateTime? lastUnpaidDate,  bool hasLessonsWithoutBilling,  num overdueAmount,  num walletBalance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttendingNotPaying() when $default != null:
return $default(_that.studentId,_that.studentName,_that.groupId,_that.clusterGroupId,_that.groupName,_that.attendedLessons,_that.unpaidLessons,_that.firstUnpaidDate,_that.lastUnpaidDate,_that.hasLessonsWithoutBilling,_that.overdueAmount,_that.walletBalance);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName,  int? groupId,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? groupName,  int attendedLessons,  int unpaidLessons, @JsonKey(fromJson: parseDate)  DateTime? firstUnpaidDate, @JsonKey(fromJson: parseDate)  DateTime? lastUnpaidDate,  bool hasLessonsWithoutBilling,  num overdueAmount,  num walletBalance)  $default,) {final _that = this;
switch (_that) {
case _AttendingNotPaying():
return $default(_that.studentId,_that.studentName,_that.groupId,_that.clusterGroupId,_that.groupName,_that.attendedLessons,_that.unpaidLessons,_that.firstUnpaidDate,_that.lastUnpaidDate,_that.hasLessonsWithoutBilling,_that.overdueAmount,_that.walletBalance);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? studentId, @JsonKey(fromJson: nonEmptyString)  String? studentName,  int? groupId,  int? clusterGroupId, @JsonKey(fromJson: nonEmptyString)  String? groupName,  int attendedLessons,  int unpaidLessons, @JsonKey(fromJson: parseDate)  DateTime? firstUnpaidDate, @JsonKey(fromJson: parseDate)  DateTime? lastUnpaidDate,  bool hasLessonsWithoutBilling,  num overdueAmount,  num walletBalance)?  $default,) {final _that = this;
switch (_that) {
case _AttendingNotPaying() when $default != null:
return $default(_that.studentId,_that.studentName,_that.groupId,_that.clusterGroupId,_that.groupName,_that.attendedLessons,_that.unpaidLessons,_that.firstUnpaidDate,_that.lastUnpaidDate,_that.hasLessonsWithoutBilling,_that.overdueAmount,_that.walletBalance);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _AttendingNotPaying implements AttendingNotPaying {
  const _AttendingNotPaying({this.studentId, @JsonKey(fromJson: nonEmptyString) this.studentName, this.groupId, this.clusterGroupId, @JsonKey(fromJson: nonEmptyString) this.groupName, this.attendedLessons = 0, this.unpaidLessons = 0, @JsonKey(fromJson: parseDate) this.firstUnpaidDate, @JsonKey(fromJson: parseDate) this.lastUnpaidDate, this.hasLessonsWithoutBilling = false, this.overdueAmount = 0, this.walletBalance = 0});
  factory _AttendingNotPaying.fromJson(Map<String, dynamic> json) => _$AttendingNotPayingFromJson(json);

@override final  int? studentId;
@override@JsonKey(fromJson: nonEmptyString) final  String? studentName;
/// A course group or a cluster group: one of the two.
@override final  int? groupId;
@override final  int? clusterGroupId;
@override@JsonKey(fromJson: nonEmptyString) final  String? groupName;
@override@JsonKey() final  int attendedLessons;
@override@JsonKey() final  int unpaidLessons;
@override@JsonKey(fromJson: parseDate) final  DateTime? firstUnpaidDate;
@override@JsonKey(fromJson: parseDate) final  DateTime? lastUnpaidDate;
/// Some of the days have no billing period at all: nothing was charged, the strongest signal.
@override@JsonKey() final  bool hasLessonsWithoutBilling;
@override@JsonKey() final  num overdueAmount;
@override@JsonKey() final  num walletBalance;

/// Create a copy of AttendingNotPaying
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendingNotPayingCopyWith<_AttendingNotPaying> get copyWith => __$AttendingNotPayingCopyWithImpl<_AttendingNotPaying>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendingNotPaying&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.studentName, studentName) || other.studentName == studentName)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.clusterGroupId, clusterGroupId) || other.clusterGroupId == clusterGroupId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.attendedLessons, attendedLessons) || other.attendedLessons == attendedLessons)&&(identical(other.unpaidLessons, unpaidLessons) || other.unpaidLessons == unpaidLessons)&&(identical(other.firstUnpaidDate, firstUnpaidDate) || other.firstUnpaidDate == firstUnpaidDate)&&(identical(other.lastUnpaidDate, lastUnpaidDate) || other.lastUnpaidDate == lastUnpaidDate)&&(identical(other.hasLessonsWithoutBilling, hasLessonsWithoutBilling) || other.hasLessonsWithoutBilling == hasLessonsWithoutBilling)&&(identical(other.overdueAmount, overdueAmount) || other.overdueAmount == overdueAmount)&&(identical(other.walletBalance, walletBalance) || other.walletBalance == walletBalance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId,studentName,groupId,clusterGroupId,groupName,attendedLessons,unpaidLessons,firstUnpaidDate,lastUnpaidDate,hasLessonsWithoutBilling,overdueAmount,walletBalance);
}

@override
String toString() {
    return 'AttendingNotPaying(studentId: $studentId, studentName: $studentName, groupId: $groupId, clusterGroupId: $clusterGroupId, groupName: $groupName, attendedLessons: $attendedLessons, unpaidLessons: $unpaidLessons, firstUnpaidDate: $firstUnpaidDate, lastUnpaidDate: $lastUnpaidDate, hasLessonsWithoutBilling: $hasLessonsWithoutBilling, overdueAmount: $overdueAmount, walletBalance: $walletBalance)';
}


}

/// @nodoc
abstract mixin class _$AttendingNotPayingCopyWith<$Res> implements $AttendingNotPayingCopyWith<$Res> {
  factory _$AttendingNotPayingCopyWith(_AttendingNotPaying value, $Res Function(_AttendingNotPaying) _then) = __$AttendingNotPayingCopyWithImpl;
@override @useResult
$Res call({
 int? studentId,@JsonKey(fromJson: nonEmptyString) String? studentName, int? groupId, int? clusterGroupId,@JsonKey(fromJson: nonEmptyString) String? groupName, int attendedLessons, int unpaidLessons,@JsonKey(fromJson: parseDate) DateTime? firstUnpaidDate,@JsonKey(fromJson: parseDate) DateTime? lastUnpaidDate, bool hasLessonsWithoutBilling, num overdueAmount, num walletBalance
});




}
/// @nodoc
class __$AttendingNotPayingCopyWithImpl<$Res>
    implements _$AttendingNotPayingCopyWith<$Res> {
  __$AttendingNotPayingCopyWithImpl(this._self, this._then);

  final _AttendingNotPaying _self;
  final $Res Function(_AttendingNotPaying) _then;

/// Create a copy of AttendingNotPaying
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = freezed,Object? studentName = freezed,Object? groupId = freezed,Object? clusterGroupId = freezed,Object? groupName = freezed,Object? attendedLessons = null,Object? unpaidLessons = null,Object? firstUnpaidDate = freezed,Object? lastUnpaidDate = freezed,Object? hasLessonsWithoutBilling = null,Object? overdueAmount = null,Object? walletBalance = null,}) {
  return _then(_AttendingNotPaying(
studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,studentName: freezed == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int?,clusterGroupId: freezed == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int?,groupName: freezed == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String?,attendedLessons: null == attendedLessons ? _self.attendedLessons : attendedLessons // ignore: cast_nullable_to_non_nullable
as int,unpaidLessons: null == unpaidLessons ? _self.unpaidLessons : unpaidLessons // ignore: cast_nullable_to_non_nullable
as int,firstUnpaidDate: freezed == firstUnpaidDate ? _self.firstUnpaidDate : firstUnpaidDate // ignore: cast_nullable_to_non_nullable
as DateTime?,lastUnpaidDate: freezed == lastUnpaidDate ? _self.lastUnpaidDate : lastUnpaidDate // ignore: cast_nullable_to_non_nullable
as DateTime?,hasLessonsWithoutBilling: null == hasLessonsWithoutBilling ? _self.hasLessonsWithoutBilling : hasLessonsWithoutBilling // ignore: cast_nullable_to_non_nullable
as bool,overdueAmount: null == overdueAmount ? _self.overdueAmount : overdueAmount // ignore: cast_nullable_to_non_nullable
as num,walletBalance: null == walletBalance ? _self.walletBalance : walletBalance // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$CashExpense {

@JsonKey(defaultValue: 0) int get transactionId;@JsonKey(fromJson: parseDate) DateTime? get transactionDate;/// The backend's `TransactionCategory`; the payroll ones are not pickable by hand.
@JsonKey(fromJson: TransactionCategory.fromValue) TransactionCategory? get category; num get amount;@JsonKey(fromJson: nonEmptyString) String? get description;@JsonKey(fromJson: nonEmptyString) String? get createdByName; bool get receiptPrinted;
/// Create a copy of CashExpense
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashExpenseCopyWith<CashExpense> get copyWith => _$CashExpenseCopyWithImpl<CashExpense>(this as CashExpense, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CashExpense;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashExpense&&(identical(other.transactionId, _this.transactionId) || other.transactionId == _this.transactionId)&&(identical(other.transactionDate, _this.transactionDate) || other.transactionDate == _this.transactionDate)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.createdByName, _this.createdByName) || other.createdByName == _this.createdByName)&&(identical(other.receiptPrinted, _this.receiptPrinted) || other.receiptPrinted == _this.receiptPrinted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CashExpense;
  return Object.hash(runtimeType,_this.transactionId,_this.transactionDate,_this.category,_this.amount,_this.description,_this.createdByName,_this.receiptPrinted);
}

@override
String toString() {
  final _this = this as CashExpense;
  return 'CashExpense(transactionId: ${_this.transactionId}, transactionDate: ${_this.transactionDate}, category: ${_this.category}, amount: ${_this.amount}, description: ${_this.description}, createdByName: ${_this.createdByName}, receiptPrinted: ${_this.receiptPrinted})';
}


}

/// @nodoc
abstract mixin class $CashExpenseCopyWith<$Res>  {
  factory $CashExpenseCopyWith(CashExpense value, $Res Function(CashExpense) _then) = _$CashExpenseCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int transactionId,@JsonKey(fromJson: parseDate) DateTime? transactionDate,@JsonKey(fromJson: TransactionCategory.fromValue) TransactionCategory? category, num amount,@JsonKey(fromJson: nonEmptyString) String? description,@JsonKey(fromJson: nonEmptyString) String? createdByName, bool receiptPrinted
});




}
/// @nodoc
class _$CashExpenseCopyWithImpl<$Res>
    implements $CashExpenseCopyWith<$Res> {
  _$CashExpenseCopyWithImpl(this._self, this._then);

  final CashExpense _self;
  final $Res Function(CashExpense) _then;

/// Create a copy of CashExpense
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? transactionId = null,Object? transactionDate = freezed,Object? category = freezed,Object? amount = null,Object? description = freezed,Object? createdByName = freezed,Object? receiptPrinted = null,}) {
  return _then(CashExpense(
transactionId: null == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as int,transactionDate: freezed == transactionDate ? _self.transactionDate : transactionDate // ignore: cast_nullable_to_non_nullable
as DateTime?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TransactionCategory?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,receiptPrinted: null == receiptPrinted ? _self.receiptPrinted : receiptPrinted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CashExpense].
extension CashExpensePatterns on CashExpense {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CashExpense value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CashExpense() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CashExpense value)  $default,){
final _that = this;
switch (_that) {
case _CashExpense():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CashExpense value)?  $default,){
final _that = this;
switch (_that) {
case _CashExpense() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int transactionId, @JsonKey(fromJson: parseDate)  DateTime? transactionDate, @JsonKey(fromJson: TransactionCategory.fromValue)  TransactionCategory? category,  num amount, @JsonKey(fromJson: nonEmptyString)  String? description, @JsonKey(fromJson: nonEmptyString)  String? createdByName,  bool receiptPrinted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CashExpense() when $default != null:
return $default(_that.transactionId,_that.transactionDate,_that.category,_that.amount,_that.description,_that.createdByName,_that.receiptPrinted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int transactionId, @JsonKey(fromJson: parseDate)  DateTime? transactionDate, @JsonKey(fromJson: TransactionCategory.fromValue)  TransactionCategory? category,  num amount, @JsonKey(fromJson: nonEmptyString)  String? description, @JsonKey(fromJson: nonEmptyString)  String? createdByName,  bool receiptPrinted)  $default,) {final _that = this;
switch (_that) {
case _CashExpense():
return $default(_that.transactionId,_that.transactionDate,_that.category,_that.amount,_that.description,_that.createdByName,_that.receiptPrinted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int transactionId, @JsonKey(fromJson: parseDate)  DateTime? transactionDate, @JsonKey(fromJson: TransactionCategory.fromValue)  TransactionCategory? category,  num amount, @JsonKey(fromJson: nonEmptyString)  String? description, @JsonKey(fromJson: nonEmptyString)  String? createdByName,  bool receiptPrinted)?  $default,) {final _that = this;
switch (_that) {
case _CashExpense() when $default != null:
return $default(_that.transactionId,_that.transactionDate,_that.category,_that.amount,_that.description,_that.createdByName,_that.receiptPrinted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CashExpense implements CashExpense {
  const _CashExpense({@JsonKey(defaultValue: 0) required this.transactionId, @JsonKey(fromJson: parseDate) this.transactionDate, @JsonKey(fromJson: TransactionCategory.fromValue) this.category, this.amount = 0, @JsonKey(fromJson: nonEmptyString) this.description, @JsonKey(fromJson: nonEmptyString) this.createdByName, this.receiptPrinted = false});
  factory _CashExpense.fromJson(Map<String, dynamic> json) => _$CashExpenseFromJson(json);

@override@JsonKey(defaultValue: 0) final  int transactionId;
@override@JsonKey(fromJson: parseDate) final  DateTime? transactionDate;
/// The backend's `TransactionCategory`; the payroll ones are not pickable by hand.
@override@JsonKey(fromJson: TransactionCategory.fromValue) final  TransactionCategory? category;
@override@JsonKey() final  num amount;
@override@JsonKey(fromJson: nonEmptyString) final  String? description;
@override@JsonKey(fromJson: nonEmptyString) final  String? createdByName;
@override@JsonKey() final  bool receiptPrinted;

/// Create a copy of CashExpense
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashExpenseCopyWith<_CashExpense> get copyWith => __$CashExpenseCopyWithImpl<_CashExpense>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashExpense&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.transactionDate, transactionDate) || other.transactionDate == transactionDate)&&(identical(other.category, category) || other.category == category)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.description, description) || other.description == description)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.receiptPrinted, receiptPrinted) || other.receiptPrinted == receiptPrinted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,transactionId,transactionDate,category,amount,description,createdByName,receiptPrinted);
}

@override
String toString() {
    return 'CashExpense(transactionId: $transactionId, transactionDate: $transactionDate, category: $category, amount: $amount, description: $description, createdByName: $createdByName, receiptPrinted: $receiptPrinted)';
}


}

/// @nodoc
abstract mixin class _$CashExpenseCopyWith<$Res> implements $CashExpenseCopyWith<$Res> {
  factory _$CashExpenseCopyWith(_CashExpense value, $Res Function(_CashExpense) _then) = __$CashExpenseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int transactionId,@JsonKey(fromJson: parseDate) DateTime? transactionDate,@JsonKey(fromJson: TransactionCategory.fromValue) TransactionCategory? category, num amount,@JsonKey(fromJson: nonEmptyString) String? description,@JsonKey(fromJson: nonEmptyString) String? createdByName, bool receiptPrinted
});




}
/// @nodoc
class __$CashExpenseCopyWithImpl<$Res>
    implements _$CashExpenseCopyWith<$Res> {
  __$CashExpenseCopyWithImpl(this._self, this._then);

  final _CashExpense _self;
  final $Res Function(_CashExpense) _then;

/// Create a copy of CashExpense
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? transactionId = null,Object? transactionDate = freezed,Object? category = freezed,Object? amount = null,Object? description = freezed,Object? createdByName = freezed,Object? receiptPrinted = null,}) {
  return _then(_CashExpense(
transactionId: null == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as int,transactionDate: freezed == transactionDate ? _self.transactionDate : transactionDate // ignore: cast_nullable_to_non_nullable
as DateTime?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TransactionCategory?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,receiptPrinted: null == receiptPrinted ? _self.receiptPrinted : receiptPrinted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_attendance.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DayAttendanceSummary {

 int get totalEligibleGroups; int get totalStudents;/// Present and late together.
 int get totalArrived; int get totalLate; int get totalAbsent;
/// Create a copy of DayAttendanceSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayAttendanceSummaryCopyWith<DayAttendanceSummary> get copyWith => _$DayAttendanceSummaryCopyWithImpl<DayAttendanceSummary>(this as DayAttendanceSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DayAttendanceSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayAttendanceSummary&&(identical(other.totalEligibleGroups, _this.totalEligibleGroups) || other.totalEligibleGroups == _this.totalEligibleGroups)&&(identical(other.totalStudents, _this.totalStudents) || other.totalStudents == _this.totalStudents)&&(identical(other.totalArrived, _this.totalArrived) || other.totalArrived == _this.totalArrived)&&(identical(other.totalLate, _this.totalLate) || other.totalLate == _this.totalLate)&&(identical(other.totalAbsent, _this.totalAbsent) || other.totalAbsent == _this.totalAbsent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DayAttendanceSummary;
  return Object.hash(runtimeType,_this.totalEligibleGroups,_this.totalStudents,_this.totalArrived,_this.totalLate,_this.totalAbsent);
}

@override
String toString() {
  final _this = this as DayAttendanceSummary;
  return 'DayAttendanceSummary(totalEligibleGroups: ${_this.totalEligibleGroups}, totalStudents: ${_this.totalStudents}, totalArrived: ${_this.totalArrived}, totalLate: ${_this.totalLate}, totalAbsent: ${_this.totalAbsent})';
}


}

/// @nodoc
abstract mixin class $DayAttendanceSummaryCopyWith<$Res>  {
  factory $DayAttendanceSummaryCopyWith(DayAttendanceSummary value, $Res Function(DayAttendanceSummary) _then) = _$DayAttendanceSummaryCopyWithImpl;
@useResult
$Res call({
 int totalEligibleGroups, int totalStudents, int totalArrived, int totalLate, int totalAbsent
});




}
/// @nodoc
class _$DayAttendanceSummaryCopyWithImpl<$Res>
    implements $DayAttendanceSummaryCopyWith<$Res> {
  _$DayAttendanceSummaryCopyWithImpl(this._self, this._then);

  final DayAttendanceSummary _self;
  final $Res Function(DayAttendanceSummary) _then;

/// Create a copy of DayAttendanceSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalEligibleGroups = null,Object? totalStudents = null,Object? totalArrived = null,Object? totalLate = null,Object? totalAbsent = null,}) {
  return _then(DayAttendanceSummary(
totalEligibleGroups: null == totalEligibleGroups ? _self.totalEligibleGroups : totalEligibleGroups // ignore: cast_nullable_to_non_nullable
as int,totalStudents: null == totalStudents ? _self.totalStudents : totalStudents // ignore: cast_nullable_to_non_nullable
as int,totalArrived: null == totalArrived ? _self.totalArrived : totalArrived // ignore: cast_nullable_to_non_nullable
as int,totalLate: null == totalLate ? _self.totalLate : totalLate // ignore: cast_nullable_to_non_nullable
as int,totalAbsent: null == totalAbsent ? _self.totalAbsent : totalAbsent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DayAttendanceSummary].
extension DayAttendanceSummaryPatterns on DayAttendanceSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayAttendanceSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayAttendanceSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayAttendanceSummary value)  $default,){
final _that = this;
switch (_that) {
case _DayAttendanceSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayAttendanceSummary value)?  $default,){
final _that = this;
switch (_that) {
case _DayAttendanceSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalEligibleGroups,  int totalStudents,  int totalArrived,  int totalLate,  int totalAbsent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayAttendanceSummary() when $default != null:
return $default(_that.totalEligibleGroups,_that.totalStudents,_that.totalArrived,_that.totalLate,_that.totalAbsent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalEligibleGroups,  int totalStudents,  int totalArrived,  int totalLate,  int totalAbsent)  $default,) {final _that = this;
switch (_that) {
case _DayAttendanceSummary():
return $default(_that.totalEligibleGroups,_that.totalStudents,_that.totalArrived,_that.totalLate,_that.totalAbsent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalEligibleGroups,  int totalStudents,  int totalArrived,  int totalLate,  int totalAbsent)?  $default,) {final _that = this;
switch (_that) {
case _DayAttendanceSummary() when $default != null:
return $default(_that.totalEligibleGroups,_that.totalStudents,_that.totalArrived,_that.totalLate,_that.totalAbsent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _DayAttendanceSummary implements DayAttendanceSummary {
  const _DayAttendanceSummary({this.totalEligibleGroups = 0, this.totalStudents = 0, this.totalArrived = 0, this.totalLate = 0, this.totalAbsent = 0});
  factory _DayAttendanceSummary.fromJson(Map<String, dynamic> json) => _$DayAttendanceSummaryFromJson(json);

@override@JsonKey() final  int totalEligibleGroups;
@override@JsonKey() final  int totalStudents;
/// Present and late together.
@override@JsonKey() final  int totalArrived;
@override@JsonKey() final  int totalLate;
@override@JsonKey() final  int totalAbsent;

/// Create a copy of DayAttendanceSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayAttendanceSummaryCopyWith<_DayAttendanceSummary> get copyWith => __$DayAttendanceSummaryCopyWithImpl<_DayAttendanceSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayAttendanceSummary&&(identical(other.totalEligibleGroups, totalEligibleGroups) || other.totalEligibleGroups == totalEligibleGroups)&&(identical(other.totalStudents, totalStudents) || other.totalStudents == totalStudents)&&(identical(other.totalArrived, totalArrived) || other.totalArrived == totalArrived)&&(identical(other.totalLate, totalLate) || other.totalLate == totalLate)&&(identical(other.totalAbsent, totalAbsent) || other.totalAbsent == totalAbsent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,totalEligibleGroups,totalStudents,totalArrived,totalLate,totalAbsent);
}

@override
String toString() {
    return 'DayAttendanceSummary(totalEligibleGroups: $totalEligibleGroups, totalStudents: $totalStudents, totalArrived: $totalArrived, totalLate: $totalLate, totalAbsent: $totalAbsent)';
}


}

/// @nodoc
abstract mixin class _$DayAttendanceSummaryCopyWith<$Res> implements $DayAttendanceSummaryCopyWith<$Res> {
  factory _$DayAttendanceSummaryCopyWith(_DayAttendanceSummary value, $Res Function(_DayAttendanceSummary) _then) = __$DayAttendanceSummaryCopyWithImpl;
@override @useResult
$Res call({
 int totalEligibleGroups, int totalStudents, int totalArrived, int totalLate, int totalAbsent
});




}
/// @nodoc
class __$DayAttendanceSummaryCopyWithImpl<$Res>
    implements _$DayAttendanceSummaryCopyWith<$Res> {
  __$DayAttendanceSummaryCopyWithImpl(this._self, this._then);

  final _DayAttendanceSummary _self;
  final $Res Function(_DayAttendanceSummary) _then;

/// Create a copy of DayAttendanceSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalEligibleGroups = null,Object? totalStudents = null,Object? totalArrived = null,Object? totalLate = null,Object? totalAbsent = null,}) {
  return _then(_DayAttendanceSummary(
totalEligibleGroups: null == totalEligibleGroups ? _self.totalEligibleGroups : totalEligibleGroups // ignore: cast_nullable_to_non_nullable
as int,totalStudents: null == totalStudents ? _self.totalStudents : totalStudents // ignore: cast_nullable_to_non_nullable
as int,totalArrived: null == totalArrived ? _self.totalArrived : totalArrived // ignore: cast_nullable_to_non_nullable
as int,totalLate: null == totalLate ? _self.totalLate : totalLate // ignore: cast_nullable_to_non_nullable
as int,totalAbsent: null == totalAbsent ? _self.totalAbsent : totalAbsent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$AbsentStudent {

@JsonKey(defaultValue: 0) int get studentId;@JsonKey(defaultValue: '') String get fullName;@JsonKey(fromJson: nonEmptyString) String? get phoneNumber;/// Marked lessons missed in a row, this one included.
 int get consecutiveAbsentDays;/// Filled from the group the row came in, not from the student's JSON.
 String get groupName;
/// Create a copy of AbsentStudent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AbsentStudentCopyWith<AbsentStudent> get copyWith => _$AbsentStudentCopyWithImpl<AbsentStudent>(this as AbsentStudent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AbsentStudent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AbsentStudent&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.phoneNumber, _this.phoneNumber) || other.phoneNumber == _this.phoneNumber)&&(identical(other.consecutiveAbsentDays, _this.consecutiveAbsentDays) || other.consecutiveAbsentDays == _this.consecutiveAbsentDays)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AbsentStudent;
  return Object.hash(runtimeType,_this.studentId,_this.fullName,_this.phoneNumber,_this.consecutiveAbsentDays,_this.groupName);
}

@override
String toString() {
  final _this = this as AbsentStudent;
  return 'AbsentStudent(studentId: ${_this.studentId}, fullName: ${_this.fullName}, phoneNumber: ${_this.phoneNumber}, consecutiveAbsentDays: ${_this.consecutiveAbsentDays}, groupName: ${_this.groupName})';
}


}

/// @nodoc
abstract mixin class $AbsentStudentCopyWith<$Res>  {
  factory $AbsentStudentCopyWith(AbsentStudent value, $Res Function(AbsentStudent) _then) = _$AbsentStudentCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: nonEmptyString) String? phoneNumber, int consecutiveAbsentDays, String groupName
});




}
/// @nodoc
class _$AbsentStudentCopyWithImpl<$Res>
    implements $AbsentStudentCopyWith<$Res> {
  _$AbsentStudentCopyWithImpl(this._self, this._then);

  final AbsentStudent _self;
  final $Res Function(AbsentStudent) _then;

/// Create a copy of AbsentStudent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,Object? fullName = null,Object? phoneNumber = freezed,Object? consecutiveAbsentDays = null,Object? groupName = null,}) {
  return _then(AbsentStudent(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,consecutiveAbsentDays: null == consecutiveAbsentDays ? _self.consecutiveAbsentDays : consecutiveAbsentDays // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AbsentStudent].
extension AbsentStudentPatterns on AbsentStudent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AbsentStudent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AbsentStudent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AbsentStudent value)  $default,){
final _that = this;
switch (_that) {
case _AbsentStudent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AbsentStudent value)?  $default,){
final _that = this;
switch (_that) {
case _AbsentStudent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber,  int consecutiveAbsentDays,  String groupName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AbsentStudent() when $default != null:
return $default(_that.studentId,_that.fullName,_that.phoneNumber,_that.consecutiveAbsentDays,_that.groupName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber,  int consecutiveAbsentDays,  String groupName)  $default,) {final _that = this;
switch (_that) {
case _AbsentStudent():
return $default(_that.studentId,_that.fullName,_that.phoneNumber,_that.consecutiveAbsentDays,_that.groupName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber,  int consecutiveAbsentDays,  String groupName)?  $default,) {final _that = this;
switch (_that) {
case _AbsentStudent() when $default != null:
return $default(_that.studentId,_that.fullName,_that.phoneNumber,_that.consecutiveAbsentDays,_that.groupName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _AbsentStudent implements AbsentStudent {
  const _AbsentStudent({@JsonKey(defaultValue: 0) required this.studentId, @JsonKey(defaultValue: '') required this.fullName, @JsonKey(fromJson: nonEmptyString) this.phoneNumber, this.consecutiveAbsentDays = 1, this.groupName = ''});
  factory _AbsentStudent.fromJson(Map<String, dynamic> json) => _$AbsentStudentFromJson(json);

@override@JsonKey(defaultValue: 0) final  int studentId;
@override@JsonKey(defaultValue: '') final  String fullName;
@override@JsonKey(fromJson: nonEmptyString) final  String? phoneNumber;
/// Marked lessons missed in a row, this one included.
@override@JsonKey() final  int consecutiveAbsentDays;
/// Filled from the group the row came in, not from the student's JSON.
@override@JsonKey() final  String groupName;

/// Create a copy of AbsentStudent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AbsentStudentCopyWith<_AbsentStudent> get copyWith => __$AbsentStudentCopyWithImpl<_AbsentStudent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AbsentStudent&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.consecutiveAbsentDays, consecutiveAbsentDays) || other.consecutiveAbsentDays == consecutiveAbsentDays)&&(identical(other.groupName, groupName) || other.groupName == groupName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId,fullName,phoneNumber,consecutiveAbsentDays,groupName);
}

@override
String toString() {
    return 'AbsentStudent(studentId: $studentId, fullName: $fullName, phoneNumber: $phoneNumber, consecutiveAbsentDays: $consecutiveAbsentDays, groupName: $groupName)';
}


}

/// @nodoc
abstract mixin class _$AbsentStudentCopyWith<$Res> implements $AbsentStudentCopyWith<$Res> {
  factory _$AbsentStudentCopyWith(_AbsentStudent value, $Res Function(_AbsentStudent) _then) = __$AbsentStudentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: nonEmptyString) String? phoneNumber, int consecutiveAbsentDays, String groupName
});




}
/// @nodoc
class __$AbsentStudentCopyWithImpl<$Res>
    implements _$AbsentStudentCopyWith<$Res> {
  __$AbsentStudentCopyWithImpl(this._self, this._then);

  final _AbsentStudent _self;
  final $Res Function(_AbsentStudent) _then;

/// Create a copy of AbsentStudent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,Object? fullName = null,Object? phoneNumber = freezed,Object? consecutiveAbsentDays = null,Object? groupName = null,}) {
  return _then(_AbsentStudent(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,consecutiveAbsentDays: null == consecutiveAbsentDays ? _self.consecutiveAbsentDays : consecutiveAbsentDays // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on

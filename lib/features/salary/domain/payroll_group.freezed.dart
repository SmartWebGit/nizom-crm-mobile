// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_group.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollGroupStudent {

@JsonKey(defaultValue: 0) int get studentId;@JsonKey(name: 'studentName', fromJson: trimmedString) String get name;@JsonKey(name: 'profileImage', fromJson: fileUrl) String? get imageUrl; num get expectedAmount; num get actualPaid;/// What is still owed for the month.
 num get balance;@JsonKey(fromJson: PaymentStatus.fromValue) PaymentStatus? get paymentStatus;/// `false`: left the group.
 bool get isActive;
/// Create a copy of PayrollGroupStudent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollGroupStudentCopyWith<PayrollGroupStudent> get copyWith => _$PayrollGroupStudentCopyWithImpl<PayrollGroupStudent>(this as PayrollGroupStudent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollGroupStudent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollGroupStudent&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.expectedAmount, _this.expectedAmount) || other.expectedAmount == _this.expectedAmount)&&(identical(other.actualPaid, _this.actualPaid) || other.actualPaid == _this.actualPaid)&&(identical(other.balance, _this.balance) || other.balance == _this.balance)&&(identical(other.paymentStatus, _this.paymentStatus) || other.paymentStatus == _this.paymentStatus)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollGroupStudent;
  return Object.hash(runtimeType,_this.studentId,_this.name,_this.imageUrl,_this.expectedAmount,_this.actualPaid,_this.balance,_this.paymentStatus,_this.isActive);
}

@override
String toString() {
  final _this = this as PayrollGroupStudent;
  return 'PayrollGroupStudent(studentId: ${_this.studentId}, name: ${_this.name}, imageUrl: ${_this.imageUrl}, expectedAmount: ${_this.expectedAmount}, actualPaid: ${_this.actualPaid}, balance: ${_this.balance}, paymentStatus: ${_this.paymentStatus}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $PayrollGroupStudentCopyWith<$Res>  {
  factory $PayrollGroupStudentCopyWith(PayrollGroupStudent value, $Res Function(PayrollGroupStudent) _then) = _$PayrollGroupStudentCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(name: 'studentName', fromJson: trimmedString) String name,@JsonKey(name: 'profileImage', fromJson: fileUrl) String? imageUrl, num expectedAmount, num actualPaid, num balance,@JsonKey(fromJson: PaymentStatus.fromValue) PaymentStatus? paymentStatus, bool isActive
});




}
/// @nodoc
class _$PayrollGroupStudentCopyWithImpl<$Res>
    implements $PayrollGroupStudentCopyWith<$Res> {
  _$PayrollGroupStudentCopyWithImpl(this._self, this._then);

  final PayrollGroupStudent _self;
  final $Res Function(PayrollGroupStudent) _then;

/// Create a copy of PayrollGroupStudent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,Object? name = null,Object? imageUrl = freezed,Object? expectedAmount = null,Object? actualPaid = null,Object? balance = null,Object? paymentStatus = freezed,Object? isActive = null,}) {
  return _then(PayrollGroupStudent(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,expectedAmount: null == expectedAmount ? _self.expectedAmount : expectedAmount // ignore: cast_nullable_to_non_nullable
as num,actualPaid: null == actualPaid ? _self.actualPaid : actualPaid // ignore: cast_nullable_to_non_nullable
as num,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as num,paymentStatus: freezed == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as PaymentStatus?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollGroupStudent].
extension PayrollGroupStudentPatterns on PayrollGroupStudent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollGroupStudent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollGroupStudent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollGroupStudent value)  $default,){
final _that = this;
switch (_that) {
case _PayrollGroupStudent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollGroupStudent value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollGroupStudent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(name: 'studentName', fromJson: trimmedString)  String name, @JsonKey(name: 'profileImage', fromJson: fileUrl)  String? imageUrl,  num expectedAmount,  num actualPaid,  num balance, @JsonKey(fromJson: PaymentStatus.fromValue)  PaymentStatus? paymentStatus,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollGroupStudent() when $default != null:
return $default(_that.studentId,_that.name,_that.imageUrl,_that.expectedAmount,_that.actualPaid,_that.balance,_that.paymentStatus,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(name: 'studentName', fromJson: trimmedString)  String name, @JsonKey(name: 'profileImage', fromJson: fileUrl)  String? imageUrl,  num expectedAmount,  num actualPaid,  num balance, @JsonKey(fromJson: PaymentStatus.fromValue)  PaymentStatus? paymentStatus,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _PayrollGroupStudent():
return $default(_that.studentId,_that.name,_that.imageUrl,_that.expectedAmount,_that.actualPaid,_that.balance,_that.paymentStatus,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(name: 'studentName', fromJson: trimmedString)  String name, @JsonKey(name: 'profileImage', fromJson: fileUrl)  String? imageUrl,  num expectedAmount,  num actualPaid,  num balance, @JsonKey(fromJson: PaymentStatus.fromValue)  PaymentStatus? paymentStatus,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _PayrollGroupStudent() when $default != null:
return $default(_that.studentId,_that.name,_that.imageUrl,_that.expectedAmount,_that.actualPaid,_that.balance,_that.paymentStatus,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollGroupStudent extends PayrollGroupStudent {
  const _PayrollGroupStudent({@JsonKey(defaultValue: 0) required this.studentId, @JsonKey(name: 'studentName', fromJson: trimmedString) required this.name, @JsonKey(name: 'profileImage', fromJson: fileUrl) this.imageUrl, this.expectedAmount = 0, this.actualPaid = 0, this.balance = 0, @JsonKey(fromJson: PaymentStatus.fromValue) this.paymentStatus, this.isActive = true}): super._();
  factory _PayrollGroupStudent.fromJson(Map<String, dynamic> json) => _$PayrollGroupStudentFromJson(json);

@override@JsonKey(defaultValue: 0) final  int studentId;
@override@JsonKey(name: 'studentName', fromJson: trimmedString) final  String name;
@override@JsonKey(name: 'profileImage', fromJson: fileUrl) final  String? imageUrl;
@override@JsonKey() final  num expectedAmount;
@override@JsonKey() final  num actualPaid;
/// What is still owed for the month.
@override@JsonKey() final  num balance;
@override@JsonKey(fromJson: PaymentStatus.fromValue) final  PaymentStatus? paymentStatus;
/// `false`: left the group.
@override@JsonKey() final  bool isActive;

/// Create a copy of PayrollGroupStudent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollGroupStudentCopyWith<_PayrollGroupStudent> get copyWith => __$PayrollGroupStudentCopyWithImpl<_PayrollGroupStudent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollGroupStudent&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.name, name) || other.name == name)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.expectedAmount, expectedAmount) || other.expectedAmount == expectedAmount)&&(identical(other.actualPaid, actualPaid) || other.actualPaid == actualPaid)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId,name,imageUrl,expectedAmount,actualPaid,balance,paymentStatus,isActive);
}

@override
String toString() {
    return 'PayrollGroupStudent(studentId: $studentId, name: $name, imageUrl: $imageUrl, expectedAmount: $expectedAmount, actualPaid: $actualPaid, balance: $balance, paymentStatus: $paymentStatus, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$PayrollGroupStudentCopyWith<$Res> implements $PayrollGroupStudentCopyWith<$Res> {
  factory _$PayrollGroupStudentCopyWith(_PayrollGroupStudent value, $Res Function(_PayrollGroupStudent) _then) = __$PayrollGroupStudentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(name: 'studentName', fromJson: trimmedString) String name,@JsonKey(name: 'profileImage', fromJson: fileUrl) String? imageUrl, num expectedAmount, num actualPaid, num balance,@JsonKey(fromJson: PaymentStatus.fromValue) PaymentStatus? paymentStatus, bool isActive
});




}
/// @nodoc
class __$PayrollGroupStudentCopyWithImpl<$Res>
    implements _$PayrollGroupStudentCopyWith<$Res> {
  __$PayrollGroupStudentCopyWithImpl(this._self, this._then);

  final _PayrollGroupStudent _self;
  final $Res Function(_PayrollGroupStudent) _then;

/// Create a copy of PayrollGroupStudent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,Object? name = null,Object? imageUrl = freezed,Object? expectedAmount = null,Object? actualPaid = null,Object? balance = null,Object? paymentStatus = freezed,Object? isActive = null,}) {
  return _then(_PayrollGroupStudent(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,expectedAmount: null == expectedAmount ? _self.expectedAmount : expectedAmount // ignore: cast_nullable_to_non_nullable
as num,actualPaid: null == actualPaid ? _self.actualPaid : actualPaid // ignore: cast_nullable_to_non_nullable
as num,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as num,paymentStatus: freezed == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as PaymentStatus?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$PayrollGroup {

@JsonKey(name: 'groupId', defaultValue: 0) int get id;@JsonKey(name: 'groupName', fromJson: trimmedString) String get name;@JsonKey(fromJson: nonEmptyString) String? get courseName;@JsonKey(fromJson: nonEmptyString) String? get lessonTime; bool get isCluster; num get actualCollected; num get expectedAmount;/// 0–100.
 num get collectionPercentage; num get calculatedHours; int get lessonsTaughtByMentor; int get totalLessonsInGroup;@JsonKey(fromJson: _days) List<DateTime> get lessonDates;/// Past lessons nobody marked as held: nothing is paid for them.
 int get unconfirmedLessonCount;@JsonKey(fromJson: _days) List<DateTime> get unconfirmedLessonDates;@JsonKey(readValue: objectList) List<PayrollGroupStudent> get students;
/// Create a copy of PayrollGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollGroupCopyWith<PayrollGroup> get copyWith => _$PayrollGroupCopyWithImpl<PayrollGroup>(this as PayrollGroup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollGroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollGroup&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.courseName, _this.courseName) || other.courseName == _this.courseName)&&(identical(other.lessonTime, _this.lessonTime) || other.lessonTime == _this.lessonTime)&&(identical(other.isCluster, _this.isCluster) || other.isCluster == _this.isCluster)&&(identical(other.actualCollected, _this.actualCollected) || other.actualCollected == _this.actualCollected)&&(identical(other.expectedAmount, _this.expectedAmount) || other.expectedAmount == _this.expectedAmount)&&(identical(other.collectionPercentage, _this.collectionPercentage) || other.collectionPercentage == _this.collectionPercentage)&&(identical(other.calculatedHours, _this.calculatedHours) || other.calculatedHours == _this.calculatedHours)&&(identical(other.lessonsTaughtByMentor, _this.lessonsTaughtByMentor) || other.lessonsTaughtByMentor == _this.lessonsTaughtByMentor)&&(identical(other.totalLessonsInGroup, _this.totalLessonsInGroup) || other.totalLessonsInGroup == _this.totalLessonsInGroup)&&const DeepCollectionEquality().equals(other.lessonDates, _this.lessonDates)&&(identical(other.unconfirmedLessonCount, _this.unconfirmedLessonCount) || other.unconfirmedLessonCount == _this.unconfirmedLessonCount)&&const DeepCollectionEquality().equals(other.unconfirmedLessonDates, _this.unconfirmedLessonDates)&&const DeepCollectionEquality().equals(other.students, _this.students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollGroup;
  return Object.hash(runtimeType,_this.id,_this.name,_this.courseName,_this.lessonTime,_this.isCluster,_this.actualCollected,_this.expectedAmount,_this.collectionPercentage,_this.calculatedHours,_this.lessonsTaughtByMentor,_this.totalLessonsInGroup,const DeepCollectionEquality().hash(_this.lessonDates),_this.unconfirmedLessonCount,const DeepCollectionEquality().hash(_this.unconfirmedLessonDates),const DeepCollectionEquality().hash(_this.students));
}

@override
String toString() {
  final _this = this as PayrollGroup;
  return 'PayrollGroup(id: ${_this.id}, name: ${_this.name}, courseName: ${_this.courseName}, lessonTime: ${_this.lessonTime}, isCluster: ${_this.isCluster}, actualCollected: ${_this.actualCollected}, expectedAmount: ${_this.expectedAmount}, collectionPercentage: ${_this.collectionPercentage}, calculatedHours: ${_this.calculatedHours}, lessonsTaughtByMentor: ${_this.lessonsTaughtByMentor}, totalLessonsInGroup: ${_this.totalLessonsInGroup}, lessonDates: ${_this.lessonDates}, unconfirmedLessonCount: ${_this.unconfirmedLessonCount}, unconfirmedLessonDates: ${_this.unconfirmedLessonDates}, students: ${_this.students})';
}


}

/// @nodoc
abstract mixin class $PayrollGroupCopyWith<$Res>  {
  factory $PayrollGroupCopyWith(PayrollGroup value, $Res Function(PayrollGroup) _then) = _$PayrollGroupCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'groupId', defaultValue: 0) int id,@JsonKey(name: 'groupName', fromJson: trimmedString) String name,@JsonKey(fromJson: nonEmptyString) String? courseName,@JsonKey(fromJson: nonEmptyString) String? lessonTime, bool isCluster, num actualCollected, num expectedAmount, num collectionPercentage, num calculatedHours, int lessonsTaughtByMentor, int totalLessonsInGroup,@JsonKey(fromJson: _days) List<DateTime> lessonDates, int unconfirmedLessonCount,@JsonKey(fromJson: _days) List<DateTime> unconfirmedLessonDates,@JsonKey(readValue: objectList) List<PayrollGroupStudent> students
});




}
/// @nodoc
class _$PayrollGroupCopyWithImpl<$Res>
    implements $PayrollGroupCopyWith<$Res> {
  _$PayrollGroupCopyWithImpl(this._self, this._then);

  final PayrollGroup _self;
  final $Res Function(PayrollGroup) _then;

/// Create a copy of PayrollGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? courseName = freezed,Object? lessonTime = freezed,Object? isCluster = null,Object? actualCollected = null,Object? expectedAmount = null,Object? collectionPercentage = null,Object? calculatedHours = null,Object? lessonsTaughtByMentor = null,Object? totalLessonsInGroup = null,Object? lessonDates = null,Object? unconfirmedLessonCount = null,Object? unconfirmedLessonDates = null,Object? students = null,}) {
  return _then(PayrollGroup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,courseName: freezed == courseName ? _self.courseName : courseName // ignore: cast_nullable_to_non_nullable
as String?,lessonTime: freezed == lessonTime ? _self.lessonTime : lessonTime // ignore: cast_nullable_to_non_nullable
as String?,isCluster: null == isCluster ? _self.isCluster : isCluster // ignore: cast_nullable_to_non_nullable
as bool,actualCollected: null == actualCollected ? _self.actualCollected : actualCollected // ignore: cast_nullable_to_non_nullable
as num,expectedAmount: null == expectedAmount ? _self.expectedAmount : expectedAmount // ignore: cast_nullable_to_non_nullable
as num,collectionPercentage: null == collectionPercentage ? _self.collectionPercentage : collectionPercentage // ignore: cast_nullable_to_non_nullable
as num,calculatedHours: null == calculatedHours ? _self.calculatedHours : calculatedHours // ignore: cast_nullable_to_non_nullable
as num,lessonsTaughtByMentor: null == lessonsTaughtByMentor ? _self.lessonsTaughtByMentor : lessonsTaughtByMentor // ignore: cast_nullable_to_non_nullable
as int,totalLessonsInGroup: null == totalLessonsInGroup ? _self.totalLessonsInGroup : totalLessonsInGroup // ignore: cast_nullable_to_non_nullable
as int,lessonDates: null == lessonDates ? _self.lessonDates : lessonDates // ignore: cast_nullable_to_non_nullable
as List<DateTime>,unconfirmedLessonCount: null == unconfirmedLessonCount ? _self.unconfirmedLessonCount : unconfirmedLessonCount // ignore: cast_nullable_to_non_nullable
as int,unconfirmedLessonDates: null == unconfirmedLessonDates ? _self.unconfirmedLessonDates : unconfirmedLessonDates // ignore: cast_nullable_to_non_nullable
as List<DateTime>,students: null == students ? _self.students : students // ignore: cast_nullable_to_non_nullable
as List<PayrollGroupStudent>,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollGroup].
extension PayrollGroupPatterns on PayrollGroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollGroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollGroup value)  $default,){
final _that = this;
switch (_that) {
case _PayrollGroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollGroup value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollGroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'groupId', defaultValue: 0)  int id, @JsonKey(name: 'groupName', fromJson: trimmedString)  String name, @JsonKey(fromJson: nonEmptyString)  String? courseName, @JsonKey(fromJson: nonEmptyString)  String? lessonTime,  bool isCluster,  num actualCollected,  num expectedAmount,  num collectionPercentage,  num calculatedHours,  int lessonsTaughtByMentor,  int totalLessonsInGroup, @JsonKey(fromJson: _days)  List<DateTime> lessonDates,  int unconfirmedLessonCount, @JsonKey(fromJson: _days)  List<DateTime> unconfirmedLessonDates, @JsonKey(readValue: objectList)  List<PayrollGroupStudent> students)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollGroup() when $default != null:
return $default(_that.id,_that.name,_that.courseName,_that.lessonTime,_that.isCluster,_that.actualCollected,_that.expectedAmount,_that.collectionPercentage,_that.calculatedHours,_that.lessonsTaughtByMentor,_that.totalLessonsInGroup,_that.lessonDates,_that.unconfirmedLessonCount,_that.unconfirmedLessonDates,_that.students);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'groupId', defaultValue: 0)  int id, @JsonKey(name: 'groupName', fromJson: trimmedString)  String name, @JsonKey(fromJson: nonEmptyString)  String? courseName, @JsonKey(fromJson: nonEmptyString)  String? lessonTime,  bool isCluster,  num actualCollected,  num expectedAmount,  num collectionPercentage,  num calculatedHours,  int lessonsTaughtByMentor,  int totalLessonsInGroup, @JsonKey(fromJson: _days)  List<DateTime> lessonDates,  int unconfirmedLessonCount, @JsonKey(fromJson: _days)  List<DateTime> unconfirmedLessonDates, @JsonKey(readValue: objectList)  List<PayrollGroupStudent> students)  $default,) {final _that = this;
switch (_that) {
case _PayrollGroup():
return $default(_that.id,_that.name,_that.courseName,_that.lessonTime,_that.isCluster,_that.actualCollected,_that.expectedAmount,_that.collectionPercentage,_that.calculatedHours,_that.lessonsTaughtByMentor,_that.totalLessonsInGroup,_that.lessonDates,_that.unconfirmedLessonCount,_that.unconfirmedLessonDates,_that.students);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'groupId', defaultValue: 0)  int id, @JsonKey(name: 'groupName', fromJson: trimmedString)  String name, @JsonKey(fromJson: nonEmptyString)  String? courseName, @JsonKey(fromJson: nonEmptyString)  String? lessonTime,  bool isCluster,  num actualCollected,  num expectedAmount,  num collectionPercentage,  num calculatedHours,  int lessonsTaughtByMentor,  int totalLessonsInGroup, @JsonKey(fromJson: _days)  List<DateTime> lessonDates,  int unconfirmedLessonCount, @JsonKey(fromJson: _days)  List<DateTime> unconfirmedLessonDates, @JsonKey(readValue: objectList)  List<PayrollGroupStudent> students)?  $default,) {final _that = this;
switch (_that) {
case _PayrollGroup() when $default != null:
return $default(_that.id,_that.name,_that.courseName,_that.lessonTime,_that.isCluster,_that.actualCollected,_that.expectedAmount,_that.collectionPercentage,_that.calculatedHours,_that.lessonsTaughtByMentor,_that.totalLessonsInGroup,_that.lessonDates,_that.unconfirmedLessonCount,_that.unconfirmedLessonDates,_that.students);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollGroup extends PayrollGroup {
  const _PayrollGroup({@JsonKey(name: 'groupId', defaultValue: 0) required this.id, @JsonKey(name: 'groupName', fromJson: trimmedString) required this.name, @JsonKey(fromJson: nonEmptyString) this.courseName, @JsonKey(fromJson: nonEmptyString) this.lessonTime, this.isCluster = false, this.actualCollected = 0, this.expectedAmount = 0, this.collectionPercentage = 0, this.calculatedHours = 0, this.lessonsTaughtByMentor = 0, this.totalLessonsInGroup = 0, @JsonKey(fromJson: _days)  List<DateTime> lessonDates = const <DateTime>[], this.unconfirmedLessonCount = 0, @JsonKey(fromJson: _days)  List<DateTime> unconfirmedLessonDates = const <DateTime>[], @JsonKey(readValue: objectList)  List<PayrollGroupStudent> students = const <PayrollGroupStudent>[]}): _lessonDates = lessonDates,_unconfirmedLessonDates = unconfirmedLessonDates,_students = students,super._();
  factory _PayrollGroup.fromJson(Map<String, dynamic> json) => _$PayrollGroupFromJson(json);

@override@JsonKey(name: 'groupId', defaultValue: 0) final  int id;
@override@JsonKey(name: 'groupName', fromJson: trimmedString) final  String name;
@override@JsonKey(fromJson: nonEmptyString) final  String? courseName;
@override@JsonKey(fromJson: nonEmptyString) final  String? lessonTime;
@override@JsonKey() final  bool isCluster;
@override@JsonKey() final  num actualCollected;
@override@JsonKey() final  num expectedAmount;
/// 0–100.
@override@JsonKey() final  num collectionPercentage;
@override@JsonKey() final  num calculatedHours;
@override@JsonKey() final  int lessonsTaughtByMentor;
@override@JsonKey() final  int totalLessonsInGroup;
 final  List<DateTime> _lessonDates;
@override@JsonKey(fromJson: _days) List<DateTime> get lessonDates {
  if (_lessonDates is EqualUnmodifiableListView) return _lessonDates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lessonDates);
}

/// Past lessons nobody marked as held: nothing is paid for them.
@override@JsonKey() final  int unconfirmedLessonCount;
 final  List<DateTime> _unconfirmedLessonDates;
@override@JsonKey(fromJson: _days) List<DateTime> get unconfirmedLessonDates {
  if (_unconfirmedLessonDates is EqualUnmodifiableListView) return _unconfirmedLessonDates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unconfirmedLessonDates);
}

 final  List<PayrollGroupStudent> _students;
@override@JsonKey(readValue: objectList) List<PayrollGroupStudent> get students {
  if (_students is EqualUnmodifiableListView) return _students;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_students);
}


/// Create a copy of PayrollGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollGroupCopyWith<_PayrollGroup> get copyWith => __$PayrollGroupCopyWithImpl<_PayrollGroup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollGroup&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.courseName, courseName) || other.courseName == courseName)&&(identical(other.lessonTime, lessonTime) || other.lessonTime == lessonTime)&&(identical(other.isCluster, isCluster) || other.isCluster == isCluster)&&(identical(other.actualCollected, actualCollected) || other.actualCollected == actualCollected)&&(identical(other.expectedAmount, expectedAmount) || other.expectedAmount == expectedAmount)&&(identical(other.collectionPercentage, collectionPercentage) || other.collectionPercentage == collectionPercentage)&&(identical(other.calculatedHours, calculatedHours) || other.calculatedHours == calculatedHours)&&(identical(other.lessonsTaughtByMentor, lessonsTaughtByMentor) || other.lessonsTaughtByMentor == lessonsTaughtByMentor)&&(identical(other.totalLessonsInGroup, totalLessonsInGroup) || other.totalLessonsInGroup == totalLessonsInGroup)&&const DeepCollectionEquality().equals(other.lessonDates, _lessonDates)&&(identical(other.unconfirmedLessonCount, unconfirmedLessonCount) || other.unconfirmedLessonCount == unconfirmedLessonCount)&&const DeepCollectionEquality().equals(other.unconfirmedLessonDates, _unconfirmedLessonDates)&&const DeepCollectionEquality().equals(other.students, _students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,courseName,lessonTime,isCluster,actualCollected,expectedAmount,collectionPercentage,calculatedHours,lessonsTaughtByMentor,totalLessonsInGroup,const DeepCollectionEquality().hash(_lessonDates),unconfirmedLessonCount,const DeepCollectionEquality().hash(_unconfirmedLessonDates),const DeepCollectionEquality().hash(_students));
}

@override
String toString() {
    return 'PayrollGroup(id: $id, name: $name, courseName: $courseName, lessonTime: $lessonTime, isCluster: $isCluster, actualCollected: $actualCollected, expectedAmount: $expectedAmount, collectionPercentage: $collectionPercentage, calculatedHours: $calculatedHours, lessonsTaughtByMentor: $lessonsTaughtByMentor, totalLessonsInGroup: $totalLessonsInGroup, lessonDates: $lessonDates, unconfirmedLessonCount: $unconfirmedLessonCount, unconfirmedLessonDates: $unconfirmedLessonDates, students: $students)';
}


}

/// @nodoc
abstract mixin class _$PayrollGroupCopyWith<$Res> implements $PayrollGroupCopyWith<$Res> {
  factory _$PayrollGroupCopyWith(_PayrollGroup value, $Res Function(_PayrollGroup) _then) = __$PayrollGroupCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'groupId', defaultValue: 0) int id,@JsonKey(name: 'groupName', fromJson: trimmedString) String name,@JsonKey(fromJson: nonEmptyString) String? courseName,@JsonKey(fromJson: nonEmptyString) String? lessonTime, bool isCluster, num actualCollected, num expectedAmount, num collectionPercentage, num calculatedHours, int lessonsTaughtByMentor, int totalLessonsInGroup,@JsonKey(fromJson: _days) List<DateTime> lessonDates, int unconfirmedLessonCount,@JsonKey(fromJson: _days) List<DateTime> unconfirmedLessonDates,@JsonKey(readValue: objectList) List<PayrollGroupStudent> students
});




}
/// @nodoc
class __$PayrollGroupCopyWithImpl<$Res>
    implements _$PayrollGroupCopyWith<$Res> {
  __$PayrollGroupCopyWithImpl(this._self, this._then);

  final _PayrollGroup _self;
  final $Res Function(_PayrollGroup) _then;

/// Create a copy of PayrollGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? courseName = freezed,Object? lessonTime = freezed,Object? isCluster = null,Object? actualCollected = null,Object? expectedAmount = null,Object? collectionPercentage = null,Object? calculatedHours = null,Object? lessonsTaughtByMentor = null,Object? totalLessonsInGroup = null,Object? lessonDates = null,Object? unconfirmedLessonCount = null,Object? unconfirmedLessonDates = null,Object? students = null,}) {
  return _then(_PayrollGroup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,courseName: freezed == courseName ? _self.courseName : courseName // ignore: cast_nullable_to_non_nullable
as String?,lessonTime: freezed == lessonTime ? _self.lessonTime : lessonTime // ignore: cast_nullable_to_non_nullable
as String?,isCluster: null == isCluster ? _self.isCluster : isCluster // ignore: cast_nullable_to_non_nullable
as bool,actualCollected: null == actualCollected ? _self.actualCollected : actualCollected // ignore: cast_nullable_to_non_nullable
as num,expectedAmount: null == expectedAmount ? _self.expectedAmount : expectedAmount // ignore: cast_nullable_to_non_nullable
as num,collectionPercentage: null == collectionPercentage ? _self.collectionPercentage : collectionPercentage // ignore: cast_nullable_to_non_nullable
as num,calculatedHours: null == calculatedHours ? _self.calculatedHours : calculatedHours // ignore: cast_nullable_to_non_nullable
as num,lessonsTaughtByMentor: null == lessonsTaughtByMentor ? _self.lessonsTaughtByMentor : lessonsTaughtByMentor // ignore: cast_nullable_to_non_nullable
as int,totalLessonsInGroup: null == totalLessonsInGroup ? _self.totalLessonsInGroup : totalLessonsInGroup // ignore: cast_nullable_to_non_nullable
as int,lessonDates: null == lessonDates ? _self._lessonDates : lessonDates // ignore: cast_nullable_to_non_nullable
as List<DateTime>,unconfirmedLessonCount: null == unconfirmedLessonCount ? _self.unconfirmedLessonCount : unconfirmedLessonCount // ignore: cast_nullable_to_non_nullable
as int,unconfirmedLessonDates: null == unconfirmedLessonDates ? _self._unconfirmedLessonDates : unconfirmedLessonDates // ignore: cast_nullable_to_non_nullable
as List<DateTime>,students: null == students ? _self._students : students // ignore: cast_nullable_to_non_nullable
as List<PayrollGroupStudent>,
  ));
}


}

// dart format on

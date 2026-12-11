// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'candidate.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Candidate {

@JsonKey(defaultValue: 0) int get id;@JsonKey(fromJson: trimmedString) String get fullName;@JsonKey(fromJson: nonEmptyString) String? get phoneNumber;@JsonKey(fromJson: nonEmptyString) String? get parentPhoneNumber;@JsonKey(fromJson: _positiveInt) int? get age;@JsonKey(fromJson: nonEmptyString) String? get courseName;@JsonKey(fromJson: PreferredTime.fromValue) PreferredTime? get preferredTime;@JsonKey(fromJson: KnowledgeLevel.fromValue) KnowledgeLevel? get knowledgeLevel;@JsonKey(fromJson: _status) CandidateStatus get status;@JsonKey(fromJson: nonEmptyString) String? get lessonTime;@JsonKey(fromJson: nonEmptyString) String? get howFoundUs;@JsonKey(fromJson: nonEmptyString) String? get notes;@JsonKey(fromJson: parseDate) DateTime? get createdAt;
/// Create a copy of Candidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CandidateCopyWith<Candidate> get copyWith => _$CandidateCopyWithImpl<Candidate>(this as Candidate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Candidate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Candidate&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.phoneNumber, _this.phoneNumber) || other.phoneNumber == _this.phoneNumber)&&(identical(other.parentPhoneNumber, _this.parentPhoneNumber) || other.parentPhoneNumber == _this.parentPhoneNumber)&&(identical(other.age, _this.age) || other.age == _this.age)&&(identical(other.courseName, _this.courseName) || other.courseName == _this.courseName)&&(identical(other.preferredTime, _this.preferredTime) || other.preferredTime == _this.preferredTime)&&(identical(other.knowledgeLevel, _this.knowledgeLevel) || other.knowledgeLevel == _this.knowledgeLevel)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.lessonTime, _this.lessonTime) || other.lessonTime == _this.lessonTime)&&(identical(other.howFoundUs, _this.howFoundUs) || other.howFoundUs == _this.howFoundUs)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Candidate;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.phoneNumber,_this.parentPhoneNumber,_this.age,_this.courseName,_this.preferredTime,_this.knowledgeLevel,_this.status,_this.lessonTime,_this.howFoundUs,_this.notes,_this.createdAt);
}

@override
String toString() {
  final _this = this as Candidate;
  return 'Candidate(id: ${_this.id}, fullName: ${_this.fullName}, phoneNumber: ${_this.phoneNumber}, parentPhoneNumber: ${_this.parentPhoneNumber}, age: ${_this.age}, courseName: ${_this.courseName}, preferredTime: ${_this.preferredTime}, knowledgeLevel: ${_this.knowledgeLevel}, status: ${_this.status}, lessonTime: ${_this.lessonTime}, howFoundUs: ${_this.howFoundUs}, notes: ${_this.notes}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CandidateCopyWith<$Res>  {
  factory $CandidateCopyWith(Candidate value, $Res Function(Candidate) _then) = _$CandidateCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(fromJson: trimmedString) String fullName,@JsonKey(fromJson: nonEmptyString) String? phoneNumber,@JsonKey(fromJson: nonEmptyString) String? parentPhoneNumber,@JsonKey(fromJson: _positiveInt) int? age,@JsonKey(fromJson: nonEmptyString) String? courseName,@JsonKey(fromJson: PreferredTime.fromValue) PreferredTime? preferredTime,@JsonKey(fromJson: KnowledgeLevel.fromValue) KnowledgeLevel? knowledgeLevel,@JsonKey(fromJson: _status) CandidateStatus status,@JsonKey(fromJson: nonEmptyString) String? lessonTime,@JsonKey(fromJson: nonEmptyString) String? howFoundUs,@JsonKey(fromJson: nonEmptyString) String? notes,@JsonKey(fromJson: parseDate) DateTime? createdAt
});




}
/// @nodoc
class _$CandidateCopyWithImpl<$Res>
    implements $CandidateCopyWith<$Res> {
  _$CandidateCopyWithImpl(this._self, this._then);

  final Candidate _self;
  final $Res Function(Candidate) _then;

/// Create a copy of Candidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? phoneNumber = freezed,Object? parentPhoneNumber = freezed,Object? age = freezed,Object? courseName = freezed,Object? preferredTime = freezed,Object? knowledgeLevel = freezed,Object? status = null,Object? lessonTime = freezed,Object? howFoundUs = freezed,Object? notes = freezed,Object? createdAt = freezed,}) {
  return _then(Candidate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,parentPhoneNumber: freezed == parentPhoneNumber ? _self.parentPhoneNumber : parentPhoneNumber // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,courseName: freezed == courseName ? _self.courseName : courseName // ignore: cast_nullable_to_non_nullable
as String?,preferredTime: freezed == preferredTime ? _self.preferredTime : preferredTime // ignore: cast_nullable_to_non_nullable
as PreferredTime?,knowledgeLevel: freezed == knowledgeLevel ? _self.knowledgeLevel : knowledgeLevel // ignore: cast_nullable_to_non_nullable
as KnowledgeLevel?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CandidateStatus,lessonTime: freezed == lessonTime ? _self.lessonTime : lessonTime // ignore: cast_nullable_to_non_nullable
as String?,howFoundUs: freezed == howFoundUs ? _self.howFoundUs : howFoundUs // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Candidate].
extension CandidatePatterns on Candidate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Candidate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Candidate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Candidate value)  $default,){
final _that = this;
switch (_that) {
case _Candidate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Candidate value)?  $default,){
final _that = this;
switch (_that) {
case _Candidate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: trimmedString)  String fullName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(fromJson: nonEmptyString)  String? parentPhoneNumber, @JsonKey(fromJson: _positiveInt)  int? age, @JsonKey(fromJson: nonEmptyString)  String? courseName, @JsonKey(fromJson: PreferredTime.fromValue)  PreferredTime? preferredTime, @JsonKey(fromJson: KnowledgeLevel.fromValue)  KnowledgeLevel? knowledgeLevel, @JsonKey(fromJson: _status)  CandidateStatus status, @JsonKey(fromJson: nonEmptyString)  String? lessonTime, @JsonKey(fromJson: nonEmptyString)  String? howFoundUs, @JsonKey(fromJson: nonEmptyString)  String? notes, @JsonKey(fromJson: parseDate)  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Candidate() when $default != null:
return $default(_that.id,_that.fullName,_that.phoneNumber,_that.parentPhoneNumber,_that.age,_that.courseName,_that.preferredTime,_that.knowledgeLevel,_that.status,_that.lessonTime,_that.howFoundUs,_that.notes,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: trimmedString)  String fullName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(fromJson: nonEmptyString)  String? parentPhoneNumber, @JsonKey(fromJson: _positiveInt)  int? age, @JsonKey(fromJson: nonEmptyString)  String? courseName, @JsonKey(fromJson: PreferredTime.fromValue)  PreferredTime? preferredTime, @JsonKey(fromJson: KnowledgeLevel.fromValue)  KnowledgeLevel? knowledgeLevel, @JsonKey(fromJson: _status)  CandidateStatus status, @JsonKey(fromJson: nonEmptyString)  String? lessonTime, @JsonKey(fromJson: nonEmptyString)  String? howFoundUs, @JsonKey(fromJson: nonEmptyString)  String? notes, @JsonKey(fromJson: parseDate)  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _Candidate():
return $default(_that.id,_that.fullName,_that.phoneNumber,_that.parentPhoneNumber,_that.age,_that.courseName,_that.preferredTime,_that.knowledgeLevel,_that.status,_that.lessonTime,_that.howFoundUs,_that.notes,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: trimmedString)  String fullName, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(fromJson: nonEmptyString)  String? parentPhoneNumber, @JsonKey(fromJson: _positiveInt)  int? age, @JsonKey(fromJson: nonEmptyString)  String? courseName, @JsonKey(fromJson: PreferredTime.fromValue)  PreferredTime? preferredTime, @JsonKey(fromJson: KnowledgeLevel.fromValue)  KnowledgeLevel? knowledgeLevel, @JsonKey(fromJson: _status)  CandidateStatus status, @JsonKey(fromJson: nonEmptyString)  String? lessonTime, @JsonKey(fromJson: nonEmptyString)  String? howFoundUs, @JsonKey(fromJson: nonEmptyString)  String? notes, @JsonKey(fromJson: parseDate)  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Candidate() when $default != null:
return $default(_that.id,_that.fullName,_that.phoneNumber,_that.parentPhoneNumber,_that.age,_that.courseName,_that.preferredTime,_that.knowledgeLevel,_that.status,_that.lessonTime,_that.howFoundUs,_that.notes,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _Candidate implements Candidate {
  const _Candidate({@JsonKey(defaultValue: 0) required this.id, @JsonKey(fromJson: trimmedString) required this.fullName, @JsonKey(fromJson: nonEmptyString) this.phoneNumber, @JsonKey(fromJson: nonEmptyString) this.parentPhoneNumber, @JsonKey(fromJson: _positiveInt) this.age, @JsonKey(fromJson: nonEmptyString) this.courseName, @JsonKey(fromJson: PreferredTime.fromValue) this.preferredTime, @JsonKey(fromJson: KnowledgeLevel.fromValue) this.knowledgeLevel, @JsonKey(fromJson: _status) required this.status, @JsonKey(fromJson: nonEmptyString) this.lessonTime, @JsonKey(fromJson: nonEmptyString) this.howFoundUs, @JsonKey(fromJson: nonEmptyString) this.notes, @JsonKey(fromJson: parseDate) this.createdAt});
  factory _Candidate.fromJson(Map<String, dynamic> json) => _$CandidateFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(fromJson: trimmedString) final  String fullName;
@override@JsonKey(fromJson: nonEmptyString) final  String? phoneNumber;
@override@JsonKey(fromJson: nonEmptyString) final  String? parentPhoneNumber;
@override@JsonKey(fromJson: _positiveInt) final  int? age;
@override@JsonKey(fromJson: nonEmptyString) final  String? courseName;
@override@JsonKey(fromJson: PreferredTime.fromValue) final  PreferredTime? preferredTime;
@override@JsonKey(fromJson: KnowledgeLevel.fromValue) final  KnowledgeLevel? knowledgeLevel;
@override@JsonKey(fromJson: _status) final  CandidateStatus status;
@override@JsonKey(fromJson: nonEmptyString) final  String? lessonTime;
@override@JsonKey(fromJson: nonEmptyString) final  String? howFoundUs;
@override@JsonKey(fromJson: nonEmptyString) final  String? notes;
@override@JsonKey(fromJson: parseDate) final  DateTime? createdAt;

/// Create a copy of Candidate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CandidateCopyWith<_Candidate> get copyWith => __$CandidateCopyWithImpl<_Candidate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Candidate&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.parentPhoneNumber, parentPhoneNumber) || other.parentPhoneNumber == parentPhoneNumber)&&(identical(other.age, age) || other.age == age)&&(identical(other.courseName, courseName) || other.courseName == courseName)&&(identical(other.preferredTime, preferredTime) || other.preferredTime == preferredTime)&&(identical(other.knowledgeLevel, knowledgeLevel) || other.knowledgeLevel == knowledgeLevel)&&(identical(other.status, status) || other.status == status)&&(identical(other.lessonTime, lessonTime) || other.lessonTime == lessonTime)&&(identical(other.howFoundUs, howFoundUs) || other.howFoundUs == howFoundUs)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,phoneNumber,parentPhoneNumber,age,courseName,preferredTime,knowledgeLevel,status,lessonTime,howFoundUs,notes,createdAt);
}

@override
String toString() {
    return 'Candidate(id: $id, fullName: $fullName, phoneNumber: $phoneNumber, parentPhoneNumber: $parentPhoneNumber, age: $age, courseName: $courseName, preferredTime: $preferredTime, knowledgeLevel: $knowledgeLevel, status: $status, lessonTime: $lessonTime, howFoundUs: $howFoundUs, notes: $notes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CandidateCopyWith<$Res> implements $CandidateCopyWith<$Res> {
  factory _$CandidateCopyWith(_Candidate value, $Res Function(_Candidate) _then) = __$CandidateCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(fromJson: trimmedString) String fullName,@JsonKey(fromJson: nonEmptyString) String? phoneNumber,@JsonKey(fromJson: nonEmptyString) String? parentPhoneNumber,@JsonKey(fromJson: _positiveInt) int? age,@JsonKey(fromJson: nonEmptyString) String? courseName,@JsonKey(fromJson: PreferredTime.fromValue) PreferredTime? preferredTime,@JsonKey(fromJson: KnowledgeLevel.fromValue) KnowledgeLevel? knowledgeLevel,@JsonKey(fromJson: _status) CandidateStatus status,@JsonKey(fromJson: nonEmptyString) String? lessonTime,@JsonKey(fromJson: nonEmptyString) String? howFoundUs,@JsonKey(fromJson: nonEmptyString) String? notes,@JsonKey(fromJson: parseDate) DateTime? createdAt
});




}
/// @nodoc
class __$CandidateCopyWithImpl<$Res>
    implements _$CandidateCopyWith<$Res> {
  __$CandidateCopyWithImpl(this._self, this._then);

  final _Candidate _self;
  final $Res Function(_Candidate) _then;

/// Create a copy of Candidate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? phoneNumber = freezed,Object? parentPhoneNumber = freezed,Object? age = freezed,Object? courseName = freezed,Object? preferredTime = freezed,Object? knowledgeLevel = freezed,Object? status = null,Object? lessonTime = freezed,Object? howFoundUs = freezed,Object? notes = freezed,Object? createdAt = freezed,}) {
  return _then(_Candidate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,parentPhoneNumber: freezed == parentPhoneNumber ? _self.parentPhoneNumber : parentPhoneNumber // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,courseName: freezed == courseName ? _self.courseName : courseName // ignore: cast_nullable_to_non_nullable
as String?,preferredTime: freezed == preferredTime ? _self.preferredTime : preferredTime // ignore: cast_nullable_to_non_nullable
as PreferredTime?,knowledgeLevel: freezed == knowledgeLevel ? _self.knowledgeLevel : knowledgeLevel // ignore: cast_nullable_to_non_nullable
as KnowledgeLevel?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CandidateStatus,lessonTime: freezed == lessonTime ? _self.lessonTime : lessonTime // ignore: cast_nullable_to_non_nullable
as String?,howFoundUs: freezed == howFoundUs ? _self.howFoundUs : howFoundUs // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

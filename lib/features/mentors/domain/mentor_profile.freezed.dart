// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mentor_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MentorProfile {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get fullName;@JsonKey(fromJson: nonEmptyString) String? get email;@JsonKey(fromJson: nonEmptyString) String? get phone;@JsonKey(fromJson: nonEmptyString) String? get address;@JsonKey(fromJson: parseBirthday) DateTime? get birthday;/// Years of work, as the person entered it.
 int? get experience;@JsonKey(fromJson: Gender.fromValue) Gender? get gender;@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? get activeStatus;@JsonKey(name: 'imagePath', fromJson: fileUrl) String? get imageUrl;/// Where the server keeps the document, `null` without one; the file itself comes from
/// `GET /Mentor/document/{id}`.
@JsonKey(name: 'document', fromJson: nonEmptyString) String? get documentPath; int? get centerId;@JsonKey(fromJson: nonEmptyString) String? get username;@JsonKey(fromJson: nonEmptyString) String? get centerName; int? get groupsCount; int? get studentsCount;/// A payroll contract is in force today; `null` outside the list.
 bool? get hasActiveContract;
/// Create a copy of MentorProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentorProfileCopyWith<MentorProfile> get copyWith => _$MentorProfileCopyWithImpl<MentorProfile>(this as MentorProfile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MentorProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentorProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.birthday, _this.birthday) || other.birthday == _this.birthday)&&(identical(other.experience, _this.experience) || other.experience == _this.experience)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.activeStatus, _this.activeStatus) || other.activeStatus == _this.activeStatus)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.documentPath, _this.documentPath) || other.documentPath == _this.documentPath)&&(identical(other.centerId, _this.centerId) || other.centerId == _this.centerId)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.centerName, _this.centerName) || other.centerName == _this.centerName)&&(identical(other.groupsCount, _this.groupsCount) || other.groupsCount == _this.groupsCount)&&(identical(other.studentsCount, _this.studentsCount) || other.studentsCount == _this.studentsCount)&&(identical(other.hasActiveContract, _this.hasActiveContract) || other.hasActiveContract == _this.hasActiveContract));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentorProfile;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.email,_this.phone,_this.address,_this.birthday,_this.experience,_this.gender,_this.activeStatus,_this.imageUrl,_this.documentPath,_this.centerId,_this.username,_this.centerName,_this.groupsCount,_this.studentsCount,_this.hasActiveContract);
}

@override
String toString() {
  final _this = this as MentorProfile;
  return 'MentorProfile(id: ${_this.id}, fullName: ${_this.fullName}, email: ${_this.email}, phone: ${_this.phone}, address: ${_this.address}, birthday: ${_this.birthday}, experience: ${_this.experience}, gender: ${_this.gender}, activeStatus: ${_this.activeStatus}, imageUrl: ${_this.imageUrl}, documentPath: ${_this.documentPath}, centerId: ${_this.centerId}, username: ${_this.username}, centerName: ${_this.centerName}, groupsCount: ${_this.groupsCount}, studentsCount: ${_this.studentsCount}, hasActiveContract: ${_this.hasActiveContract})';
}


}

/// @nodoc
abstract mixin class $MentorProfileCopyWith<$Res>  {
  factory $MentorProfileCopyWith(MentorProfile value, $Res Function(MentorProfile) _then) = _$MentorProfileCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: nonEmptyString) String? email,@JsonKey(fromJson: nonEmptyString) String? phone,@JsonKey(fromJson: nonEmptyString) String? address,@JsonKey(fromJson: parseBirthday) DateTime? birthday, int? experience,@JsonKey(fromJson: Gender.fromValue) Gender? gender,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? activeStatus,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(name: 'document', fromJson: nonEmptyString) String? documentPath, int? centerId,@JsonKey(fromJson: nonEmptyString) String? username,@JsonKey(fromJson: nonEmptyString) String? centerName, int? groupsCount, int? studentsCount, bool? hasActiveContract
});




}
/// @nodoc
class _$MentorProfileCopyWithImpl<$Res>
    implements $MentorProfileCopyWith<$Res> {
  _$MentorProfileCopyWithImpl(this._self, this._then);

  final MentorProfile _self;
  final $Res Function(MentorProfile) _then;

/// Create a copy of MentorProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? email = freezed,Object? phone = freezed,Object? address = freezed,Object? birthday = freezed,Object? experience = freezed,Object? gender = freezed,Object? activeStatus = freezed,Object? imageUrl = freezed,Object? documentPath = freezed,Object? centerId = freezed,Object? username = freezed,Object? centerName = freezed,Object? groupsCount = freezed,Object? studentsCount = freezed,Object? hasActiveContract = freezed,}) {
  return _then(MentorProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,birthday: freezed == birthday ? _self.birthday : birthday // ignore: cast_nullable_to_non_nullable
as DateTime?,experience: freezed == experience ? _self.experience : experience // ignore: cast_nullable_to_non_nullable
as int?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,activeStatus: freezed == activeStatus ? _self.activeStatus : activeStatus // ignore: cast_nullable_to_non_nullable
as GroupStatus?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,documentPath: freezed == documentPath ? _self.documentPath : documentPath // ignore: cast_nullable_to_non_nullable
as String?,centerId: freezed == centerId ? _self.centerId : centerId // ignore: cast_nullable_to_non_nullable
as int?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,groupsCount: freezed == groupsCount ? _self.groupsCount : groupsCount // ignore: cast_nullable_to_non_nullable
as int?,studentsCount: freezed == studentsCount ? _self.studentsCount : studentsCount // ignore: cast_nullable_to_non_nullable
as int?,hasActiveContract: freezed == hasActiveContract ? _self.hasActiveContract : hasActiveContract // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [MentorProfile].
extension MentorProfilePatterns on MentorProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentorProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentorProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentorProfile value)  $default,){
final _that = this;
switch (_that) {
case _MentorProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentorProfile value)?  $default,){
final _that = this;
switch (_that) {
case _MentorProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? email, @JsonKey(fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: nonEmptyString)  String? address, @JsonKey(fromJson: parseBirthday)  DateTime? birthday,  int? experience, @JsonKey(fromJson: Gender.fromValue)  Gender? gender, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? activeStatus, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(name: 'document', fromJson: nonEmptyString)  String? documentPath,  int? centerId, @JsonKey(fromJson: nonEmptyString)  String? username, @JsonKey(fromJson: nonEmptyString)  String? centerName,  int? groupsCount,  int? studentsCount,  bool? hasActiveContract)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentorProfile() when $default != null:
return $default(_that.id,_that.fullName,_that.email,_that.phone,_that.address,_that.birthday,_that.experience,_that.gender,_that.activeStatus,_that.imageUrl,_that.documentPath,_that.centerId,_that.username,_that.centerName,_that.groupsCount,_that.studentsCount,_that.hasActiveContract);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? email, @JsonKey(fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: nonEmptyString)  String? address, @JsonKey(fromJson: parseBirthday)  DateTime? birthday,  int? experience, @JsonKey(fromJson: Gender.fromValue)  Gender? gender, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? activeStatus, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(name: 'document', fromJson: nonEmptyString)  String? documentPath,  int? centerId, @JsonKey(fromJson: nonEmptyString)  String? username, @JsonKey(fromJson: nonEmptyString)  String? centerName,  int? groupsCount,  int? studentsCount,  bool? hasActiveContract)  $default,) {final _that = this;
switch (_that) {
case _MentorProfile():
return $default(_that.id,_that.fullName,_that.email,_that.phone,_that.address,_that.birthday,_that.experience,_that.gender,_that.activeStatus,_that.imageUrl,_that.documentPath,_that.centerId,_that.username,_that.centerName,_that.groupsCount,_that.studentsCount,_that.hasActiveContract);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? email, @JsonKey(fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: nonEmptyString)  String? address, @JsonKey(fromJson: parseBirthday)  DateTime? birthday,  int? experience, @JsonKey(fromJson: Gender.fromValue)  Gender? gender, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? activeStatus, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(name: 'document', fromJson: nonEmptyString)  String? documentPath,  int? centerId, @JsonKey(fromJson: nonEmptyString)  String? username, @JsonKey(fromJson: nonEmptyString)  String? centerName,  int? groupsCount,  int? studentsCount,  bool? hasActiveContract)?  $default,) {final _that = this;
switch (_that) {
case _MentorProfile() when $default != null:
return $default(_that.id,_that.fullName,_that.email,_that.phone,_that.address,_that.birthday,_that.experience,_that.gender,_that.activeStatus,_that.imageUrl,_that.documentPath,_that.centerId,_that.username,_that.centerName,_that.groupsCount,_that.studentsCount,_that.hasActiveContract);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MentorProfile implements MentorProfile {
  const _MentorProfile({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.fullName, @JsonKey(fromJson: nonEmptyString) this.email, @JsonKey(fromJson: nonEmptyString) this.phone, @JsonKey(fromJson: nonEmptyString) this.address, @JsonKey(fromJson: parseBirthday) this.birthday, this.experience, @JsonKey(fromJson: Gender.fromValue) this.gender, @JsonKey(fromJson: GroupStatus.fromValue) this.activeStatus, @JsonKey(name: 'imagePath', fromJson: fileUrl) this.imageUrl, @JsonKey(name: 'document', fromJson: nonEmptyString) this.documentPath, this.centerId, @JsonKey(fromJson: nonEmptyString) this.username, @JsonKey(fromJson: nonEmptyString) this.centerName, this.groupsCount, this.studentsCount, this.hasActiveContract});
  factory _MentorProfile.fromJson(Map<String, dynamic> json) => _$MentorProfileFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String fullName;
@override@JsonKey(fromJson: nonEmptyString) final  String? email;
@override@JsonKey(fromJson: nonEmptyString) final  String? phone;
@override@JsonKey(fromJson: nonEmptyString) final  String? address;
@override@JsonKey(fromJson: parseBirthday) final  DateTime? birthday;
/// Years of work, as the person entered it.
@override final  int? experience;
@override@JsonKey(fromJson: Gender.fromValue) final  Gender? gender;
@override@JsonKey(fromJson: GroupStatus.fromValue) final  GroupStatus? activeStatus;
@override@JsonKey(name: 'imagePath', fromJson: fileUrl) final  String? imageUrl;
/// Where the server keeps the document, `null` without one; the file itself comes from
/// `GET /Mentor/document/{id}`.
@override@JsonKey(name: 'document', fromJson: nonEmptyString) final  String? documentPath;
@override final  int? centerId;
@override@JsonKey(fromJson: nonEmptyString) final  String? username;
@override@JsonKey(fromJson: nonEmptyString) final  String? centerName;
@override final  int? groupsCount;
@override final  int? studentsCount;
/// A payroll contract is in force today; `null` outside the list.
@override final  bool? hasActiveContract;

/// Create a copy of MentorProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentorProfileCopyWith<_MentorProfile> get copyWith => __$MentorProfileCopyWithImpl<_MentorProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentorProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&(identical(other.birthday, birthday) || other.birthday == birthday)&&(identical(other.experience, experience) || other.experience == experience)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.activeStatus, activeStatus) || other.activeStatus == activeStatus)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.documentPath, documentPath) || other.documentPath == documentPath)&&(identical(other.centerId, centerId) || other.centerId == centerId)&&(identical(other.username, username) || other.username == username)&&(identical(other.centerName, centerName) || other.centerName == centerName)&&(identical(other.groupsCount, groupsCount) || other.groupsCount == groupsCount)&&(identical(other.studentsCount, studentsCount) || other.studentsCount == studentsCount)&&(identical(other.hasActiveContract, hasActiveContract) || other.hasActiveContract == hasActiveContract));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,email,phone,address,birthday,experience,gender,activeStatus,imageUrl,documentPath,centerId,username,centerName,groupsCount,studentsCount,hasActiveContract);
}

@override
String toString() {
    return 'MentorProfile(id: $id, fullName: $fullName, email: $email, phone: $phone, address: $address, birthday: $birthday, experience: $experience, gender: $gender, activeStatus: $activeStatus, imageUrl: $imageUrl, documentPath: $documentPath, centerId: $centerId, username: $username, centerName: $centerName, groupsCount: $groupsCount, studentsCount: $studentsCount, hasActiveContract: $hasActiveContract)';
}


}

/// @nodoc
abstract mixin class _$MentorProfileCopyWith<$Res> implements $MentorProfileCopyWith<$Res> {
  factory _$MentorProfileCopyWith(_MentorProfile value, $Res Function(_MentorProfile) _then) = __$MentorProfileCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: nonEmptyString) String? email,@JsonKey(fromJson: nonEmptyString) String? phone,@JsonKey(fromJson: nonEmptyString) String? address,@JsonKey(fromJson: parseBirthday) DateTime? birthday, int? experience,@JsonKey(fromJson: Gender.fromValue) Gender? gender,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? activeStatus,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(name: 'document', fromJson: nonEmptyString) String? documentPath, int? centerId,@JsonKey(fromJson: nonEmptyString) String? username,@JsonKey(fromJson: nonEmptyString) String? centerName, int? groupsCount, int? studentsCount, bool? hasActiveContract
});




}
/// @nodoc
class __$MentorProfileCopyWithImpl<$Res>
    implements _$MentorProfileCopyWith<$Res> {
  __$MentorProfileCopyWithImpl(this._self, this._then);

  final _MentorProfile _self;
  final $Res Function(_MentorProfile) _then;

/// Create a copy of MentorProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? email = freezed,Object? phone = freezed,Object? address = freezed,Object? birthday = freezed,Object? experience = freezed,Object? gender = freezed,Object? activeStatus = freezed,Object? imageUrl = freezed,Object? documentPath = freezed,Object? centerId = freezed,Object? username = freezed,Object? centerName = freezed,Object? groupsCount = freezed,Object? studentsCount = freezed,Object? hasActiveContract = freezed,}) {
  return _then(_MentorProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,birthday: freezed == birthday ? _self.birthday : birthday // ignore: cast_nullable_to_non_nullable
as DateTime?,experience: freezed == experience ? _self.experience : experience // ignore: cast_nullable_to_non_nullable
as int?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,activeStatus: freezed == activeStatus ? _self.activeStatus : activeStatus // ignore: cast_nullable_to_non_nullable
as GroupStatus?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,documentPath: freezed == documentPath ? _self.documentPath : documentPath // ignore: cast_nullable_to_non_nullable
as String?,centerId: freezed == centerId ? _self.centerId : centerId // ignore: cast_nullable_to_non_nullable
as int?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,groupsCount: freezed == groupsCount ? _self.groupsCount : groupsCount // ignore: cast_nullable_to_non_nullable
as int?,studentsCount: freezed == studentsCount ? _self.studentsCount : studentsCount // ignore: cast_nullable_to_non_nullable
as int?,hasActiveContract: freezed == hasActiveContract ? _self.hasActiveContract : hasActiveContract // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on

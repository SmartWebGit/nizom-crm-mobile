// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserProfile {

@JsonKey(name: 'userId', defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get fullName;@JsonKey(fromJson: nonEmptyString) String? get username;@JsonKey(fromJson: nonEmptyString) String? get email;@JsonKey(fromJson: nonEmptyString) String? get phoneNumber;@JsonKey(fromJson: nonEmptyString) String? get address;@JsonKey(fromJson: _parseRole) Role? get role;@JsonKey(name: 'image', fromJson: fileUrl) String? get imageUrl; int? get centerId;@JsonKey(fromJson: nonEmptyString) String? get centerName;@JsonKey(fromJson: parseBirthday) DateTime? get dateOfBirth;/// Only from a valid birthday: the backend `age` of a placeholder date is nonsense.
@JsonKey(readValue: _readBirthday, fromJson: _parseAge) int? get age;/// Parsed via [Gender.fromValue]; `null` when absent from `GET /User/me`.
@JsonKey(fromJson: Gender.fromValue) Gender? get gender;/// `0` = Active, `1` = Inactive, `2` = Completed (`ActiveStatus` on the backend).
@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? get activeStatus;
/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileCopyWith<UserProfile> get copyWith => _$UserProfileCopyWithImpl<UserProfile>(this as UserProfile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UserProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phoneNumber, _this.phoneNumber) || other.phoneNumber == _this.phoneNumber)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.centerId, _this.centerId) || other.centerId == _this.centerId)&&(identical(other.centerName, _this.centerName) || other.centerName == _this.centerName)&&(identical(other.dateOfBirth, _this.dateOfBirth) || other.dateOfBirth == _this.dateOfBirth)&&(identical(other.age, _this.age) || other.age == _this.age)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.activeStatus, _this.activeStatus) || other.activeStatus == _this.activeStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserProfile;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.username,_this.email,_this.phoneNumber,_this.address,_this.role,_this.imageUrl,_this.centerId,_this.centerName,_this.dateOfBirth,_this.age,_this.gender,_this.activeStatus);
}

@override
String toString() {
  final _this = this as UserProfile;
  return 'UserProfile(id: ${_this.id}, fullName: ${_this.fullName}, username: ${_this.username}, email: ${_this.email}, phoneNumber: ${_this.phoneNumber}, address: ${_this.address}, role: ${_this.role}, imageUrl: ${_this.imageUrl}, centerId: ${_this.centerId}, centerName: ${_this.centerName}, dateOfBirth: ${_this.dateOfBirth}, age: ${_this.age}, gender: ${_this.gender}, activeStatus: ${_this.activeStatus})';
}


}

/// @nodoc
abstract mixin class $UserProfileCopyWith<$Res>  {
  factory $UserProfileCopyWith(UserProfile value, $Res Function(UserProfile) _then) = _$UserProfileCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'userId', defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: nonEmptyString) String? username,@JsonKey(fromJson: nonEmptyString) String? email,@JsonKey(fromJson: nonEmptyString) String? phoneNumber,@JsonKey(fromJson: nonEmptyString) String? address,@JsonKey(fromJson: _parseRole) Role? role,@JsonKey(name: 'image', fromJson: fileUrl) String? imageUrl, int? centerId,@JsonKey(fromJson: nonEmptyString) String? centerName,@JsonKey(fromJson: parseBirthday) DateTime? dateOfBirth,@JsonKey(readValue: _readBirthday, fromJson: _parseAge) int? age,@JsonKey(fromJson: Gender.fromValue) Gender? gender,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? activeStatus
});




}
/// @nodoc
class _$UserProfileCopyWithImpl<$Res>
    implements $UserProfileCopyWith<$Res> {
  _$UserProfileCopyWithImpl(this._self, this._then);

  final UserProfile _self;
  final $Res Function(UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? username = freezed,Object? email = freezed,Object? phoneNumber = freezed,Object? address = freezed,Object? role = freezed,Object? imageUrl = freezed,Object? centerId = freezed,Object? centerName = freezed,Object? dateOfBirth = freezed,Object? age = freezed,Object? gender = freezed,Object? activeStatus = freezed,}) {
  return _then(UserProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,centerId: freezed == centerId ? _self.centerId : centerId // ignore: cast_nullable_to_non_nullable
as int?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,activeStatus: freezed == activeStatus ? _self.activeStatus : activeStatus // ignore: cast_nullable_to_non_nullable
as GroupStatus?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserProfile].
extension UserProfilePatterns on UserProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserProfile value)  $default,){
final _that = this;
switch (_that) {
case _UserProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserProfile value)?  $default,){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'userId', defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? username, @JsonKey(fromJson: nonEmptyString)  String? email, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(fromJson: nonEmptyString)  String? address, @JsonKey(fromJson: _parseRole)  Role? role, @JsonKey(name: 'image', fromJson: fileUrl)  String? imageUrl,  int? centerId, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: parseBirthday)  DateTime? dateOfBirth, @JsonKey(readValue: _readBirthday, fromJson: _parseAge)  int? age, @JsonKey(fromJson: Gender.fromValue)  Gender? gender, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? activeStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.id,_that.fullName,_that.username,_that.email,_that.phoneNumber,_that.address,_that.role,_that.imageUrl,_that.centerId,_that.centerName,_that.dateOfBirth,_that.age,_that.gender,_that.activeStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'userId', defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? username, @JsonKey(fromJson: nonEmptyString)  String? email, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(fromJson: nonEmptyString)  String? address, @JsonKey(fromJson: _parseRole)  Role? role, @JsonKey(name: 'image', fromJson: fileUrl)  String? imageUrl,  int? centerId, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: parseBirthday)  DateTime? dateOfBirth, @JsonKey(readValue: _readBirthday, fromJson: _parseAge)  int? age, @JsonKey(fromJson: Gender.fromValue)  Gender? gender, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? activeStatus)  $default,) {final _that = this;
switch (_that) {
case _UserProfile():
return $default(_that.id,_that.fullName,_that.username,_that.email,_that.phoneNumber,_that.address,_that.role,_that.imageUrl,_that.centerId,_that.centerName,_that.dateOfBirth,_that.age,_that.gender,_that.activeStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'userId', defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? username, @JsonKey(fromJson: nonEmptyString)  String? email, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(fromJson: nonEmptyString)  String? address, @JsonKey(fromJson: _parseRole)  Role? role, @JsonKey(name: 'image', fromJson: fileUrl)  String? imageUrl,  int? centerId, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: parseBirthday)  DateTime? dateOfBirth, @JsonKey(readValue: _readBirthday, fromJson: _parseAge)  int? age, @JsonKey(fromJson: Gender.fromValue)  Gender? gender, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? activeStatus)?  $default,) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.id,_that.fullName,_that.username,_that.email,_that.phoneNumber,_that.address,_that.role,_that.imageUrl,_that.centerId,_that.centerName,_that.dateOfBirth,_that.age,_that.gender,_that.activeStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _UserProfile implements UserProfile {
  const _UserProfile({@JsonKey(name: 'userId', defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.fullName, @JsonKey(fromJson: nonEmptyString) this.username, @JsonKey(fromJson: nonEmptyString) this.email, @JsonKey(fromJson: nonEmptyString) this.phoneNumber, @JsonKey(fromJson: nonEmptyString) this.address, @JsonKey(fromJson: _parseRole) this.role, @JsonKey(name: 'image', fromJson: fileUrl) this.imageUrl, this.centerId, @JsonKey(fromJson: nonEmptyString) this.centerName, @JsonKey(fromJson: parseBirthday) this.dateOfBirth, @JsonKey(readValue: _readBirthday, fromJson: _parseAge) this.age, @JsonKey(fromJson: Gender.fromValue) this.gender, @JsonKey(fromJson: GroupStatus.fromValue) this.activeStatus});
  factory _UserProfile.fromJson(Map<String, dynamic> json) => _$UserProfileFromJson(json);

@override@JsonKey(name: 'userId', defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String fullName;
@override@JsonKey(fromJson: nonEmptyString) final  String? username;
@override@JsonKey(fromJson: nonEmptyString) final  String? email;
@override@JsonKey(fromJson: nonEmptyString) final  String? phoneNumber;
@override@JsonKey(fromJson: nonEmptyString) final  String? address;
@override@JsonKey(fromJson: _parseRole) final  Role? role;
@override@JsonKey(name: 'image', fromJson: fileUrl) final  String? imageUrl;
@override final  int? centerId;
@override@JsonKey(fromJson: nonEmptyString) final  String? centerName;
@override@JsonKey(fromJson: parseBirthday) final  DateTime? dateOfBirth;
/// Only from a valid birthday: the backend `age` of a placeholder date is nonsense.
@override@JsonKey(readValue: _readBirthday, fromJson: _parseAge) final  int? age;
/// Parsed via [Gender.fromValue]; `null` when absent from `GET /User/me`.
@override@JsonKey(fromJson: Gender.fromValue) final  Gender? gender;
/// `0` = Active, `1` = Inactive, `2` = Completed (`ActiveStatus` on the backend).
@override@JsonKey(fromJson: GroupStatus.fromValue) final  GroupStatus? activeStatus;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserProfileCopyWith<_UserProfile> get copyWith => __$UserProfileCopyWithImpl<_UserProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.username, username) || other.username == username)&&(identical(other.email, email) || other.email == email)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.address, address) || other.address == address)&&(identical(other.role, role) || other.role == role)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.centerId, centerId) || other.centerId == centerId)&&(identical(other.centerName, centerName) || other.centerName == centerName)&&(identical(other.dateOfBirth, dateOfBirth) || other.dateOfBirth == dateOfBirth)&&(identical(other.age, age) || other.age == age)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.activeStatus, activeStatus) || other.activeStatus == activeStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,username,email,phoneNumber,address,role,imageUrl,centerId,centerName,dateOfBirth,age,gender,activeStatus);
}

@override
String toString() {
    return 'UserProfile(id: $id, fullName: $fullName, username: $username, email: $email, phoneNumber: $phoneNumber, address: $address, role: $role, imageUrl: $imageUrl, centerId: $centerId, centerName: $centerName, dateOfBirth: $dateOfBirth, age: $age, gender: $gender, activeStatus: $activeStatus)';
}


}

/// @nodoc
abstract mixin class _$UserProfileCopyWith<$Res> implements $UserProfileCopyWith<$Res> {
  factory _$UserProfileCopyWith(_UserProfile value, $Res Function(_UserProfile) _then) = __$UserProfileCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'userId', defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: nonEmptyString) String? username,@JsonKey(fromJson: nonEmptyString) String? email,@JsonKey(fromJson: nonEmptyString) String? phoneNumber,@JsonKey(fromJson: nonEmptyString) String? address,@JsonKey(fromJson: _parseRole) Role? role,@JsonKey(name: 'image', fromJson: fileUrl) String? imageUrl, int? centerId,@JsonKey(fromJson: nonEmptyString) String? centerName,@JsonKey(fromJson: parseBirthday) DateTime? dateOfBirth,@JsonKey(readValue: _readBirthday, fromJson: _parseAge) int? age,@JsonKey(fromJson: Gender.fromValue) Gender? gender,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? activeStatus
});




}
/// @nodoc
class __$UserProfileCopyWithImpl<$Res>
    implements _$UserProfileCopyWith<$Res> {
  __$UserProfileCopyWithImpl(this._self, this._then);

  final _UserProfile _self;
  final $Res Function(_UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? username = freezed,Object? email = freezed,Object? phoneNumber = freezed,Object? address = freezed,Object? role = freezed,Object? imageUrl = freezed,Object? centerId = freezed,Object? centerName = freezed,Object? dateOfBirth = freezed,Object? age = freezed,Object? gender = freezed,Object? activeStatus = freezed,}) {
  return _then(_UserProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,centerId: freezed == centerId ? _self.centerId : centerId // ignore: cast_nullable_to_non_nullable
as int?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,activeStatus: freezed == activeStatus ? _self.activeStatus : activeStatus // ignore: cast_nullable_to_non_nullable
as GroupStatus?,
  ));
}


}

// dart format on

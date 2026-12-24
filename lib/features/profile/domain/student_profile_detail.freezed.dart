// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_profile_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudentProfileDetail {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get fullName;@JsonKey(fromJson: nonEmptyString) String? get email;@JsonKey(fromJson: nonEmptyString) String? get phone;@JsonKey(fromJson: nonEmptyString) String? get address;@JsonKey(fromJson: parseBirthday) DateTime? get birthday;@JsonKey(fromJson: Gender.fromValue) Gender? get gender;@JsonKey(fromJson: nonEmptyString) String? get username;/// The photo: from the login, else from the student's card.
@JsonKey(name: 'imagePath', fromJson: fileUrl) String? get imageUrl;/// Where the server keeps the document, `null` without one; the file itself comes from
/// `GET /Student/document/{id}` (the staff and the student, not a mentor).
@JsonKey(name: 'document', fromJson: nonEmptyString) String? get documentPath;@JsonKey(fromJson: nonEmptyString) String? get centerName;@JsonKey(fromJson: parseDate) DateTime? get createdAt;/// `0` Active, `1` Inactive, `2` Completed (`ActiveStatus`): set by hand only, never on its
/// own (`nizom-docs/api/students.md` §6).
@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? get activeStatus;@JsonKey(readValue: objectList) List<StudentGuardian> get guardians;
/// Create a copy of StudentProfileDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentProfileDetailCopyWith<StudentProfileDetail> get copyWith => _$StudentProfileDetailCopyWithImpl<StudentProfileDetail>(this as StudentProfileDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudentProfileDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentProfileDetail&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.birthday, _this.birthday) || other.birthday == _this.birthday)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.documentPath, _this.documentPath) || other.documentPath == _this.documentPath)&&(identical(other.centerName, _this.centerName) || other.centerName == _this.centerName)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.activeStatus, _this.activeStatus) || other.activeStatus == _this.activeStatus)&&const DeepCollectionEquality().equals(other.guardians, _this.guardians));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudentProfileDetail;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.email,_this.phone,_this.address,_this.birthday,_this.gender,_this.username,_this.imageUrl,_this.documentPath,_this.centerName,_this.createdAt,_this.activeStatus,const DeepCollectionEquality().hash(_this.guardians));
}

@override
String toString() {
  final _this = this as StudentProfileDetail;
  return 'StudentProfileDetail(id: ${_this.id}, fullName: ${_this.fullName}, email: ${_this.email}, phone: ${_this.phone}, address: ${_this.address}, birthday: ${_this.birthday}, gender: ${_this.gender}, username: ${_this.username}, imageUrl: ${_this.imageUrl}, documentPath: ${_this.documentPath}, centerName: ${_this.centerName}, createdAt: ${_this.createdAt}, activeStatus: ${_this.activeStatus}, guardians: ${_this.guardians})';
}


}

/// @nodoc
abstract mixin class $StudentProfileDetailCopyWith<$Res>  {
  factory $StudentProfileDetailCopyWith(StudentProfileDetail value, $Res Function(StudentProfileDetail) _then) = _$StudentProfileDetailCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: nonEmptyString) String? email,@JsonKey(fromJson: nonEmptyString) String? phone,@JsonKey(fromJson: nonEmptyString) String? address,@JsonKey(fromJson: parseBirthday) DateTime? birthday,@JsonKey(fromJson: Gender.fromValue) Gender? gender,@JsonKey(fromJson: nonEmptyString) String? username,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(name: 'document', fromJson: nonEmptyString) String? documentPath,@JsonKey(fromJson: nonEmptyString) String? centerName,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? activeStatus,@JsonKey(readValue: objectList) List<StudentGuardian> guardians
});




}
/// @nodoc
class _$StudentProfileDetailCopyWithImpl<$Res>
    implements $StudentProfileDetailCopyWith<$Res> {
  _$StudentProfileDetailCopyWithImpl(this._self, this._then);

  final StudentProfileDetail _self;
  final $Res Function(StudentProfileDetail) _then;

/// Create a copy of StudentProfileDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? email = freezed,Object? phone = freezed,Object? address = freezed,Object? birthday = freezed,Object? gender = freezed,Object? username = freezed,Object? imageUrl = freezed,Object? documentPath = freezed,Object? centerName = freezed,Object? createdAt = freezed,Object? activeStatus = freezed,Object? guardians = null,}) {
  return _then(StudentProfileDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,birthday: freezed == birthday ? _self.birthday : birthday // ignore: cast_nullable_to_non_nullable
as DateTime?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,documentPath: freezed == documentPath ? _self.documentPath : documentPath // ignore: cast_nullable_to_non_nullable
as String?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,activeStatus: freezed == activeStatus ? _self.activeStatus : activeStatus // ignore: cast_nullable_to_non_nullable
as GroupStatus?,guardians: null == guardians ? _self.guardians : guardians // ignore: cast_nullable_to_non_nullable
as List<StudentGuardian>,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentProfileDetail].
extension StudentProfileDetailPatterns on StudentProfileDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentProfileDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentProfileDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentProfileDetail value)  $default,){
final _that = this;
switch (_that) {
case _StudentProfileDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentProfileDetail value)?  $default,){
final _that = this;
switch (_that) {
case _StudentProfileDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? email, @JsonKey(fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: nonEmptyString)  String? address, @JsonKey(fromJson: parseBirthday)  DateTime? birthday, @JsonKey(fromJson: Gender.fromValue)  Gender? gender, @JsonKey(fromJson: nonEmptyString)  String? username, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(name: 'document', fromJson: nonEmptyString)  String? documentPath, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? activeStatus, @JsonKey(readValue: objectList)  List<StudentGuardian> guardians)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentProfileDetail() when $default != null:
return $default(_that.id,_that.fullName,_that.email,_that.phone,_that.address,_that.birthday,_that.gender,_that.username,_that.imageUrl,_that.documentPath,_that.centerName,_that.createdAt,_that.activeStatus,_that.guardians);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? email, @JsonKey(fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: nonEmptyString)  String? address, @JsonKey(fromJson: parseBirthday)  DateTime? birthday, @JsonKey(fromJson: Gender.fromValue)  Gender? gender, @JsonKey(fromJson: nonEmptyString)  String? username, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(name: 'document', fromJson: nonEmptyString)  String? documentPath, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? activeStatus, @JsonKey(readValue: objectList)  List<StudentGuardian> guardians)  $default,) {final _that = this;
switch (_that) {
case _StudentProfileDetail():
return $default(_that.id,_that.fullName,_that.email,_that.phone,_that.address,_that.birthday,_that.gender,_that.username,_that.imageUrl,_that.documentPath,_that.centerName,_that.createdAt,_that.activeStatus,_that.guardians);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? email, @JsonKey(fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: nonEmptyString)  String? address, @JsonKey(fromJson: parseBirthday)  DateTime? birthday, @JsonKey(fromJson: Gender.fromValue)  Gender? gender, @JsonKey(fromJson: nonEmptyString)  String? username, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(name: 'document', fromJson: nonEmptyString)  String? documentPath, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: parseDate)  DateTime? createdAt, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? activeStatus, @JsonKey(readValue: objectList)  List<StudentGuardian> guardians)?  $default,) {final _that = this;
switch (_that) {
case _StudentProfileDetail() when $default != null:
return $default(_that.id,_that.fullName,_that.email,_that.phone,_that.address,_that.birthday,_that.gender,_that.username,_that.imageUrl,_that.documentPath,_that.centerName,_that.createdAt,_that.activeStatus,_that.guardians);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StudentProfileDetail implements StudentProfileDetail {
  const _StudentProfileDetail({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.fullName, @JsonKey(fromJson: nonEmptyString) this.email, @JsonKey(fromJson: nonEmptyString) this.phone, @JsonKey(fromJson: nonEmptyString) this.address, @JsonKey(fromJson: parseBirthday) this.birthday, @JsonKey(fromJson: Gender.fromValue) this.gender, @JsonKey(fromJson: nonEmptyString) this.username, @JsonKey(name: 'imagePath', fromJson: fileUrl) this.imageUrl, @JsonKey(name: 'document', fromJson: nonEmptyString) this.documentPath, @JsonKey(fromJson: nonEmptyString) this.centerName, @JsonKey(fromJson: parseDate) this.createdAt, @JsonKey(fromJson: GroupStatus.fromValue) this.activeStatus, @JsonKey(readValue: objectList)  List<StudentGuardian> guardians = const []}): _guardians = guardians;
  factory _StudentProfileDetail.fromJson(Map<String, dynamic> json) => _$StudentProfileDetailFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String fullName;
@override@JsonKey(fromJson: nonEmptyString) final  String? email;
@override@JsonKey(fromJson: nonEmptyString) final  String? phone;
@override@JsonKey(fromJson: nonEmptyString) final  String? address;
@override@JsonKey(fromJson: parseBirthday) final  DateTime? birthday;
@override@JsonKey(fromJson: Gender.fromValue) final  Gender? gender;
@override@JsonKey(fromJson: nonEmptyString) final  String? username;
/// The photo: from the login, else from the student's card.
@override@JsonKey(name: 'imagePath', fromJson: fileUrl) final  String? imageUrl;
/// Where the server keeps the document, `null` without one; the file itself comes from
/// `GET /Student/document/{id}` (the staff and the student, not a mentor).
@override@JsonKey(name: 'document', fromJson: nonEmptyString) final  String? documentPath;
@override@JsonKey(fromJson: nonEmptyString) final  String? centerName;
@override@JsonKey(fromJson: parseDate) final  DateTime? createdAt;
/// `0` Active, `1` Inactive, `2` Completed (`ActiveStatus`): set by hand only, never on its
/// own (`nizom-docs/api/students.md` §6).
@override@JsonKey(fromJson: GroupStatus.fromValue) final  GroupStatus? activeStatus;
 final  List<StudentGuardian> _guardians;
@override@JsonKey(readValue: objectList) List<StudentGuardian> get guardians {
  if (_guardians is EqualUnmodifiableListView) return _guardians;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_guardians);
}


/// Create a copy of StudentProfileDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentProfileDetailCopyWith<_StudentProfileDetail> get copyWith => __$StudentProfileDetailCopyWithImpl<_StudentProfileDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentProfileDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&(identical(other.birthday, birthday) || other.birthday == birthday)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.username, username) || other.username == username)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.documentPath, documentPath) || other.documentPath == documentPath)&&(identical(other.centerName, centerName) || other.centerName == centerName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.activeStatus, activeStatus) || other.activeStatus == activeStatus)&&const DeepCollectionEquality().equals(other.guardians, _guardians));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,email,phone,address,birthday,gender,username,imageUrl,documentPath,centerName,createdAt,activeStatus,const DeepCollectionEquality().hash(_guardians));
}

@override
String toString() {
    return 'StudentProfileDetail(id: $id, fullName: $fullName, email: $email, phone: $phone, address: $address, birthday: $birthday, gender: $gender, username: $username, imageUrl: $imageUrl, documentPath: $documentPath, centerName: $centerName, createdAt: $createdAt, activeStatus: $activeStatus, guardians: $guardians)';
}


}

/// @nodoc
abstract mixin class _$StudentProfileDetailCopyWith<$Res> implements $StudentProfileDetailCopyWith<$Res> {
  factory _$StudentProfileDetailCopyWith(_StudentProfileDetail value, $Res Function(_StudentProfileDetail) _then) = __$StudentProfileDetailCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: nonEmptyString) String? email,@JsonKey(fromJson: nonEmptyString) String? phone,@JsonKey(fromJson: nonEmptyString) String? address,@JsonKey(fromJson: parseBirthday) DateTime? birthday,@JsonKey(fromJson: Gender.fromValue) Gender? gender,@JsonKey(fromJson: nonEmptyString) String? username,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(name: 'document', fromJson: nonEmptyString) String? documentPath,@JsonKey(fromJson: nonEmptyString) String? centerName,@JsonKey(fromJson: parseDate) DateTime? createdAt,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? activeStatus,@JsonKey(readValue: objectList) List<StudentGuardian> guardians
});




}
/// @nodoc
class __$StudentProfileDetailCopyWithImpl<$Res>
    implements _$StudentProfileDetailCopyWith<$Res> {
  __$StudentProfileDetailCopyWithImpl(this._self, this._then);

  final _StudentProfileDetail _self;
  final $Res Function(_StudentProfileDetail) _then;

/// Create a copy of StudentProfileDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? email = freezed,Object? phone = freezed,Object? address = freezed,Object? birthday = freezed,Object? gender = freezed,Object? username = freezed,Object? imageUrl = freezed,Object? documentPath = freezed,Object? centerName = freezed,Object? createdAt = freezed,Object? activeStatus = freezed,Object? guardians = null,}) {
  return _then(_StudentProfileDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,birthday: freezed == birthday ? _self.birthday : birthday // ignore: cast_nullable_to_non_nullable
as DateTime?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,documentPath: freezed == documentPath ? _self.documentPath : documentPath // ignore: cast_nullable_to_non_nullable
as String?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,activeStatus: freezed == activeStatus ? _self.activeStatus : activeStatus // ignore: cast_nullable_to_non_nullable
as GroupStatus?,guardians: null == guardians ? _self._guardians : guardians // ignore: cast_nullable_to_non_nullable
as List<StudentGuardian>,
  ));
}


}


/// @nodoc
mixin _$StudentGuardian {

@JsonKey(defaultValue: '') String get phoneNumber;/// The backend's relation name (`Mother`, `Father`, ...); `Other` when missing.
@JsonKey(fromJson: _parseRelation) String get relation; int? get id;
/// Create a copy of StudentGuardian
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentGuardianCopyWith<StudentGuardian> get copyWith => _$StudentGuardianCopyWithImpl<StudentGuardian>(this as StudentGuardian, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudentGuardian;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentGuardian&&(identical(other.phoneNumber, _this.phoneNumber) || other.phoneNumber == _this.phoneNumber)&&(identical(other.relation, _this.relation) || other.relation == _this.relation)&&(identical(other.id, _this.id) || other.id == _this.id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudentGuardian;
  return Object.hash(runtimeType,_this.phoneNumber,_this.relation,_this.id);
}

@override
String toString() {
  final _this = this as StudentGuardian;
  return 'StudentGuardian(phoneNumber: ${_this.phoneNumber}, relation: ${_this.relation}, id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $StudentGuardianCopyWith<$Res>  {
  factory $StudentGuardianCopyWith(StudentGuardian value, $Res Function(StudentGuardian) _then) = _$StudentGuardianCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: '') String phoneNumber,@JsonKey(fromJson: _parseRelation) String relation, int? id
});




}
/// @nodoc
class _$StudentGuardianCopyWithImpl<$Res>
    implements $StudentGuardianCopyWith<$Res> {
  _$StudentGuardianCopyWithImpl(this._self, this._then);

  final StudentGuardian _self;
  final $Res Function(StudentGuardian) _then;

/// Create a copy of StudentGuardian
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phoneNumber = null,Object? relation = null,Object? id = freezed,}) {
  return _then(StudentGuardian(
phoneNumber: null == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String,relation: null == relation ? _self.relation : relation // ignore: cast_nullable_to_non_nullable
as String,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentGuardian].
extension StudentGuardianPatterns on StudentGuardian {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentGuardian value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentGuardian() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentGuardian value)  $default,){
final _that = this;
switch (_that) {
case _StudentGuardian():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentGuardian value)?  $default,){
final _that = this;
switch (_that) {
case _StudentGuardian() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String phoneNumber, @JsonKey(fromJson: _parseRelation)  String relation,  int? id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentGuardian() when $default != null:
return $default(_that.phoneNumber,_that.relation,_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String phoneNumber, @JsonKey(fromJson: _parseRelation)  String relation,  int? id)  $default,) {final _that = this;
switch (_that) {
case _StudentGuardian():
return $default(_that.phoneNumber,_that.relation,_that.id);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: '')  String phoneNumber, @JsonKey(fromJson: _parseRelation)  String relation,  int? id)?  $default,) {final _that = this;
switch (_that) {
case _StudentGuardian() when $default != null:
return $default(_that.phoneNumber,_that.relation,_that.id);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StudentGuardian implements StudentGuardian {
  const _StudentGuardian({@JsonKey(defaultValue: '') required this.phoneNumber, @JsonKey(fromJson: _parseRelation) required this.relation, this.id});
  factory _StudentGuardian.fromJson(Map<String, dynamic> json) => _$StudentGuardianFromJson(json);

@override@JsonKey(defaultValue: '') final  String phoneNumber;
/// The backend's relation name (`Mother`, `Father`, ...); `Other` when missing.
@override@JsonKey(fromJson: _parseRelation) final  String relation;
@override final  int? id;

/// Create a copy of StudentGuardian
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentGuardianCopyWith<_StudentGuardian> get copyWith => __$StudentGuardianCopyWithImpl<_StudentGuardian>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentGuardian&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.relation, relation) || other.relation == relation)&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,phoneNumber,relation,id);
}

@override
String toString() {
    return 'StudentGuardian(phoneNumber: $phoneNumber, relation: $relation, id: $id)';
}


}

/// @nodoc
abstract mixin class _$StudentGuardianCopyWith<$Res> implements $StudentGuardianCopyWith<$Res> {
  factory _$StudentGuardianCopyWith(_StudentGuardian value, $Res Function(_StudentGuardian) _then) = __$StudentGuardianCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: '') String phoneNumber,@JsonKey(fromJson: _parseRelation) String relation, int? id
});




}
/// @nodoc
class __$StudentGuardianCopyWithImpl<$Res>
    implements _$StudentGuardianCopyWith<$Res> {
  __$StudentGuardianCopyWithImpl(this._self, this._then);

  final _StudentGuardian _self;
  final $Res Function(_StudentGuardian) _then;

/// Create a copy of StudentGuardian
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phoneNumber = null,Object? relation = null,Object? id = freezed,}) {
  return _then(_StudentGuardian(
phoneNumber: null == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String,relation: null == relation ? _self.relation : relation // ignore: cast_nullable_to_non_nullable
as String,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on

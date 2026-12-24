// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'employee.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Employee {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get fullName;@JsonKey(fromJson: nonEmptyString) String? get username;@JsonKey(fromJson: nonEmptyString) String? get email;@JsonKey(fromJson: nonEmptyString) String? get address;@JsonKey(name: 'phoneNumber', fromJson: nonEmptyString) String? get phone;/// The senior role of the employee, by its name (`Admin`, `Manager`, `User`...).
@JsonKey(fromJson: _role) Role? get role;@JsonKey(fromJson: parseBirthday) DateTime? get birthday; int? get experience;@JsonKey(fromJson: Gender.fromValue) Gender? get gender;@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? get activeStatus;@JsonKey(name: 'imagePath', fromJson: fileUrl) String? get imageUrl;/// Where the server keeps the document (a copy of the passport, a diploma); `null` without one.
@JsonKey(fromJson: nonEmptyString) String? get documentPath; int? get centerId;@JsonKey(fromJson: nonEmptyString) String? get centerName;
/// Create a copy of Employee
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EmployeeCopyWith<Employee> get copyWith => _$EmployeeCopyWithImpl<Employee>(this as Employee, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Employee;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Employee&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.birthday, _this.birthday) || other.birthday == _this.birthday)&&(identical(other.experience, _this.experience) || other.experience == _this.experience)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.activeStatus, _this.activeStatus) || other.activeStatus == _this.activeStatus)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.documentPath, _this.documentPath) || other.documentPath == _this.documentPath)&&(identical(other.centerId, _this.centerId) || other.centerId == _this.centerId)&&(identical(other.centerName, _this.centerName) || other.centerName == _this.centerName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Employee;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.username,_this.email,_this.address,_this.phone,_this.role,_this.birthday,_this.experience,_this.gender,_this.activeStatus,_this.imageUrl,_this.documentPath,_this.centerId,_this.centerName);
}

@override
String toString() {
  final _this = this as Employee;
  return 'Employee(id: ${_this.id}, fullName: ${_this.fullName}, username: ${_this.username}, email: ${_this.email}, address: ${_this.address}, phone: ${_this.phone}, role: ${_this.role}, birthday: ${_this.birthday}, experience: ${_this.experience}, gender: ${_this.gender}, activeStatus: ${_this.activeStatus}, imageUrl: ${_this.imageUrl}, documentPath: ${_this.documentPath}, centerId: ${_this.centerId}, centerName: ${_this.centerName})';
}


}

/// @nodoc
abstract mixin class $EmployeeCopyWith<$Res>  {
  factory $EmployeeCopyWith(Employee value, $Res Function(Employee) _then) = _$EmployeeCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: nonEmptyString) String? username,@JsonKey(fromJson: nonEmptyString) String? email,@JsonKey(fromJson: nonEmptyString) String? address,@JsonKey(name: 'phoneNumber', fromJson: nonEmptyString) String? phone,@JsonKey(fromJson: _role) Role? role,@JsonKey(fromJson: parseBirthday) DateTime? birthday, int? experience,@JsonKey(fromJson: Gender.fromValue) Gender? gender,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? activeStatus,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(fromJson: nonEmptyString) String? documentPath, int? centerId,@JsonKey(fromJson: nonEmptyString) String? centerName
});




}
/// @nodoc
class _$EmployeeCopyWithImpl<$Res>
    implements $EmployeeCopyWith<$Res> {
  _$EmployeeCopyWithImpl(this._self, this._then);

  final Employee _self;
  final $Res Function(Employee) _then;

/// Create a copy of Employee
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? username = freezed,Object? email = freezed,Object? address = freezed,Object? phone = freezed,Object? role = freezed,Object? birthday = freezed,Object? experience = freezed,Object? gender = freezed,Object? activeStatus = freezed,Object? imageUrl = freezed,Object? documentPath = freezed,Object? centerId = freezed,Object? centerName = freezed,}) {
  return _then(Employee(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role?,birthday: freezed == birthday ? _self.birthday : birthday // ignore: cast_nullable_to_non_nullable
as DateTime?,experience: freezed == experience ? _self.experience : experience // ignore: cast_nullable_to_non_nullable
as int?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,activeStatus: freezed == activeStatus ? _self.activeStatus : activeStatus // ignore: cast_nullable_to_non_nullable
as GroupStatus?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,documentPath: freezed == documentPath ? _self.documentPath : documentPath // ignore: cast_nullable_to_non_nullable
as String?,centerId: freezed == centerId ? _self.centerId : centerId // ignore: cast_nullable_to_non_nullable
as int?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Employee].
extension EmployeePatterns on Employee {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Employee value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Employee() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Employee value)  $default,){
final _that = this;
switch (_that) {
case _Employee():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Employee value)?  $default,){
final _that = this;
switch (_that) {
case _Employee() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? username, @JsonKey(fromJson: nonEmptyString)  String? email, @JsonKey(fromJson: nonEmptyString)  String? address, @JsonKey(name: 'phoneNumber', fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: _role)  Role? role, @JsonKey(fromJson: parseBirthday)  DateTime? birthday,  int? experience, @JsonKey(fromJson: Gender.fromValue)  Gender? gender, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? activeStatus, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: nonEmptyString)  String? documentPath,  int? centerId, @JsonKey(fromJson: nonEmptyString)  String? centerName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Employee() when $default != null:
return $default(_that.id,_that.fullName,_that.username,_that.email,_that.address,_that.phone,_that.role,_that.birthday,_that.experience,_that.gender,_that.activeStatus,_that.imageUrl,_that.documentPath,_that.centerId,_that.centerName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? username, @JsonKey(fromJson: nonEmptyString)  String? email, @JsonKey(fromJson: nonEmptyString)  String? address, @JsonKey(name: 'phoneNumber', fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: _role)  Role? role, @JsonKey(fromJson: parseBirthday)  DateTime? birthday,  int? experience, @JsonKey(fromJson: Gender.fromValue)  Gender? gender, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? activeStatus, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: nonEmptyString)  String? documentPath,  int? centerId, @JsonKey(fromJson: nonEmptyString)  String? centerName)  $default,) {final _that = this;
switch (_that) {
case _Employee():
return $default(_that.id,_that.fullName,_that.username,_that.email,_that.address,_that.phone,_that.role,_that.birthday,_that.experience,_that.gender,_that.activeStatus,_that.imageUrl,_that.documentPath,_that.centerId,_that.centerName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: nonEmptyString)  String? username, @JsonKey(fromJson: nonEmptyString)  String? email, @JsonKey(fromJson: nonEmptyString)  String? address, @JsonKey(name: 'phoneNumber', fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: _role)  Role? role, @JsonKey(fromJson: parseBirthday)  DateTime? birthday,  int? experience, @JsonKey(fromJson: Gender.fromValue)  Gender? gender, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? activeStatus, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: nonEmptyString)  String? documentPath,  int? centerId, @JsonKey(fromJson: nonEmptyString)  String? centerName)?  $default,) {final _that = this;
switch (_that) {
case _Employee() when $default != null:
return $default(_that.id,_that.fullName,_that.username,_that.email,_that.address,_that.phone,_that.role,_that.birthday,_that.experience,_that.gender,_that.activeStatus,_that.imageUrl,_that.documentPath,_that.centerId,_that.centerName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _Employee implements Employee {
  const _Employee({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.fullName, @JsonKey(fromJson: nonEmptyString) this.username, @JsonKey(fromJson: nonEmptyString) this.email, @JsonKey(fromJson: nonEmptyString) this.address, @JsonKey(name: 'phoneNumber', fromJson: nonEmptyString) this.phone, @JsonKey(fromJson: _role) this.role, @JsonKey(fromJson: parseBirthday) this.birthday, this.experience, @JsonKey(fromJson: Gender.fromValue) this.gender, @JsonKey(fromJson: GroupStatus.fromValue) this.activeStatus, @JsonKey(name: 'imagePath', fromJson: fileUrl) this.imageUrl, @JsonKey(fromJson: nonEmptyString) this.documentPath, this.centerId, @JsonKey(fromJson: nonEmptyString) this.centerName});
  factory _Employee.fromJson(Map<String, dynamic> json) => _$EmployeeFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String fullName;
@override@JsonKey(fromJson: nonEmptyString) final  String? username;
@override@JsonKey(fromJson: nonEmptyString) final  String? email;
@override@JsonKey(fromJson: nonEmptyString) final  String? address;
@override@JsonKey(name: 'phoneNumber', fromJson: nonEmptyString) final  String? phone;
/// The senior role of the employee, by its name (`Admin`, `Manager`, `User`...).
@override@JsonKey(fromJson: _role) final  Role? role;
@override@JsonKey(fromJson: parseBirthday) final  DateTime? birthday;
@override final  int? experience;
@override@JsonKey(fromJson: Gender.fromValue) final  Gender? gender;
@override@JsonKey(fromJson: GroupStatus.fromValue) final  GroupStatus? activeStatus;
@override@JsonKey(name: 'imagePath', fromJson: fileUrl) final  String? imageUrl;
/// Where the server keeps the document (a copy of the passport, a diploma); `null` without one.
@override@JsonKey(fromJson: nonEmptyString) final  String? documentPath;
@override final  int? centerId;
@override@JsonKey(fromJson: nonEmptyString) final  String? centerName;

/// Create a copy of Employee
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EmployeeCopyWith<_Employee> get copyWith => __$EmployeeCopyWithImpl<_Employee>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Employee&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.username, username) || other.username == username)&&(identical(other.email, email) || other.email == email)&&(identical(other.address, address) || other.address == address)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.role, role) || other.role == role)&&(identical(other.birthday, birthday) || other.birthday == birthday)&&(identical(other.experience, experience) || other.experience == experience)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.activeStatus, activeStatus) || other.activeStatus == activeStatus)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.documentPath, documentPath) || other.documentPath == documentPath)&&(identical(other.centerId, centerId) || other.centerId == centerId)&&(identical(other.centerName, centerName) || other.centerName == centerName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,username,email,address,phone,role,birthday,experience,gender,activeStatus,imageUrl,documentPath,centerId,centerName);
}

@override
String toString() {
    return 'Employee(id: $id, fullName: $fullName, username: $username, email: $email, address: $address, phone: $phone, role: $role, birthday: $birthday, experience: $experience, gender: $gender, activeStatus: $activeStatus, imageUrl: $imageUrl, documentPath: $documentPath, centerId: $centerId, centerName: $centerName)';
}


}

/// @nodoc
abstract mixin class _$EmployeeCopyWith<$Res> implements $EmployeeCopyWith<$Res> {
  factory _$EmployeeCopyWith(_Employee value, $Res Function(_Employee) _then) = __$EmployeeCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: nonEmptyString) String? username,@JsonKey(fromJson: nonEmptyString) String? email,@JsonKey(fromJson: nonEmptyString) String? address,@JsonKey(name: 'phoneNumber', fromJson: nonEmptyString) String? phone,@JsonKey(fromJson: _role) Role? role,@JsonKey(fromJson: parseBirthday) DateTime? birthday, int? experience,@JsonKey(fromJson: Gender.fromValue) Gender? gender,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? activeStatus,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(fromJson: nonEmptyString) String? documentPath, int? centerId,@JsonKey(fromJson: nonEmptyString) String? centerName
});




}
/// @nodoc
class __$EmployeeCopyWithImpl<$Res>
    implements _$EmployeeCopyWith<$Res> {
  __$EmployeeCopyWithImpl(this._self, this._then);

  final _Employee _self;
  final $Res Function(_Employee) _then;

/// Create a copy of Employee
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? username = freezed,Object? email = freezed,Object? address = freezed,Object? phone = freezed,Object? role = freezed,Object? birthday = freezed,Object? experience = freezed,Object? gender = freezed,Object? activeStatus = freezed,Object? imageUrl = freezed,Object? documentPath = freezed,Object? centerId = freezed,Object? centerName = freezed,}) {
  return _then(_Employee(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role?,birthday: freezed == birthday ? _self.birthday : birthday // ignore: cast_nullable_to_non_nullable
as DateTime?,experience: freezed == experience ? _self.experience : experience // ignore: cast_nullable_to_non_nullable
as int?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,activeStatus: freezed == activeStatus ? _self.activeStatus : activeStatus // ignore: cast_nullable_to_non_nullable
as GroupStatus?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,documentPath: freezed == documentPath ? _self.documentPath : documentPath // ignore: cast_nullable_to_non_nullable
as String?,centerId: freezed == centerId ? _self.centerId : centerId // ignore: cast_nullable_to_non_nullable
as int?,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

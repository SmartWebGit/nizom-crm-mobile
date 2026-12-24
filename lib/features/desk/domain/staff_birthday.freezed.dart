// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'staff_birthday.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StaffBirthday {

@JsonKey(defaultValue: 0) int get userId;@JsonKey(defaultValue: '') String get fullName;@JsonKey(fromJson: parseBirthday) DateTime? get dateOfBirth;@JsonKey(fromJson: _readRole) Role? get role;@JsonKey(fromJson: nonEmptyString) String? get phoneNumber;@JsonKey(name: 'image', fromJson: fileUrl) String? get imageUrl;
/// Create a copy of StaffBirthday
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffBirthdayCopyWith<StaffBirthday> get copyWith => _$StaffBirthdayCopyWithImpl<StaffBirthday>(this as StaffBirthday, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StaffBirthday;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffBirthday&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.dateOfBirth, _this.dateOfBirth) || other.dateOfBirth == _this.dateOfBirth)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.phoneNumber, _this.phoneNumber) || other.phoneNumber == _this.phoneNumber)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StaffBirthday;
  return Object.hash(runtimeType,_this.userId,_this.fullName,_this.dateOfBirth,_this.role,_this.phoneNumber,_this.imageUrl);
}

@override
String toString() {
  final _this = this as StaffBirthday;
  return 'StaffBirthday(userId: ${_this.userId}, fullName: ${_this.fullName}, dateOfBirth: ${_this.dateOfBirth}, role: ${_this.role}, phoneNumber: ${_this.phoneNumber}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $StaffBirthdayCopyWith<$Res>  {
  factory $StaffBirthdayCopyWith(StaffBirthday value, $Res Function(StaffBirthday) _then) = _$StaffBirthdayCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int userId,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: parseBirthday) DateTime? dateOfBirth,@JsonKey(fromJson: _readRole) Role? role,@JsonKey(fromJson: nonEmptyString) String? phoneNumber,@JsonKey(name: 'image', fromJson: fileUrl) String? imageUrl
});




}
/// @nodoc
class _$StaffBirthdayCopyWithImpl<$Res>
    implements $StaffBirthdayCopyWith<$Res> {
  _$StaffBirthdayCopyWithImpl(this._self, this._then);

  final StaffBirthday _self;
  final $Res Function(StaffBirthday) _then;

/// Create a copy of StaffBirthday
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? fullName = null,Object? dateOfBirth = freezed,Object? role = freezed,Object? phoneNumber = freezed,Object? imageUrl = freezed,}) {
  return _then(StaffBirthday(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role?,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StaffBirthday].
extension StaffBirthdayPatterns on StaffBirthday {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StaffBirthday value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StaffBirthday() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StaffBirthday value)  $default,){
final _that = this;
switch (_that) {
case _StaffBirthday():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StaffBirthday value)?  $default,){
final _that = this;
switch (_that) {
case _StaffBirthday() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int userId, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: parseBirthday)  DateTime? dateOfBirth, @JsonKey(fromJson: _readRole)  Role? role, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(name: 'image', fromJson: fileUrl)  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StaffBirthday() when $default != null:
return $default(_that.userId,_that.fullName,_that.dateOfBirth,_that.role,_that.phoneNumber,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int userId, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: parseBirthday)  DateTime? dateOfBirth, @JsonKey(fromJson: _readRole)  Role? role, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(name: 'image', fromJson: fileUrl)  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _StaffBirthday():
return $default(_that.userId,_that.fullName,_that.dateOfBirth,_that.role,_that.phoneNumber,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int userId, @JsonKey(defaultValue: '')  String fullName, @JsonKey(fromJson: parseBirthday)  DateTime? dateOfBirth, @JsonKey(fromJson: _readRole)  Role? role, @JsonKey(fromJson: nonEmptyString)  String? phoneNumber, @JsonKey(name: 'image', fromJson: fileUrl)  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _StaffBirthday() when $default != null:
return $default(_that.userId,_that.fullName,_that.dateOfBirth,_that.role,_that.phoneNumber,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StaffBirthday extends StaffBirthday {
  const _StaffBirthday({@JsonKey(defaultValue: 0) required this.userId, @JsonKey(defaultValue: '') required this.fullName, @JsonKey(fromJson: parseBirthday) this.dateOfBirth, @JsonKey(fromJson: _readRole) this.role, @JsonKey(fromJson: nonEmptyString) this.phoneNumber, @JsonKey(name: 'image', fromJson: fileUrl) this.imageUrl}): super._();
  factory _StaffBirthday.fromJson(Map<String, dynamic> json) => _$StaffBirthdayFromJson(json);

@override@JsonKey(defaultValue: 0) final  int userId;
@override@JsonKey(defaultValue: '') final  String fullName;
@override@JsonKey(fromJson: parseBirthday) final  DateTime? dateOfBirth;
@override@JsonKey(fromJson: _readRole) final  Role? role;
@override@JsonKey(fromJson: nonEmptyString) final  String? phoneNumber;
@override@JsonKey(name: 'image', fromJson: fileUrl) final  String? imageUrl;

/// Create a copy of StaffBirthday
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StaffBirthdayCopyWith<_StaffBirthday> get copyWith => __$StaffBirthdayCopyWithImpl<_StaffBirthday>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StaffBirthday&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.dateOfBirth, dateOfBirth) || other.dateOfBirth == dateOfBirth)&&(identical(other.role, role) || other.role == role)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,fullName,dateOfBirth,role,phoneNumber,imageUrl);
}

@override
String toString() {
    return 'StaffBirthday(userId: $userId, fullName: $fullName, dateOfBirth: $dateOfBirth, role: $role, phoneNumber: $phoneNumber, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$StaffBirthdayCopyWith<$Res> implements $StaffBirthdayCopyWith<$Res> {
  factory _$StaffBirthdayCopyWith(_StaffBirthday value, $Res Function(_StaffBirthday) _then) = __$StaffBirthdayCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int userId,@JsonKey(defaultValue: '') String fullName,@JsonKey(fromJson: parseBirthday) DateTime? dateOfBirth,@JsonKey(fromJson: _readRole) Role? role,@JsonKey(fromJson: nonEmptyString) String? phoneNumber,@JsonKey(name: 'image', fromJson: fileUrl) String? imageUrl
});




}
/// @nodoc
class __$StaffBirthdayCopyWithImpl<$Res>
    implements _$StaffBirthdayCopyWith<$Res> {
  __$StaffBirthdayCopyWithImpl(this._self, this._then);

  final _StaffBirthday _self;
  final $Res Function(_StaffBirthday) _then;

/// Create a copy of StaffBirthday
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? fullName = null,Object? dateOfBirth = freezed,Object? role = freezed,Object? phoneNumber = freezed,Object? imageUrl = freezed,}) {
  return _then(_StaffBirthday(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role?,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mentor_notification.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MentorNotification {

@JsonKey(defaultValue: 0) int get id;@JsonKey(fromJson: MentorNotificationType.parse) MentorNotificationType get type;@JsonKey(fromJson: trimmedString) String get title;@JsonKey(fromJson: trimmedString) String get message;@JsonKey(defaultValue: false) bool get isRead;@JsonKey(fromJson: nonEmptyString) String? get centerName; int? get targetGroupId;/// Dushanbe wall clock.
@JsonKey(fromJson: parseDate) DateTime? get createdAt;
/// Create a copy of MentorNotification
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentorNotificationCopyWith<MentorNotification> get copyWith => _$MentorNotificationCopyWithImpl<MentorNotification>(this as MentorNotification, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MentorNotification;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentorNotification&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.isRead, _this.isRead) || other.isRead == _this.isRead)&&(identical(other.centerName, _this.centerName) || other.centerName == _this.centerName)&&(identical(other.targetGroupId, _this.targetGroupId) || other.targetGroupId == _this.targetGroupId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentorNotification;
  return Object.hash(runtimeType,_this.id,_this.type,_this.title,_this.message,_this.isRead,_this.centerName,_this.targetGroupId,_this.createdAt);
}

@override
String toString() {
  final _this = this as MentorNotification;
  return 'MentorNotification(id: ${_this.id}, type: ${_this.type}, title: ${_this.title}, message: ${_this.message}, isRead: ${_this.isRead}, centerName: ${_this.centerName}, targetGroupId: ${_this.targetGroupId}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $MentorNotificationCopyWith<$Res>  {
  factory $MentorNotificationCopyWith(MentorNotification value, $Res Function(MentorNotification) _then) = _$MentorNotificationCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(fromJson: MentorNotificationType.parse) MentorNotificationType type,@JsonKey(fromJson: trimmedString) String title,@JsonKey(fromJson: trimmedString) String message,@JsonKey(defaultValue: false) bool isRead,@JsonKey(fromJson: nonEmptyString) String? centerName, int? targetGroupId,@JsonKey(fromJson: parseDate) DateTime? createdAt
});




}
/// @nodoc
class _$MentorNotificationCopyWithImpl<$Res>
    implements $MentorNotificationCopyWith<$Res> {
  _$MentorNotificationCopyWithImpl(this._self, this._then);

  final MentorNotification _self;
  final $Res Function(MentorNotification) _then;

/// Create a copy of MentorNotification
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? title = null,Object? message = null,Object? isRead = null,Object? centerName = freezed,Object? targetGroupId = freezed,Object? createdAt = freezed,}) {
  return _then(MentorNotification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as MentorNotificationType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,targetGroupId: freezed == targetGroupId ? _self.targetGroupId : targetGroupId // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [MentorNotification].
extension MentorNotificationPatterns on MentorNotification {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentorNotification value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentorNotification() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentorNotification value)  $default,){
final _that = this;
switch (_that) {
case _MentorNotification():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentorNotification value)?  $default,){
final _that = this;
switch (_that) {
case _MentorNotification() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: MentorNotificationType.parse)  MentorNotificationType type, @JsonKey(fromJson: trimmedString)  String title, @JsonKey(fromJson: trimmedString)  String message, @JsonKey(defaultValue: false)  bool isRead, @JsonKey(fromJson: nonEmptyString)  String? centerName,  int? targetGroupId, @JsonKey(fromJson: parseDate)  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentorNotification() when $default != null:
return $default(_that.id,_that.type,_that.title,_that.message,_that.isRead,_that.centerName,_that.targetGroupId,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: MentorNotificationType.parse)  MentorNotificationType type, @JsonKey(fromJson: trimmedString)  String title, @JsonKey(fromJson: trimmedString)  String message, @JsonKey(defaultValue: false)  bool isRead, @JsonKey(fromJson: nonEmptyString)  String? centerName,  int? targetGroupId, @JsonKey(fromJson: parseDate)  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _MentorNotification():
return $default(_that.id,_that.type,_that.title,_that.message,_that.isRead,_that.centerName,_that.targetGroupId,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: MentorNotificationType.parse)  MentorNotificationType type, @JsonKey(fromJson: trimmedString)  String title, @JsonKey(fromJson: trimmedString)  String message, @JsonKey(defaultValue: false)  bool isRead, @JsonKey(fromJson: nonEmptyString)  String? centerName,  int? targetGroupId, @JsonKey(fromJson: parseDate)  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _MentorNotification() when $default != null:
return $default(_that.id,_that.type,_that.title,_that.message,_that.isRead,_that.centerName,_that.targetGroupId,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MentorNotification extends MentorNotification {
  const _MentorNotification({@JsonKey(defaultValue: 0) required this.id, @JsonKey(fromJson: MentorNotificationType.parse) required this.type, @JsonKey(fromJson: trimmedString) required this.title, @JsonKey(fromJson: trimmedString) required this.message, @JsonKey(defaultValue: false) required this.isRead, @JsonKey(fromJson: nonEmptyString) this.centerName, this.targetGroupId, @JsonKey(fromJson: parseDate) this.createdAt}): super._();
  factory _MentorNotification.fromJson(Map<String, dynamic> json) => _$MentorNotificationFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(fromJson: MentorNotificationType.parse) final  MentorNotificationType type;
@override@JsonKey(fromJson: trimmedString) final  String title;
@override@JsonKey(fromJson: trimmedString) final  String message;
@override@JsonKey(defaultValue: false) final  bool isRead;
@override@JsonKey(fromJson: nonEmptyString) final  String? centerName;
@override final  int? targetGroupId;
/// Dushanbe wall clock.
@override@JsonKey(fromJson: parseDate) final  DateTime? createdAt;

/// Create a copy of MentorNotification
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentorNotificationCopyWith<_MentorNotification> get copyWith => __$MentorNotificationCopyWithImpl<_MentorNotification>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentorNotification&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.message, message) || other.message == message)&&(identical(other.isRead, isRead) || other.isRead == isRead)&&(identical(other.centerName, centerName) || other.centerName == centerName)&&(identical(other.targetGroupId, targetGroupId) || other.targetGroupId == targetGroupId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,title,message,isRead,centerName,targetGroupId,createdAt);
}

@override
String toString() {
    return 'MentorNotification(id: $id, type: $type, title: $title, message: $message, isRead: $isRead, centerName: $centerName, targetGroupId: $targetGroupId, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$MentorNotificationCopyWith<$Res> implements $MentorNotificationCopyWith<$Res> {
  factory _$MentorNotificationCopyWith(_MentorNotification value, $Res Function(_MentorNotification) _then) = __$MentorNotificationCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(fromJson: MentorNotificationType.parse) MentorNotificationType type,@JsonKey(fromJson: trimmedString) String title,@JsonKey(fromJson: trimmedString) String message,@JsonKey(defaultValue: false) bool isRead,@JsonKey(fromJson: nonEmptyString) String? centerName, int? targetGroupId,@JsonKey(fromJson: parseDate) DateTime? createdAt
});




}
/// @nodoc
class __$MentorNotificationCopyWithImpl<$Res>
    implements _$MentorNotificationCopyWith<$Res> {
  __$MentorNotificationCopyWithImpl(this._self, this._then);

  final _MentorNotification _self;
  final $Res Function(_MentorNotification) _then;

/// Create a copy of MentorNotification
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? title = null,Object? message = null,Object? isRead = null,Object? centerName = freezed,Object? targetGroupId = freezed,Object? createdAt = freezed,}) {
  return _then(_MentorNotification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as MentorNotificationType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,targetGroupId: freezed == targetGroupId ? _self.targetGroupId : targetGroupId // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

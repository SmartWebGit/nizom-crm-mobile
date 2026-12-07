// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_notification.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationLink {

 String? get entityType; int? get entityId; Map<String, String> get extra;
/// Create a copy of NotificationLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationLinkCopyWith<NotificationLink> get copyWith => _$NotificationLinkCopyWithImpl<NotificationLink>(this as NotificationLink, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotificationLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationLink&&(identical(other.entityType, _this.entityType) || other.entityType == _this.entityType)&&(identical(other.entityId, _this.entityId) || other.entityId == _this.entityId)&&const DeepCollectionEquality().equals(other.extra, _this.extra));
}


@override
int get hashCode {
  final _this = this as NotificationLink;
  return Object.hash(runtimeType,_this.entityType,_this.entityId,const DeepCollectionEquality().hash(_this.extra));
}

@override
String toString() {
  final _this = this as NotificationLink;
  return 'NotificationLink(entityType: ${_this.entityType}, entityId: ${_this.entityId}, extra: ${_this.extra})';
}


}

/// @nodoc
abstract mixin class $NotificationLinkCopyWith<$Res>  {
  factory $NotificationLinkCopyWith(NotificationLink value, $Res Function(NotificationLink) _then) = _$NotificationLinkCopyWithImpl;
@useResult
$Res call({
 String? entityType, int? entityId, Map<String, String> extra
});




}
/// @nodoc
class _$NotificationLinkCopyWithImpl<$Res>
    implements $NotificationLinkCopyWith<$Res> {
  _$NotificationLinkCopyWithImpl(this._self, this._then);

  final NotificationLink _self;
  final $Res Function(NotificationLink) _then;

/// Create a copy of NotificationLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entityType = freezed,Object? entityId = freezed,Object? extra = null,}) {
  return _then(NotificationLink(
entityType: freezed == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as String?,entityId: freezed == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as int?,extra: null == extra ? _self.extra : extra // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationLink].
extension NotificationLinkPatterns on NotificationLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationLink() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationLink value)  $default,){
final _that = this;
switch (_that) {
case _NotificationLink():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationLink value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationLink() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? entityType,  int? entityId,  Map<String, String> extra)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationLink() when $default != null:
return $default(_that.entityType,_that.entityId,_that.extra);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? entityType,  int? entityId,  Map<String, String> extra)  $default,) {final _that = this;
switch (_that) {
case _NotificationLink():
return $default(_that.entityType,_that.entityId,_that.extra);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? entityType,  int? entityId,  Map<String, String> extra)?  $default,) {final _that = this;
switch (_that) {
case _NotificationLink() when $default != null:
return $default(_that.entityType,_that.entityId,_that.extra);case _:
  return null;

}
}

}

/// @nodoc


class _NotificationLink extends NotificationLink {
  const _NotificationLink({this.entityType, this.entityId,  Map<String, String> extra = const <String, String>{}}): _extra = extra,super._();
  

@override final  String? entityType;
@override final  int? entityId;
 final  Map<String, String> _extra;
@override@JsonKey() Map<String, String> get extra {
  if (_extra is EqualUnmodifiableMapView) return _extra;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_extra);
}


/// Create a copy of NotificationLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationLinkCopyWith<_NotificationLink> get copyWith => __$NotificationLinkCopyWithImpl<_NotificationLink>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationLink&&(identical(other.entityType, entityType) || other.entityType == entityType)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&const DeepCollectionEquality().equals(other.extra, _extra));
}


@override
int get hashCode {
    return Object.hash(runtimeType,entityType,entityId,const DeepCollectionEquality().hash(_extra));
}

@override
String toString() {
    return 'NotificationLink(entityType: $entityType, entityId: $entityId, extra: $extra)';
}


}

/// @nodoc
abstract mixin class _$NotificationLinkCopyWith<$Res> implements $NotificationLinkCopyWith<$Res> {
  factory _$NotificationLinkCopyWith(_NotificationLink value, $Res Function(_NotificationLink) _then) = __$NotificationLinkCopyWithImpl;
@override @useResult
$Res call({
 String? entityType, int? entityId, Map<String, String> extra
});




}
/// @nodoc
class __$NotificationLinkCopyWithImpl<$Res>
    implements _$NotificationLinkCopyWith<$Res> {
  __$NotificationLinkCopyWithImpl(this._self, this._then);

  final _NotificationLink _self;
  final $Res Function(_NotificationLink) _then;

/// Create a copy of NotificationLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entityType = freezed,Object? entityId = freezed,Object? extra = null,}) {
  return _then(_NotificationLink(
entityType: freezed == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as String?,entityId: freezed == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as int?,extra: null == extra ? _self._extra : extra // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}


/// @nodoc
mixin _$AppNotification {

@JsonKey(defaultValue: 0) int get id;@JsonKey(fromJson: trimmedString) String get type;@JsonKey(fromJson: NotificationCategory.parse) NotificationCategory get category;@JsonKey(name: 'priority', fromJson: _isHigh) bool get isHigh;@JsonKey(fromJson: trimmedString) String get title;@JsonKey(fromJson: trimmedString) String get body;@JsonKey(name: 'data', fromJson: NotificationLink.fromJson) NotificationLink? get link;@JsonKey(defaultValue: false) bool get isRead;@JsonKey(fromJson: nonEmptyString) String? get centerName;/// Dushanbe wall clock.
@JsonKey(fromJson: parseDate) DateTime? get createdAt;
/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppNotificationCopyWith<AppNotification> get copyWith => _$AppNotificationCopyWithImpl<AppNotification>(this as AppNotification, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppNotification;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppNotification&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.isHigh, _this.isHigh) || other.isHigh == _this.isHigh)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.link, _this.link) || other.link == _this.link)&&(identical(other.isRead, _this.isRead) || other.isRead == _this.isRead)&&(identical(other.centerName, _this.centerName) || other.centerName == _this.centerName)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppNotification;
  return Object.hash(runtimeType,_this.id,_this.type,_this.category,_this.isHigh,_this.title,_this.body,_this.link,_this.isRead,_this.centerName,_this.createdAt);
}

@override
String toString() {
  final _this = this as AppNotification;
  return 'AppNotification(id: ${_this.id}, type: ${_this.type}, category: ${_this.category}, isHigh: ${_this.isHigh}, title: ${_this.title}, body: ${_this.body}, link: ${_this.link}, isRead: ${_this.isRead}, centerName: ${_this.centerName}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $AppNotificationCopyWith<$Res>  {
  factory $AppNotificationCopyWith(AppNotification value, $Res Function(AppNotification) _then) = _$AppNotificationCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(fromJson: trimmedString) String type,@JsonKey(fromJson: NotificationCategory.parse) NotificationCategory category,@JsonKey(name: 'priority', fromJson: _isHigh) bool isHigh,@JsonKey(fromJson: trimmedString) String title,@JsonKey(fromJson: trimmedString) String body,@JsonKey(name: 'data', fromJson: NotificationLink.fromJson) NotificationLink? link,@JsonKey(defaultValue: false) bool isRead,@JsonKey(fromJson: nonEmptyString) String? centerName,@JsonKey(fromJson: parseDate) DateTime? createdAt
});


$NotificationLinkCopyWith<$Res>? get link;

}
/// @nodoc
class _$AppNotificationCopyWithImpl<$Res>
    implements $AppNotificationCopyWith<$Res> {
  _$AppNotificationCopyWithImpl(this._self, this._then);

  final AppNotification _self;
  final $Res Function(AppNotification) _then;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? category = null,Object? isHigh = null,Object? title = null,Object? body = null,Object? link = freezed,Object? isRead = null,Object? centerName = freezed,Object? createdAt = freezed,}) {
  return _then(AppNotification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NotificationCategory,isHigh: null == isHigh ? _self.isHigh : isHigh // ignore: cast_nullable_to_non_nullable
as bool,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as NotificationLink?,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationLinkCopyWith<$Res>? get link {
    if (_self.link == null) {
    return null;
  }

  return $NotificationLinkCopyWith<$Res>(_self.link!, (value) {
    return _then(_self.copyWith(link: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppNotification].
extension AppNotificationPatterns on AppNotification {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppNotification value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppNotification value)  $default,){
final _that = this;
switch (_that) {
case _AppNotification():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppNotification value)?  $default,){
final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: trimmedString)  String type, @JsonKey(fromJson: NotificationCategory.parse)  NotificationCategory category, @JsonKey(name: 'priority', fromJson: _isHigh)  bool isHigh, @JsonKey(fromJson: trimmedString)  String title, @JsonKey(fromJson: trimmedString)  String body, @JsonKey(name: 'data', fromJson: NotificationLink.fromJson)  NotificationLink? link, @JsonKey(defaultValue: false)  bool isRead, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: parseDate)  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
return $default(_that.id,_that.type,_that.category,_that.isHigh,_that.title,_that.body,_that.link,_that.isRead,_that.centerName,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: trimmedString)  String type, @JsonKey(fromJson: NotificationCategory.parse)  NotificationCategory category, @JsonKey(name: 'priority', fromJson: _isHigh)  bool isHigh, @JsonKey(fromJson: trimmedString)  String title, @JsonKey(fromJson: trimmedString)  String body, @JsonKey(name: 'data', fromJson: NotificationLink.fromJson)  NotificationLink? link, @JsonKey(defaultValue: false)  bool isRead, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: parseDate)  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _AppNotification():
return $default(_that.id,_that.type,_that.category,_that.isHigh,_that.title,_that.body,_that.link,_that.isRead,_that.centerName,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: trimmedString)  String type, @JsonKey(fromJson: NotificationCategory.parse)  NotificationCategory category, @JsonKey(name: 'priority', fromJson: _isHigh)  bool isHigh, @JsonKey(fromJson: trimmedString)  String title, @JsonKey(fromJson: trimmedString)  String body, @JsonKey(name: 'data', fromJson: NotificationLink.fromJson)  NotificationLink? link, @JsonKey(defaultValue: false)  bool isRead, @JsonKey(fromJson: nonEmptyString)  String? centerName, @JsonKey(fromJson: parseDate)  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
return $default(_that.id,_that.type,_that.category,_that.isHigh,_that.title,_that.body,_that.link,_that.isRead,_that.centerName,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _AppNotification extends AppNotification {
  const _AppNotification({@JsonKey(defaultValue: 0) required this.id, @JsonKey(fromJson: trimmedString) required this.type, @JsonKey(fromJson: NotificationCategory.parse) required this.category, @JsonKey(name: 'priority', fromJson: _isHigh) required this.isHigh, @JsonKey(fromJson: trimmedString) required this.title, @JsonKey(fromJson: trimmedString) required this.body, @JsonKey(name: 'data', fromJson: NotificationLink.fromJson) this.link, @JsonKey(defaultValue: false) required this.isRead, @JsonKey(fromJson: nonEmptyString) this.centerName, @JsonKey(fromJson: parseDate) this.createdAt}): super._();
  factory _AppNotification.fromJson(Map<String, dynamic> json) => _$AppNotificationFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(fromJson: trimmedString) final  String type;
@override@JsonKey(fromJson: NotificationCategory.parse) final  NotificationCategory category;
@override@JsonKey(name: 'priority', fromJson: _isHigh) final  bool isHigh;
@override@JsonKey(fromJson: trimmedString) final  String title;
@override@JsonKey(fromJson: trimmedString) final  String body;
@override@JsonKey(name: 'data', fromJson: NotificationLink.fromJson) final  NotificationLink? link;
@override@JsonKey(defaultValue: false) final  bool isRead;
@override@JsonKey(fromJson: nonEmptyString) final  String? centerName;
/// Dushanbe wall clock.
@override@JsonKey(fromJson: parseDate) final  DateTime? createdAt;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppNotificationCopyWith<_AppNotification> get copyWith => __$AppNotificationCopyWithImpl<_AppNotification>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppNotification&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.category, category) || other.category == category)&&(identical(other.isHigh, isHigh) || other.isHigh == isHigh)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.link, link) || other.link == link)&&(identical(other.isRead, isRead) || other.isRead == isRead)&&(identical(other.centerName, centerName) || other.centerName == centerName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,category,isHigh,title,body,link,isRead,centerName,createdAt);
}

@override
String toString() {
    return 'AppNotification(id: $id, type: $type, category: $category, isHigh: $isHigh, title: $title, body: $body, link: $link, isRead: $isRead, centerName: $centerName, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AppNotificationCopyWith<$Res> implements $AppNotificationCopyWith<$Res> {
  factory _$AppNotificationCopyWith(_AppNotification value, $Res Function(_AppNotification) _then) = __$AppNotificationCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(fromJson: trimmedString) String type,@JsonKey(fromJson: NotificationCategory.parse) NotificationCategory category,@JsonKey(name: 'priority', fromJson: _isHigh) bool isHigh,@JsonKey(fromJson: trimmedString) String title,@JsonKey(fromJson: trimmedString) String body,@JsonKey(name: 'data', fromJson: NotificationLink.fromJson) NotificationLink? link,@JsonKey(defaultValue: false) bool isRead,@JsonKey(fromJson: nonEmptyString) String? centerName,@JsonKey(fromJson: parseDate) DateTime? createdAt
});


@override $NotificationLinkCopyWith<$Res>? get link;

}
/// @nodoc
class __$AppNotificationCopyWithImpl<$Res>
    implements _$AppNotificationCopyWith<$Res> {
  __$AppNotificationCopyWithImpl(this._self, this._then);

  final _AppNotification _self;
  final $Res Function(_AppNotification) _then;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? category = null,Object? isHigh = null,Object? title = null,Object? body = null,Object? link = freezed,Object? isRead = null,Object? centerName = freezed,Object? createdAt = freezed,}) {
  return _then(_AppNotification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NotificationCategory,isHigh: null == isHigh ? _self.isHigh : isHigh // ignore: cast_nullable_to_non_nullable
as bool,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as NotificationLink?,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,centerName: freezed == centerName ? _self.centerName : centerName // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationLinkCopyWith<$Res>? get link {
    if (_self.link == null) {
    return null;
  }

  return $NotificationLinkCopyWith<$Res>(_self.link!, (value) {
    return _then(_self.copyWith(link: value));
  });
}
}

// dart format on

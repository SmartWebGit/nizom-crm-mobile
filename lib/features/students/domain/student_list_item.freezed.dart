// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_list_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudentListItem {

/// `Student.Id`; never shown.
@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get fullName;@JsonKey(name: 'imagePath', fromJson: fileUrl) String? get imageUrl;@JsonKey(fromJson: nonEmptyString) String? get phone;/// What the wallet holds; `null` for a mentor and for a student without a wallet.
@JsonKey(fromJson: looseNum) num? get walletBalance;/// Current course groups and cluster cohorts, in the server's order.
@JsonKey(defaultValue: <StudentGroupLink>[]) List<StudentGroupLink> get groups;
/// Create a copy of StudentListItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentListItemCopyWith<StudentListItem> get copyWith => _$StudentListItemCopyWithImpl<StudentListItem>(this as StudentListItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudentListItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentListItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.walletBalance, _this.walletBalance) || other.walletBalance == _this.walletBalance)&&const DeepCollectionEquality().equals(other.groups, _this.groups));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudentListItem;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.imageUrl,_this.phone,_this.walletBalance,const DeepCollectionEquality().hash(_this.groups));
}

@override
String toString() {
  final _this = this as StudentListItem;
  return 'StudentListItem(id: ${_this.id}, fullName: ${_this.fullName}, imageUrl: ${_this.imageUrl}, phone: ${_this.phone}, walletBalance: ${_this.walletBalance}, groups: ${_this.groups})';
}


}

/// @nodoc
abstract mixin class $StudentListItemCopyWith<$Res>  {
  factory $StudentListItemCopyWith(StudentListItem value, $Res Function(StudentListItem) _then) = _$StudentListItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(fromJson: nonEmptyString) String? phone,@JsonKey(fromJson: looseNum) num? walletBalance,@JsonKey(defaultValue: <StudentGroupLink>[]) List<StudentGroupLink> groups
});




}
/// @nodoc
class _$StudentListItemCopyWithImpl<$Res>
    implements $StudentListItemCopyWith<$Res> {
  _$StudentListItemCopyWithImpl(this._self, this._then);

  final StudentListItem _self;
  final $Res Function(StudentListItem) _then;

/// Create a copy of StudentListItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? imageUrl = freezed,Object? phone = freezed,Object? walletBalance = freezed,Object? groups = null,}) {
  return _then(StudentListItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,walletBalance: freezed == walletBalance ? _self.walletBalance : walletBalance // ignore: cast_nullable_to_non_nullable
as num?,groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<StudentGroupLink>,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentListItem].
extension StudentListItemPatterns on StudentListItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentListItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentListItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentListItem value)  $default,){
final _that = this;
switch (_that) {
case _StudentListItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentListItem value)?  $default,){
final _that = this;
switch (_that) {
case _StudentListItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: looseNum)  num? walletBalance, @JsonKey(defaultValue: <StudentGroupLink>[])  List<StudentGroupLink> groups)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentListItem() when $default != null:
return $default(_that.id,_that.fullName,_that.imageUrl,_that.phone,_that.walletBalance,_that.groups);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: looseNum)  num? walletBalance, @JsonKey(defaultValue: <StudentGroupLink>[])  List<StudentGroupLink> groups)  $default,) {final _that = this;
switch (_that) {
case _StudentListItem():
return $default(_that.id,_that.fullName,_that.imageUrl,_that.phone,_that.walletBalance,_that.groups);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: nonEmptyString)  String? phone, @JsonKey(fromJson: looseNum)  num? walletBalance, @JsonKey(defaultValue: <StudentGroupLink>[])  List<StudentGroupLink> groups)?  $default,) {final _that = this;
switch (_that) {
case _StudentListItem() when $default != null:
return $default(_that.id,_that.fullName,_that.imageUrl,_that.phone,_that.walletBalance,_that.groups);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StudentListItem extends StudentListItem {
  const _StudentListItem({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl) this.imageUrl, @JsonKey(fromJson: nonEmptyString) this.phone, @JsonKey(fromJson: looseNum) this.walletBalance, @JsonKey(defaultValue: <StudentGroupLink>[]) required  List<StudentGroupLink> groups}): _groups = groups,super._();
  factory _StudentListItem.fromJson(Map<String, dynamic> json) => _$StudentListItemFromJson(json);

/// `Student.Id`; never shown.
@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String fullName;
@override@JsonKey(name: 'imagePath', fromJson: fileUrl) final  String? imageUrl;
@override@JsonKey(fromJson: nonEmptyString) final  String? phone;
/// What the wallet holds; `null` for a mentor and for a student without a wallet.
@override@JsonKey(fromJson: looseNum) final  num? walletBalance;
/// Current course groups and cluster cohorts, in the server's order.
 final  List<StudentGroupLink> _groups;
/// Current course groups and cluster cohorts, in the server's order.
@override@JsonKey(defaultValue: <StudentGroupLink>[]) List<StudentGroupLink> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}


/// Create a copy of StudentListItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentListItemCopyWith<_StudentListItem> get copyWith => __$StudentListItemCopyWithImpl<_StudentListItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentListItem&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.walletBalance, walletBalance) || other.walletBalance == walletBalance)&&const DeepCollectionEquality().equals(other.groups, _groups));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,imageUrl,phone,walletBalance,const DeepCollectionEquality().hash(_groups));
}

@override
String toString() {
    return 'StudentListItem(id: $id, fullName: $fullName, imageUrl: $imageUrl, phone: $phone, walletBalance: $walletBalance, groups: $groups)';
}


}

/// @nodoc
abstract mixin class _$StudentListItemCopyWith<$Res> implements $StudentListItemCopyWith<$Res> {
  factory _$StudentListItemCopyWith(_StudentListItem value, $Res Function(_StudentListItem) _then) = __$StudentListItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String fullName,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(fromJson: nonEmptyString) String? phone,@JsonKey(fromJson: looseNum) num? walletBalance,@JsonKey(defaultValue: <StudentGroupLink>[]) List<StudentGroupLink> groups
});




}
/// @nodoc
class __$StudentListItemCopyWithImpl<$Res>
    implements _$StudentListItemCopyWith<$Res> {
  __$StudentListItemCopyWithImpl(this._self, this._then);

  final _StudentListItem _self;
  final $Res Function(_StudentListItem) _then;

/// Create a copy of StudentListItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? imageUrl = freezed,Object? phone = freezed,Object? walletBalance = freezed,Object? groups = null,}) {
  return _then(_StudentListItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,walletBalance: freezed == walletBalance ? _self.walletBalance : walletBalance // ignore: cast_nullable_to_non_nullable
as num?,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<StudentGroupLink>,
  ));
}


}


/// @nodoc
mixin _$StudentGroupLink {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get name;@JsonKey(name: 'type', fromJson: _isCluster) bool get isCluster;
/// Create a copy of StudentGroupLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentGroupLinkCopyWith<StudentGroupLink> get copyWith => _$StudentGroupLinkCopyWithImpl<StudentGroupLink>(this as StudentGroupLink, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudentGroupLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentGroupLink&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.isCluster, _this.isCluster) || other.isCluster == _this.isCluster));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudentGroupLink;
  return Object.hash(runtimeType,_this.id,_this.name,_this.isCluster);
}

@override
String toString() {
  final _this = this as StudentGroupLink;
  return 'StudentGroupLink(id: ${_this.id}, name: ${_this.name}, isCluster: ${_this.isCluster})';
}


}

/// @nodoc
abstract mixin class $StudentGroupLinkCopyWith<$Res>  {
  factory $StudentGroupLinkCopyWith(StudentGroupLink value, $Res Function(StudentGroupLink) _then) = _$StudentGroupLinkCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String name,@JsonKey(name: 'type', fromJson: _isCluster) bool isCluster
});




}
/// @nodoc
class _$StudentGroupLinkCopyWithImpl<$Res>
    implements $StudentGroupLinkCopyWith<$Res> {
  _$StudentGroupLinkCopyWithImpl(this._self, this._then);

  final StudentGroupLink _self;
  final $Res Function(StudentGroupLink) _then;

/// Create a copy of StudentGroupLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? isCluster = null,}) {
  return _then(StudentGroupLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isCluster: null == isCluster ? _self.isCluster : isCluster // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentGroupLink].
extension StudentGroupLinkPatterns on StudentGroupLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentGroupLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentGroupLink() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentGroupLink value)  $default,){
final _that = this;
switch (_that) {
case _StudentGroupLink():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentGroupLink value)?  $default,){
final _that = this;
switch (_that) {
case _StudentGroupLink() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(name: 'type', fromJson: _isCluster)  bool isCluster)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentGroupLink() when $default != null:
return $default(_that.id,_that.name,_that.isCluster);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(name: 'type', fromJson: _isCluster)  bool isCluster)  $default,) {final _that = this;
switch (_that) {
case _StudentGroupLink():
return $default(_that.id,_that.name,_that.isCluster);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(name: 'type', fromJson: _isCluster)  bool isCluster)?  $default,) {final _that = this;
switch (_that) {
case _StudentGroupLink() when $default != null:
return $default(_that.id,_that.name,_that.isCluster);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StudentGroupLink implements StudentGroupLink {
  const _StudentGroupLink({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.name, @JsonKey(name: 'type', fromJson: _isCluster) required this.isCluster});
  factory _StudentGroupLink.fromJson(Map<String, dynamic> json) => _$StudentGroupLinkFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String name;
@override@JsonKey(name: 'type', fromJson: _isCluster) final  bool isCluster;

/// Create a copy of StudentGroupLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentGroupLinkCopyWith<_StudentGroupLink> get copyWith => __$StudentGroupLinkCopyWithImpl<_StudentGroupLink>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentGroupLink&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.isCluster, isCluster) || other.isCluster == isCluster));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,isCluster);
}

@override
String toString() {
    return 'StudentGroupLink(id: $id, name: $name, isCluster: $isCluster)';
}


}

/// @nodoc
abstract mixin class _$StudentGroupLinkCopyWith<$Res> implements $StudentGroupLinkCopyWith<$Res> {
  factory _$StudentGroupLinkCopyWith(_StudentGroupLink value, $Res Function(_StudentGroupLink) _then) = __$StudentGroupLinkCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String name,@JsonKey(name: 'type', fromJson: _isCluster) bool isCluster
});




}
/// @nodoc
class __$StudentGroupLinkCopyWithImpl<$Res>
    implements _$StudentGroupLinkCopyWith<$Res> {
  __$StudentGroupLinkCopyWithImpl(this._self, this._then);

  final _StudentGroupLink _self;
  final $Res Function(_StudentGroupLink) _then;

/// Create a copy of StudentGroupLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? isCluster = null,}) {
  return _then(_StudentGroupLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isCluster: null == isCluster ? _self.isCluster : isCluster // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'expiring_subgroup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExpiringSubgroup {

/// The subgroup is a group of its own.
@JsonKey(defaultValue: 0) int get groupId;@JsonKey(defaultValue: 0) int get clusterGroupId;@JsonKey(defaultValue: '') String get clusterGroupName;@JsonKey(defaultValue: '') String get subjectName;@JsonKey(fromJson: nonEmptyString) String? get mentorName;@JsonKey(fromJson: parseDate) DateTime? get endDate;/// The end is in the past; otherwise it comes within the asked days.
 bool get scheduleExpired;/// `false`: never activated, so [endDate] is only the default term and says nothing.
 bool get started;
/// Create a copy of ExpiringSubgroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpiringSubgroupCopyWith<ExpiringSubgroup> get copyWith => _$ExpiringSubgroupCopyWithImpl<ExpiringSubgroup>(this as ExpiringSubgroup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExpiringSubgroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpiringSubgroup&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.clusterGroupId, _this.clusterGroupId) || other.clusterGroupId == _this.clusterGroupId)&&(identical(other.clusterGroupName, _this.clusterGroupName) || other.clusterGroupName == _this.clusterGroupName)&&(identical(other.subjectName, _this.subjectName) || other.subjectName == _this.subjectName)&&(identical(other.mentorName, _this.mentorName) || other.mentorName == _this.mentorName)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.scheduleExpired, _this.scheduleExpired) || other.scheduleExpired == _this.scheduleExpired)&&(identical(other.started, _this.started) || other.started == _this.started));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExpiringSubgroup;
  return Object.hash(runtimeType,_this.groupId,_this.clusterGroupId,_this.clusterGroupName,_this.subjectName,_this.mentorName,_this.endDate,_this.scheduleExpired,_this.started);
}

@override
String toString() {
  final _this = this as ExpiringSubgroup;
  return 'ExpiringSubgroup(groupId: ${_this.groupId}, clusterGroupId: ${_this.clusterGroupId}, clusterGroupName: ${_this.clusterGroupName}, subjectName: ${_this.subjectName}, mentorName: ${_this.mentorName}, endDate: ${_this.endDate}, scheduleExpired: ${_this.scheduleExpired}, started: ${_this.started})';
}


}

/// @nodoc
abstract mixin class $ExpiringSubgroupCopyWith<$Res>  {
  factory $ExpiringSubgroupCopyWith(ExpiringSubgroup value, $Res Function(ExpiringSubgroup) _then) = _$ExpiringSubgroupCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: 0) int clusterGroupId,@JsonKey(defaultValue: '') String clusterGroupName,@JsonKey(defaultValue: '') String subjectName,@JsonKey(fromJson: nonEmptyString) String? mentorName,@JsonKey(fromJson: parseDate) DateTime? endDate, bool scheduleExpired, bool started
});




}
/// @nodoc
class _$ExpiringSubgroupCopyWithImpl<$Res>
    implements $ExpiringSubgroupCopyWith<$Res> {
  _$ExpiringSubgroupCopyWithImpl(this._self, this._then);

  final ExpiringSubgroup _self;
  final $Res Function(ExpiringSubgroup) _then;

/// Create a copy of ExpiringSubgroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groupId = null,Object? clusterGroupId = null,Object? clusterGroupName = null,Object? subjectName = null,Object? mentorName = freezed,Object? endDate = freezed,Object? scheduleExpired = null,Object? started = null,}) {
  return _then(ExpiringSubgroup(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,clusterGroupId: null == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int,clusterGroupName: null == clusterGroupName ? _self.clusterGroupName : clusterGroupName // ignore: cast_nullable_to_non_nullable
as String,subjectName: null == subjectName ? _self.subjectName : subjectName // ignore: cast_nullable_to_non_nullable
as String,mentorName: freezed == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,scheduleExpired: null == scheduleExpired ? _self.scheduleExpired : scheduleExpired // ignore: cast_nullable_to_non_nullable
as bool,started: null == started ? _self.started : started // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ExpiringSubgroup].
extension ExpiringSubgroupPatterns on ExpiringSubgroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpiringSubgroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpiringSubgroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpiringSubgroup value)  $default,){
final _that = this;
switch (_that) {
case _ExpiringSubgroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpiringSubgroup value)?  $default,){
final _that = this;
switch (_that) {
case _ExpiringSubgroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: 0)  int clusterGroupId, @JsonKey(defaultValue: '')  String clusterGroupName, @JsonKey(defaultValue: '')  String subjectName, @JsonKey(fromJson: nonEmptyString)  String? mentorName, @JsonKey(fromJson: parseDate)  DateTime? endDate,  bool scheduleExpired,  bool started)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpiringSubgroup() when $default != null:
return $default(_that.groupId,_that.clusterGroupId,_that.clusterGroupName,_that.subjectName,_that.mentorName,_that.endDate,_that.scheduleExpired,_that.started);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: 0)  int clusterGroupId, @JsonKey(defaultValue: '')  String clusterGroupName, @JsonKey(defaultValue: '')  String subjectName, @JsonKey(fromJson: nonEmptyString)  String? mentorName, @JsonKey(fromJson: parseDate)  DateTime? endDate,  bool scheduleExpired,  bool started)  $default,) {final _that = this;
switch (_that) {
case _ExpiringSubgroup():
return $default(_that.groupId,_that.clusterGroupId,_that.clusterGroupName,_that.subjectName,_that.mentorName,_that.endDate,_that.scheduleExpired,_that.started);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int groupId, @JsonKey(defaultValue: 0)  int clusterGroupId, @JsonKey(defaultValue: '')  String clusterGroupName, @JsonKey(defaultValue: '')  String subjectName, @JsonKey(fromJson: nonEmptyString)  String? mentorName, @JsonKey(fromJson: parseDate)  DateTime? endDate,  bool scheduleExpired,  bool started)?  $default,) {final _that = this;
switch (_that) {
case _ExpiringSubgroup() when $default != null:
return $default(_that.groupId,_that.clusterGroupId,_that.clusterGroupName,_that.subjectName,_that.mentorName,_that.endDate,_that.scheduleExpired,_that.started);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ExpiringSubgroup implements ExpiringSubgroup {
  const _ExpiringSubgroup({@JsonKey(defaultValue: 0) required this.groupId, @JsonKey(defaultValue: 0) required this.clusterGroupId, @JsonKey(defaultValue: '') required this.clusterGroupName, @JsonKey(defaultValue: '') required this.subjectName, @JsonKey(fromJson: nonEmptyString) this.mentorName, @JsonKey(fromJson: parseDate) this.endDate, this.scheduleExpired = false, this.started = true});
  factory _ExpiringSubgroup.fromJson(Map<String, dynamic> json) => _$ExpiringSubgroupFromJson(json);

/// The subgroup is a group of its own.
@override@JsonKey(defaultValue: 0) final  int groupId;
@override@JsonKey(defaultValue: 0) final  int clusterGroupId;
@override@JsonKey(defaultValue: '') final  String clusterGroupName;
@override@JsonKey(defaultValue: '') final  String subjectName;
@override@JsonKey(fromJson: nonEmptyString) final  String? mentorName;
@override@JsonKey(fromJson: parseDate) final  DateTime? endDate;
/// The end is in the past; otherwise it comes within the asked days.
@override@JsonKey() final  bool scheduleExpired;
/// `false`: never activated, so [endDate] is only the default term and says nothing.
@override@JsonKey() final  bool started;

/// Create a copy of ExpiringSubgroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpiringSubgroupCopyWith<_ExpiringSubgroup> get copyWith => __$ExpiringSubgroupCopyWithImpl<_ExpiringSubgroup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpiringSubgroup&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.clusterGroupId, clusterGroupId) || other.clusterGroupId == clusterGroupId)&&(identical(other.clusterGroupName, clusterGroupName) || other.clusterGroupName == clusterGroupName)&&(identical(other.subjectName, subjectName) || other.subjectName == subjectName)&&(identical(other.mentorName, mentorName) || other.mentorName == mentorName)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.scheduleExpired, scheduleExpired) || other.scheduleExpired == scheduleExpired)&&(identical(other.started, started) || other.started == started));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,groupId,clusterGroupId,clusterGroupName,subjectName,mentorName,endDate,scheduleExpired,started);
}

@override
String toString() {
    return 'ExpiringSubgroup(groupId: $groupId, clusterGroupId: $clusterGroupId, clusterGroupName: $clusterGroupName, subjectName: $subjectName, mentorName: $mentorName, endDate: $endDate, scheduleExpired: $scheduleExpired, started: $started)';
}


}

/// @nodoc
abstract mixin class _$ExpiringSubgroupCopyWith<$Res> implements $ExpiringSubgroupCopyWith<$Res> {
  factory _$ExpiringSubgroupCopyWith(_ExpiringSubgroup value, $Res Function(_ExpiringSubgroup) _then) = __$ExpiringSubgroupCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int groupId,@JsonKey(defaultValue: 0) int clusterGroupId,@JsonKey(defaultValue: '') String clusterGroupName,@JsonKey(defaultValue: '') String subjectName,@JsonKey(fromJson: nonEmptyString) String? mentorName,@JsonKey(fromJson: parseDate) DateTime? endDate, bool scheduleExpired, bool started
});




}
/// @nodoc
class __$ExpiringSubgroupCopyWithImpl<$Res>
    implements _$ExpiringSubgroupCopyWith<$Res> {
  __$ExpiringSubgroupCopyWithImpl(this._self, this._then);

  final _ExpiringSubgroup _self;
  final $Res Function(_ExpiringSubgroup) _then;

/// Create a copy of ExpiringSubgroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groupId = null,Object? clusterGroupId = null,Object? clusterGroupName = null,Object? subjectName = null,Object? mentorName = freezed,Object? endDate = freezed,Object? scheduleExpired = null,Object? started = null,}) {
  return _then(_ExpiringSubgroup(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,clusterGroupId: null == clusterGroupId ? _self.clusterGroupId : clusterGroupId // ignore: cast_nullable_to_non_nullable
as int,clusterGroupName: null == clusterGroupName ? _self.clusterGroupName : clusterGroupName // ignore: cast_nullable_to_non_nullable
as String,subjectName: null == subjectName ? _self.subjectName : subjectName // ignore: cast_nullable_to_non_nullable
as String,mentorName: freezed == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,scheduleExpired: null == scheduleExpired ? _self.scheduleExpired : scheduleExpired // ignore: cast_nullable_to_non_nullable
as bool,started: null == started ? _self.started : started // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

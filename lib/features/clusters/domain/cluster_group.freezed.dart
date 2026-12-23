// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cluster_group.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClusterGroup {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get name;/// The program the group studies by.
@JsonKey(defaultValue: '') String get clusterName;/// The program's id, for the staff (the subjects of a new subgroup come from it).
@JsonKey(defaultValue: 0) int get clusterId; String? get description;/// Activated: the students were charged and the journals of its subgroups began.
 bool get started;@JsonKey(defaultValue: 0) int get studentCount;/// Known even when the list comes without [subgroups].
@JsonKey(readValue: _readSubgroupCount, defaultValue: 0) int get subgroupCount;@JsonKey(readValue: objectList) List<ClusterSubgroup> get subgroups;@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? get status;@JsonKey(fromJson: parseDate) DateTime? get startDate;@JsonKey(fromJson: parseDate) DateTime? get endDate;/// Whole months from the start (or the billing start) to the end.
 int? get durationMonth;/// The day payment periods count from; `null`: from the launch, or a group launched under the
/// old rules (`nizom-docs/api/clusters.md` §14).
@JsonKey(fromJson: parseDate) DateTime? get billingStartDate;@JsonKey(name: 'photoPath', fromJson: fileUrl) String? get imageUrl;
/// Create a copy of ClusterGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClusterGroupCopyWith<ClusterGroup> get copyWith => _$ClusterGroupCopyWithImpl<ClusterGroup>(this as ClusterGroup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClusterGroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClusterGroup&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.clusterName, _this.clusterName) || other.clusterName == _this.clusterName)&&(identical(other.clusterId, _this.clusterId) || other.clusterId == _this.clusterId)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.started, _this.started) || other.started == _this.started)&&(identical(other.studentCount, _this.studentCount) || other.studentCount == _this.studentCount)&&(identical(other.subgroupCount, _this.subgroupCount) || other.subgroupCount == _this.subgroupCount)&&const DeepCollectionEquality().equals(other.subgroups, _this.subgroups)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.durationMonth, _this.durationMonth) || other.durationMonth == _this.durationMonth)&&(identical(other.billingStartDate, _this.billingStartDate) || other.billingStartDate == _this.billingStartDate)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClusterGroup;
  return Object.hash(runtimeType,_this.id,_this.name,_this.clusterName,_this.clusterId,_this.description,_this.started,_this.studentCount,_this.subgroupCount,const DeepCollectionEquality().hash(_this.subgroups),_this.status,_this.startDate,_this.endDate,_this.durationMonth,_this.billingStartDate,_this.imageUrl);
}

@override
String toString() {
  final _this = this as ClusterGroup;
  return 'ClusterGroup(id: ${_this.id}, name: ${_this.name}, clusterName: ${_this.clusterName}, clusterId: ${_this.clusterId}, description: ${_this.description}, started: ${_this.started}, studentCount: ${_this.studentCount}, subgroupCount: ${_this.subgroupCount}, subgroups: ${_this.subgroups}, status: ${_this.status}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, durationMonth: ${_this.durationMonth}, billingStartDate: ${_this.billingStartDate}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $ClusterGroupCopyWith<$Res>  {
  factory $ClusterGroupCopyWith(ClusterGroup value, $Res Function(ClusterGroup) _then) = _$ClusterGroupCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String name,@JsonKey(defaultValue: '') String clusterName,@JsonKey(defaultValue: 0) int clusterId, String? description, bool started,@JsonKey(defaultValue: 0) int studentCount,@JsonKey(readValue: _readSubgroupCount, defaultValue: 0) int subgroupCount,@JsonKey(readValue: objectList) List<ClusterSubgroup> subgroups,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,@JsonKey(fromJson: parseDate) DateTime? startDate,@JsonKey(fromJson: parseDate) DateTime? endDate, int? durationMonth,@JsonKey(fromJson: parseDate) DateTime? billingStartDate,@JsonKey(name: 'photoPath', fromJson: fileUrl) String? imageUrl
});




}
/// @nodoc
class _$ClusterGroupCopyWithImpl<$Res>
    implements $ClusterGroupCopyWith<$Res> {
  _$ClusterGroupCopyWithImpl(this._self, this._then);

  final ClusterGroup _self;
  final $Res Function(ClusterGroup) _then;

/// Create a copy of ClusterGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? clusterName = null,Object? clusterId = null,Object? description = freezed,Object? started = null,Object? studentCount = null,Object? subgroupCount = null,Object? subgroups = null,Object? status = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? durationMonth = freezed,Object? billingStartDate = freezed,Object? imageUrl = freezed,}) {
  return _then(ClusterGroup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,clusterName: null == clusterName ? _self.clusterName : clusterName // ignore: cast_nullable_to_non_nullable
as String,clusterId: null == clusterId ? _self.clusterId : clusterId // ignore: cast_nullable_to_non_nullable
as int,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,started: null == started ? _self.started : started // ignore: cast_nullable_to_non_nullable
as bool,studentCount: null == studentCount ? _self.studentCount : studentCount // ignore: cast_nullable_to_non_nullable
as int,subgroupCount: null == subgroupCount ? _self.subgroupCount : subgroupCount // ignore: cast_nullable_to_non_nullable
as int,subgroups: null == subgroups ? _self.subgroups : subgroups // ignore: cast_nullable_to_non_nullable
as List<ClusterSubgroup>,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupStatus?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,durationMonth: freezed == durationMonth ? _self.durationMonth : durationMonth // ignore: cast_nullable_to_non_nullable
as int?,billingStartDate: freezed == billingStartDate ? _self.billingStartDate : billingStartDate // ignore: cast_nullable_to_non_nullable
as DateTime?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClusterGroup].
extension ClusterGroupPatterns on ClusterGroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClusterGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClusterGroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClusterGroup value)  $default,){
final _that = this;
switch (_that) {
case _ClusterGroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClusterGroup value)?  $default,){
final _that = this;
switch (_that) {
case _ClusterGroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(defaultValue: '')  String clusterName, @JsonKey(defaultValue: 0)  int clusterId,  String? description,  bool started, @JsonKey(defaultValue: 0)  int studentCount, @JsonKey(readValue: _readSubgroupCount, defaultValue: 0)  int subgroupCount, @JsonKey(readValue: objectList)  List<ClusterSubgroup> subgroups, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(fromJson: parseDate)  DateTime? startDate, @JsonKey(fromJson: parseDate)  DateTime? endDate,  int? durationMonth, @JsonKey(fromJson: parseDate)  DateTime? billingStartDate, @JsonKey(name: 'photoPath', fromJson: fileUrl)  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClusterGroup() when $default != null:
return $default(_that.id,_that.name,_that.clusterName,_that.clusterId,_that.description,_that.started,_that.studentCount,_that.subgroupCount,_that.subgroups,_that.status,_that.startDate,_that.endDate,_that.durationMonth,_that.billingStartDate,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(defaultValue: '')  String clusterName, @JsonKey(defaultValue: 0)  int clusterId,  String? description,  bool started, @JsonKey(defaultValue: 0)  int studentCount, @JsonKey(readValue: _readSubgroupCount, defaultValue: 0)  int subgroupCount, @JsonKey(readValue: objectList)  List<ClusterSubgroup> subgroups, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(fromJson: parseDate)  DateTime? startDate, @JsonKey(fromJson: parseDate)  DateTime? endDate,  int? durationMonth, @JsonKey(fromJson: parseDate)  DateTime? billingStartDate, @JsonKey(name: 'photoPath', fromJson: fileUrl)  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _ClusterGroup():
return $default(_that.id,_that.name,_that.clusterName,_that.clusterId,_that.description,_that.started,_that.studentCount,_that.subgroupCount,_that.subgroups,_that.status,_that.startDate,_that.endDate,_that.durationMonth,_that.billingStartDate,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String name, @JsonKey(defaultValue: '')  String clusterName, @JsonKey(defaultValue: 0)  int clusterId,  String? description,  bool started, @JsonKey(defaultValue: 0)  int studentCount, @JsonKey(readValue: _readSubgroupCount, defaultValue: 0)  int subgroupCount, @JsonKey(readValue: objectList)  List<ClusterSubgroup> subgroups, @JsonKey(fromJson: GroupStatus.fromValue)  GroupStatus? status, @JsonKey(fromJson: parseDate)  DateTime? startDate, @JsonKey(fromJson: parseDate)  DateTime? endDate,  int? durationMonth, @JsonKey(fromJson: parseDate)  DateTime? billingStartDate, @JsonKey(name: 'photoPath', fromJson: fileUrl)  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _ClusterGroup() when $default != null:
return $default(_that.id,_that.name,_that.clusterName,_that.clusterId,_that.description,_that.started,_that.studentCount,_that.subgroupCount,_that.subgroups,_that.status,_that.startDate,_that.endDate,_that.durationMonth,_that.billingStartDate,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ClusterGroup extends ClusterGroup {
  const _ClusterGroup({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.name, @JsonKey(defaultValue: '') required this.clusterName, @JsonKey(defaultValue: 0) required this.clusterId, this.description, this.started = false, @JsonKey(defaultValue: 0) required this.studentCount, @JsonKey(readValue: _readSubgroupCount, defaultValue: 0) required this.subgroupCount, @JsonKey(readValue: objectList)  List<ClusterSubgroup> subgroups = const [], @JsonKey(fromJson: GroupStatus.fromValue) this.status, @JsonKey(fromJson: parseDate) this.startDate, @JsonKey(fromJson: parseDate) this.endDate, this.durationMonth, @JsonKey(fromJson: parseDate) this.billingStartDate, @JsonKey(name: 'photoPath', fromJson: fileUrl) this.imageUrl}): _subgroups = subgroups,super._();
  factory _ClusterGroup.fromJson(Map<String, dynamic> json) => _$ClusterGroupFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String name;
/// The program the group studies by.
@override@JsonKey(defaultValue: '') final  String clusterName;
/// The program's id, for the staff (the subjects of a new subgroup come from it).
@override@JsonKey(defaultValue: 0) final  int clusterId;
@override final  String? description;
/// Activated: the students were charged and the journals of its subgroups began.
@override@JsonKey() final  bool started;
@override@JsonKey(defaultValue: 0) final  int studentCount;
/// Known even when the list comes without [subgroups].
@override@JsonKey(readValue: _readSubgroupCount, defaultValue: 0) final  int subgroupCount;
 final  List<ClusterSubgroup> _subgroups;
@override@JsonKey(readValue: objectList) List<ClusterSubgroup> get subgroups {
  if (_subgroups is EqualUnmodifiableListView) return _subgroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subgroups);
}

@override@JsonKey(fromJson: GroupStatus.fromValue) final  GroupStatus? status;
@override@JsonKey(fromJson: parseDate) final  DateTime? startDate;
@override@JsonKey(fromJson: parseDate) final  DateTime? endDate;
/// Whole months from the start (or the billing start) to the end.
@override final  int? durationMonth;
/// The day payment periods count from; `null`: from the launch, or a group launched under the
/// old rules (`nizom-docs/api/clusters.md` §14).
@override@JsonKey(fromJson: parseDate) final  DateTime? billingStartDate;
@override@JsonKey(name: 'photoPath', fromJson: fileUrl) final  String? imageUrl;

/// Create a copy of ClusterGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClusterGroupCopyWith<_ClusterGroup> get copyWith => __$ClusterGroupCopyWithImpl<_ClusterGroup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClusterGroup&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.clusterName, clusterName) || other.clusterName == clusterName)&&(identical(other.clusterId, clusterId) || other.clusterId == clusterId)&&(identical(other.description, description) || other.description == description)&&(identical(other.started, started) || other.started == started)&&(identical(other.studentCount, studentCount) || other.studentCount == studentCount)&&(identical(other.subgroupCount, subgroupCount) || other.subgroupCount == subgroupCount)&&const DeepCollectionEquality().equals(other.subgroups, _subgroups)&&(identical(other.status, status) || other.status == status)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.durationMonth, durationMonth) || other.durationMonth == durationMonth)&&(identical(other.billingStartDate, billingStartDate) || other.billingStartDate == billingStartDate)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,clusterName,clusterId,description,started,studentCount,subgroupCount,const DeepCollectionEquality().hash(_subgroups),status,startDate,endDate,durationMonth,billingStartDate,imageUrl);
}

@override
String toString() {
    return 'ClusterGroup(id: $id, name: $name, clusterName: $clusterName, clusterId: $clusterId, description: $description, started: $started, studentCount: $studentCount, subgroupCount: $subgroupCount, subgroups: $subgroups, status: $status, startDate: $startDate, endDate: $endDate, durationMonth: $durationMonth, billingStartDate: $billingStartDate, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$ClusterGroupCopyWith<$Res> implements $ClusterGroupCopyWith<$Res> {
  factory _$ClusterGroupCopyWith(_ClusterGroup value, $Res Function(_ClusterGroup) _then) = __$ClusterGroupCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String name,@JsonKey(defaultValue: '') String clusterName,@JsonKey(defaultValue: 0) int clusterId, String? description, bool started,@JsonKey(defaultValue: 0) int studentCount,@JsonKey(readValue: _readSubgroupCount, defaultValue: 0) int subgroupCount,@JsonKey(readValue: objectList) List<ClusterSubgroup> subgroups,@JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,@JsonKey(fromJson: parseDate) DateTime? startDate,@JsonKey(fromJson: parseDate) DateTime? endDate, int? durationMonth,@JsonKey(fromJson: parseDate) DateTime? billingStartDate,@JsonKey(name: 'photoPath', fromJson: fileUrl) String? imageUrl
});




}
/// @nodoc
class __$ClusterGroupCopyWithImpl<$Res>
    implements _$ClusterGroupCopyWith<$Res> {
  __$ClusterGroupCopyWithImpl(this._self, this._then);

  final _ClusterGroup _self;
  final $Res Function(_ClusterGroup) _then;

/// Create a copy of ClusterGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? clusterName = null,Object? clusterId = null,Object? description = freezed,Object? started = null,Object? studentCount = null,Object? subgroupCount = null,Object? subgroups = null,Object? status = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? durationMonth = freezed,Object? billingStartDate = freezed,Object? imageUrl = freezed,}) {
  return _then(_ClusterGroup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,clusterName: null == clusterName ? _self.clusterName : clusterName // ignore: cast_nullable_to_non_nullable
as String,clusterId: null == clusterId ? _self.clusterId : clusterId // ignore: cast_nullable_to_non_nullable
as int,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,started: null == started ? _self.started : started // ignore: cast_nullable_to_non_nullable
as bool,studentCount: null == studentCount ? _self.studentCount : studentCount // ignore: cast_nullable_to_non_nullable
as int,subgroupCount: null == subgroupCount ? _self.subgroupCount : subgroupCount // ignore: cast_nullable_to_non_nullable
as int,subgroups: null == subgroups ? _self._subgroups : subgroups // ignore: cast_nullable_to_non_nullable
as List<ClusterSubgroup>,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupStatus?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,durationMonth: freezed == durationMonth ? _self.durationMonth : durationMonth // ignore: cast_nullable_to_non_nullable
as int?,billingStartDate: freezed == billingStartDate ? _self.billingStartDate : billingStartDate // ignore: cast_nullable_to_non_nullable
as DateTime?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

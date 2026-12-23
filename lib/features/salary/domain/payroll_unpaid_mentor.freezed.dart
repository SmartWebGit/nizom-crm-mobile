// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_unpaid_mentor.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollUnpaidMentor {

@JsonKey(defaultValue: 0) int get mentorId;@JsonKey(fromJson: trimmedString) String get fullName; int get lessonCount; int get heldLessonCount;/// The first and the last of those lessons: a contract has to begin by the first one.
@JsonKey(fromJson: parseDay) DateTime? get firstDate;@JsonKey(fromJson: parseDay) DateTime? get lastDate;@JsonKey(name: 'groups', fromJson: _readGroupNames) List<String> get groupNames;
/// Create a copy of PayrollUnpaidMentor
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollUnpaidMentorCopyWith<PayrollUnpaidMentor> get copyWith => _$PayrollUnpaidMentorCopyWithImpl<PayrollUnpaidMentor>(this as PayrollUnpaidMentor, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollUnpaidMentor;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollUnpaidMentor&&(identical(other.mentorId, _this.mentorId) || other.mentorId == _this.mentorId)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.lessonCount, _this.lessonCount) || other.lessonCount == _this.lessonCount)&&(identical(other.heldLessonCount, _this.heldLessonCount) || other.heldLessonCount == _this.heldLessonCount)&&(identical(other.firstDate, _this.firstDate) || other.firstDate == _this.firstDate)&&(identical(other.lastDate, _this.lastDate) || other.lastDate == _this.lastDate)&&const DeepCollectionEquality().equals(other.groupNames, _this.groupNames));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollUnpaidMentor;
  return Object.hash(runtimeType,_this.mentorId,_this.fullName,_this.lessonCount,_this.heldLessonCount,_this.firstDate,_this.lastDate,const DeepCollectionEquality().hash(_this.groupNames));
}

@override
String toString() {
  final _this = this as PayrollUnpaidMentor;
  return 'PayrollUnpaidMentor(mentorId: ${_this.mentorId}, fullName: ${_this.fullName}, lessonCount: ${_this.lessonCount}, heldLessonCount: ${_this.heldLessonCount}, firstDate: ${_this.firstDate}, lastDate: ${_this.lastDate}, groupNames: ${_this.groupNames})';
}


}

/// @nodoc
abstract mixin class $PayrollUnpaidMentorCopyWith<$Res>  {
  factory $PayrollUnpaidMentorCopyWith(PayrollUnpaidMentor value, $Res Function(PayrollUnpaidMentor) _then) = _$PayrollUnpaidMentorCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int mentorId,@JsonKey(fromJson: trimmedString) String fullName, int lessonCount, int heldLessonCount,@JsonKey(fromJson: parseDay) DateTime? firstDate,@JsonKey(fromJson: parseDay) DateTime? lastDate,@JsonKey(name: 'groups', fromJson: _readGroupNames) List<String> groupNames
});




}
/// @nodoc
class _$PayrollUnpaidMentorCopyWithImpl<$Res>
    implements $PayrollUnpaidMentorCopyWith<$Res> {
  _$PayrollUnpaidMentorCopyWithImpl(this._self, this._then);

  final PayrollUnpaidMentor _self;
  final $Res Function(PayrollUnpaidMentor) _then;

/// Create a copy of PayrollUnpaidMentor
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mentorId = null,Object? fullName = null,Object? lessonCount = null,Object? heldLessonCount = null,Object? firstDate = freezed,Object? lastDate = freezed,Object? groupNames = null,}) {
  return _then(PayrollUnpaidMentor(
mentorId: null == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,lessonCount: null == lessonCount ? _self.lessonCount : lessonCount // ignore: cast_nullable_to_non_nullable
as int,heldLessonCount: null == heldLessonCount ? _self.heldLessonCount : heldLessonCount // ignore: cast_nullable_to_non_nullable
as int,firstDate: freezed == firstDate ? _self.firstDate : firstDate // ignore: cast_nullable_to_non_nullable
as DateTime?,lastDate: freezed == lastDate ? _self.lastDate : lastDate // ignore: cast_nullable_to_non_nullable
as DateTime?,groupNames: null == groupNames ? _self.groupNames : groupNames // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollUnpaidMentor].
extension PayrollUnpaidMentorPatterns on PayrollUnpaidMentor {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollUnpaidMentor value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollUnpaidMentor() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollUnpaidMentor value)  $default,){
final _that = this;
switch (_that) {
case _PayrollUnpaidMentor():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollUnpaidMentor value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollUnpaidMentor() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int mentorId, @JsonKey(fromJson: trimmedString)  String fullName,  int lessonCount,  int heldLessonCount, @JsonKey(fromJson: parseDay)  DateTime? firstDate, @JsonKey(fromJson: parseDay)  DateTime? lastDate, @JsonKey(name: 'groups', fromJson: _readGroupNames)  List<String> groupNames)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollUnpaidMentor() when $default != null:
return $default(_that.mentorId,_that.fullName,_that.lessonCount,_that.heldLessonCount,_that.firstDate,_that.lastDate,_that.groupNames);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int mentorId, @JsonKey(fromJson: trimmedString)  String fullName,  int lessonCount,  int heldLessonCount, @JsonKey(fromJson: parseDay)  DateTime? firstDate, @JsonKey(fromJson: parseDay)  DateTime? lastDate, @JsonKey(name: 'groups', fromJson: _readGroupNames)  List<String> groupNames)  $default,) {final _that = this;
switch (_that) {
case _PayrollUnpaidMentor():
return $default(_that.mentorId,_that.fullName,_that.lessonCount,_that.heldLessonCount,_that.firstDate,_that.lastDate,_that.groupNames);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int mentorId, @JsonKey(fromJson: trimmedString)  String fullName,  int lessonCount,  int heldLessonCount, @JsonKey(fromJson: parseDay)  DateTime? firstDate, @JsonKey(fromJson: parseDay)  DateTime? lastDate, @JsonKey(name: 'groups', fromJson: _readGroupNames)  List<String> groupNames)?  $default,) {final _that = this;
switch (_that) {
case _PayrollUnpaidMentor() when $default != null:
return $default(_that.mentorId,_that.fullName,_that.lessonCount,_that.heldLessonCount,_that.firstDate,_that.lastDate,_that.groupNames);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollUnpaidMentor implements PayrollUnpaidMentor {
  const _PayrollUnpaidMentor({@JsonKey(defaultValue: 0) required this.mentorId, @JsonKey(fromJson: trimmedString) required this.fullName, this.lessonCount = 0, this.heldLessonCount = 0, @JsonKey(fromJson: parseDay) this.firstDate, @JsonKey(fromJson: parseDay) this.lastDate, @JsonKey(name: 'groups', fromJson: _readGroupNames)  List<String> groupNames = const <String>[]}): _groupNames = groupNames;
  factory _PayrollUnpaidMentor.fromJson(Map<String, dynamic> json) => _$PayrollUnpaidMentorFromJson(json);

@override@JsonKey(defaultValue: 0) final  int mentorId;
@override@JsonKey(fromJson: trimmedString) final  String fullName;
@override@JsonKey() final  int lessonCount;
@override@JsonKey() final  int heldLessonCount;
/// The first and the last of those lessons: a contract has to begin by the first one.
@override@JsonKey(fromJson: parseDay) final  DateTime? firstDate;
@override@JsonKey(fromJson: parseDay) final  DateTime? lastDate;
 final  List<String> _groupNames;
@override@JsonKey(name: 'groups', fromJson: _readGroupNames) List<String> get groupNames {
  if (_groupNames is EqualUnmodifiableListView) return _groupNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groupNames);
}


/// Create a copy of PayrollUnpaidMentor
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollUnpaidMentorCopyWith<_PayrollUnpaidMentor> get copyWith => __$PayrollUnpaidMentorCopyWithImpl<_PayrollUnpaidMentor>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollUnpaidMentor&&(identical(other.mentorId, mentorId) || other.mentorId == mentorId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.lessonCount, lessonCount) || other.lessonCount == lessonCount)&&(identical(other.heldLessonCount, heldLessonCount) || other.heldLessonCount == heldLessonCount)&&(identical(other.firstDate, firstDate) || other.firstDate == firstDate)&&(identical(other.lastDate, lastDate) || other.lastDate == lastDate)&&const DeepCollectionEquality().equals(other.groupNames, _groupNames));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mentorId,fullName,lessonCount,heldLessonCount,firstDate,lastDate,const DeepCollectionEquality().hash(_groupNames));
}

@override
String toString() {
    return 'PayrollUnpaidMentor(mentorId: $mentorId, fullName: $fullName, lessonCount: $lessonCount, heldLessonCount: $heldLessonCount, firstDate: $firstDate, lastDate: $lastDate, groupNames: $groupNames)';
}


}

/// @nodoc
abstract mixin class _$PayrollUnpaidMentorCopyWith<$Res> implements $PayrollUnpaidMentorCopyWith<$Res> {
  factory _$PayrollUnpaidMentorCopyWith(_PayrollUnpaidMentor value, $Res Function(_PayrollUnpaidMentor) _then) = __$PayrollUnpaidMentorCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int mentorId,@JsonKey(fromJson: trimmedString) String fullName, int lessonCount, int heldLessonCount,@JsonKey(fromJson: parseDay) DateTime? firstDate,@JsonKey(fromJson: parseDay) DateTime? lastDate,@JsonKey(name: 'groups', fromJson: _readGroupNames) List<String> groupNames
});




}
/// @nodoc
class __$PayrollUnpaidMentorCopyWithImpl<$Res>
    implements _$PayrollUnpaidMentorCopyWith<$Res> {
  __$PayrollUnpaidMentorCopyWithImpl(this._self, this._then);

  final _PayrollUnpaidMentor _self;
  final $Res Function(_PayrollUnpaidMentor) _then;

/// Create a copy of PayrollUnpaidMentor
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mentorId = null,Object? fullName = null,Object? lessonCount = null,Object? heldLessonCount = null,Object? firstDate = freezed,Object? lastDate = freezed,Object? groupNames = null,}) {
  return _then(_PayrollUnpaidMentor(
mentorId: null == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,lessonCount: null == lessonCount ? _self.lessonCount : lessonCount // ignore: cast_nullable_to_non_nullable
as int,heldLessonCount: null == heldLessonCount ? _self.heldLessonCount : heldLessonCount // ignore: cast_nullable_to_non_nullable
as int,firstDate: freezed == firstDate ? _self.firstDate : firstDate // ignore: cast_nullable_to_non_nullable
as DateTime?,lastDate: freezed == lastDate ? _self.lastDate : lastDate // ignore: cast_nullable_to_non_nullable
as DateTime?,groupNames: null == groupNames ? _self._groupNames : groupNames // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on

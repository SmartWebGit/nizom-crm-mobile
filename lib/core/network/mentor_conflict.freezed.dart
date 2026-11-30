// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mentor_conflict.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MentorConflict {

/// The day of the other lesson as the API sent it (read it with `parseDate` / `formatDate`).
 Object? get date;@JsonKey(fromJson: _text) String get mentorName;@JsonKey(fromJson: _text) String get groupName;/// `HH:mm:ss` as the API sent it (read it with `formatTime`).
@JsonKey(fromJson: _optionalText) String? get startTime;@JsonKey(fromJson: _optionalText) String? get endTime;
/// Create a copy of MentorConflict
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentorConflictCopyWith<MentorConflict> get copyWith => _$MentorConflictCopyWithImpl<MentorConflict>(this as MentorConflict, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MentorConflict;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MentorConflict&&const DeepCollectionEquality().equals(other.date, _this.date)&&(identical(other.mentorName, _this.mentorName) || other.mentorName == _this.mentorName)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MentorConflict;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.date),_this.mentorName,_this.groupName,_this.startTime,_this.endTime);
}

@override
String toString() {
  final _this = this as MentorConflict;
  return 'MentorConflict(date: ${_this.date}, mentorName: ${_this.mentorName}, groupName: ${_this.groupName}, startTime: ${_this.startTime}, endTime: ${_this.endTime})';
}


}

/// @nodoc
abstract mixin class $MentorConflictCopyWith<$Res>  {
  factory $MentorConflictCopyWith(MentorConflict value, $Res Function(MentorConflict) _then) = _$MentorConflictCopyWithImpl;
@useResult
$Res call({
 Object? date,@JsonKey(fromJson: _text) String mentorName,@JsonKey(fromJson: _text) String groupName,@JsonKey(fromJson: _optionalText) String? startTime,@JsonKey(fromJson: _optionalText) String? endTime
});




}
/// @nodoc
class _$MentorConflictCopyWithImpl<$Res>
    implements $MentorConflictCopyWith<$Res> {
  _$MentorConflictCopyWithImpl(this._self, this._then);

  final MentorConflict _self;
  final $Res Function(MentorConflict) _then;

/// Create a copy of MentorConflict
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = freezed,Object? mentorName = null,Object? groupName = null,Object? startTime = freezed,Object? endTime = freezed,}) {
  return _then(MentorConflict(
date: freezed == date ? _self.date : date ,mentorName: null == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MentorConflict].
extension MentorConflictPatterns on MentorConflict {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MentorConflict value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MentorConflict() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MentorConflict value)  $default,){
final _that = this;
switch (_that) {
case _MentorConflict():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MentorConflict value)?  $default,){
final _that = this;
switch (_that) {
case _MentorConflict() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Object? date, @JsonKey(fromJson: _text)  String mentorName, @JsonKey(fromJson: _text)  String groupName, @JsonKey(fromJson: _optionalText)  String? startTime, @JsonKey(fromJson: _optionalText)  String? endTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MentorConflict() when $default != null:
return $default(_that.date,_that.mentorName,_that.groupName,_that.startTime,_that.endTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Object? date, @JsonKey(fromJson: _text)  String mentorName, @JsonKey(fromJson: _text)  String groupName, @JsonKey(fromJson: _optionalText)  String? startTime, @JsonKey(fromJson: _optionalText)  String? endTime)  $default,) {final _that = this;
switch (_that) {
case _MentorConflict():
return $default(_that.date,_that.mentorName,_that.groupName,_that.startTime,_that.endTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Object? date, @JsonKey(fromJson: _text)  String mentorName, @JsonKey(fromJson: _text)  String groupName, @JsonKey(fromJson: _optionalText)  String? startTime, @JsonKey(fromJson: _optionalText)  String? endTime)?  $default,) {final _that = this;
switch (_that) {
case _MentorConflict() when $default != null:
return $default(_that.date,_that.mentorName,_that.groupName,_that.startTime,_that.endTime);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MentorConflict implements MentorConflict {
  const _MentorConflict({required this.date, @JsonKey(fromJson: _text) required this.mentorName, @JsonKey(fromJson: _text) required this.groupName, @JsonKey(fromJson: _optionalText) this.startTime, @JsonKey(fromJson: _optionalText) this.endTime});
  factory _MentorConflict.fromJson(Map<String, dynamic> json) => _$MentorConflictFromJson(json);

/// The day of the other lesson as the API sent it (read it with `parseDate` / `formatDate`).
@override final  Object? date;
@override@JsonKey(fromJson: _text) final  String mentorName;
@override@JsonKey(fromJson: _text) final  String groupName;
/// `HH:mm:ss` as the API sent it (read it with `formatTime`).
@override@JsonKey(fromJson: _optionalText) final  String? startTime;
@override@JsonKey(fromJson: _optionalText) final  String? endTime;

/// Create a copy of MentorConflict
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentorConflictCopyWith<_MentorConflict> get copyWith => __$MentorConflictCopyWithImpl<_MentorConflict>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MentorConflict&&const DeepCollectionEquality().equals(other.date, date)&&(identical(other.mentorName, mentorName) || other.mentorName == mentorName)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(date),mentorName,groupName,startTime,endTime);
}

@override
String toString() {
    return 'MentorConflict(date: $date, mentorName: $mentorName, groupName: $groupName, startTime: $startTime, endTime: $endTime)';
}


}

/// @nodoc
abstract mixin class _$MentorConflictCopyWith<$Res> implements $MentorConflictCopyWith<$Res> {
  factory _$MentorConflictCopyWith(_MentorConflict value, $Res Function(_MentorConflict) _then) = __$MentorConflictCopyWithImpl;
@override @useResult
$Res call({
 Object? date,@JsonKey(fromJson: _text) String mentorName,@JsonKey(fromJson: _text) String groupName,@JsonKey(fromJson: _optionalText) String? startTime,@JsonKey(fromJson: _optionalText) String? endTime
});




}
/// @nodoc
class __$MentorConflictCopyWithImpl<$Res>
    implements _$MentorConflictCopyWith<$Res> {
  __$MentorConflictCopyWithImpl(this._self, this._then);

  final _MentorConflict _self;
  final $Res Function(_MentorConflict) _then;

/// Create a copy of MentorConflict
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = freezed,Object? mentorName = null,Object? groupName = null,Object? startTime = freezed,Object? endTime = freezed,}) {
  return _then(_MentorConflict(
date: freezed == date ? _self.date : date ,mentorName: null == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

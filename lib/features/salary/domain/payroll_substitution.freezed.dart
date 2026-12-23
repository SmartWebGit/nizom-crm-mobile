// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_substitution.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollSubstitution {

@JsonKey(fromJson: parseDay) DateTime? get date;@JsonKey(fromJson: trimmedString) String get groupName;/// 0: the record's teacher was replaced; 1: they stood in for the other one.
@JsonKey(name: 'direction', fromJson: _isCover) bool get coversOther;@JsonKey(fromJson: trimmedString) String get otherMentorName;/// Only a held lesson is paid.
 bool get isHeld; bool get isUnplanned;
/// Create a copy of PayrollSubstitution
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollSubstitutionCopyWith<PayrollSubstitution> get copyWith => _$PayrollSubstitutionCopyWithImpl<PayrollSubstitution>(this as PayrollSubstitution, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollSubstitution;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollSubstitution&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.coversOther, _this.coversOther) || other.coversOther == _this.coversOther)&&(identical(other.otherMentorName, _this.otherMentorName) || other.otherMentorName == _this.otherMentorName)&&(identical(other.isHeld, _this.isHeld) || other.isHeld == _this.isHeld)&&(identical(other.isUnplanned, _this.isUnplanned) || other.isUnplanned == _this.isUnplanned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollSubstitution;
  return Object.hash(runtimeType,_this.date,_this.groupName,_this.coversOther,_this.otherMentorName,_this.isHeld,_this.isUnplanned);
}

@override
String toString() {
  final _this = this as PayrollSubstitution;
  return 'PayrollSubstitution(date: ${_this.date}, groupName: ${_this.groupName}, coversOther: ${_this.coversOther}, otherMentorName: ${_this.otherMentorName}, isHeld: ${_this.isHeld}, isUnplanned: ${_this.isUnplanned})';
}


}

/// @nodoc
abstract mixin class $PayrollSubstitutionCopyWith<$Res>  {
  factory $PayrollSubstitutionCopyWith(PayrollSubstitution value, $Res Function(PayrollSubstitution) _then) = _$PayrollSubstitutionCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: parseDay) DateTime? date,@JsonKey(fromJson: trimmedString) String groupName,@JsonKey(name: 'direction', fromJson: _isCover) bool coversOther,@JsonKey(fromJson: trimmedString) String otherMentorName, bool isHeld, bool isUnplanned
});




}
/// @nodoc
class _$PayrollSubstitutionCopyWithImpl<$Res>
    implements $PayrollSubstitutionCopyWith<$Res> {
  _$PayrollSubstitutionCopyWithImpl(this._self, this._then);

  final PayrollSubstitution _self;
  final $Res Function(PayrollSubstitution) _then;

/// Create a copy of PayrollSubstitution
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = freezed,Object? groupName = null,Object? coversOther = null,Object? otherMentorName = null,Object? isHeld = null,Object? isUnplanned = null,}) {
  return _then(PayrollSubstitution(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,coversOther: null == coversOther ? _self.coversOther : coversOther // ignore: cast_nullable_to_non_nullable
as bool,otherMentorName: null == otherMentorName ? _self.otherMentorName : otherMentorName // ignore: cast_nullable_to_non_nullable
as String,isHeld: null == isHeld ? _self.isHeld : isHeld // ignore: cast_nullable_to_non_nullable
as bool,isUnplanned: null == isUnplanned ? _self.isUnplanned : isUnplanned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollSubstitution].
extension PayrollSubstitutionPatterns on PayrollSubstitution {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollSubstitution value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollSubstitution() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollSubstitution value)  $default,){
final _that = this;
switch (_that) {
case _PayrollSubstitution():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollSubstitution value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollSubstitution() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDay)  DateTime? date, @JsonKey(fromJson: trimmedString)  String groupName, @JsonKey(name: 'direction', fromJson: _isCover)  bool coversOther, @JsonKey(fromJson: trimmedString)  String otherMentorName,  bool isHeld,  bool isUnplanned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollSubstitution() when $default != null:
return $default(_that.date,_that.groupName,_that.coversOther,_that.otherMentorName,_that.isHeld,_that.isUnplanned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDay)  DateTime? date, @JsonKey(fromJson: trimmedString)  String groupName, @JsonKey(name: 'direction', fromJson: _isCover)  bool coversOther, @JsonKey(fromJson: trimmedString)  String otherMentorName,  bool isHeld,  bool isUnplanned)  $default,) {final _that = this;
switch (_that) {
case _PayrollSubstitution():
return $default(_that.date,_that.groupName,_that.coversOther,_that.otherMentorName,_that.isHeld,_that.isUnplanned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: parseDay)  DateTime? date, @JsonKey(fromJson: trimmedString)  String groupName, @JsonKey(name: 'direction', fromJson: _isCover)  bool coversOther, @JsonKey(fromJson: trimmedString)  String otherMentorName,  bool isHeld,  bool isUnplanned)?  $default,) {final _that = this;
switch (_that) {
case _PayrollSubstitution() when $default != null:
return $default(_that.date,_that.groupName,_that.coversOther,_that.otherMentorName,_that.isHeld,_that.isUnplanned);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollSubstitution implements PayrollSubstitution {
  const _PayrollSubstitution({@JsonKey(fromJson: parseDay) this.date, @JsonKey(fromJson: trimmedString) required this.groupName, @JsonKey(name: 'direction', fromJson: _isCover) required this.coversOther, @JsonKey(fromJson: trimmedString) required this.otherMentorName, this.isHeld = true, this.isUnplanned = false});
  factory _PayrollSubstitution.fromJson(Map<String, dynamic> json) => _$PayrollSubstitutionFromJson(json);

@override@JsonKey(fromJson: parseDay) final  DateTime? date;
@override@JsonKey(fromJson: trimmedString) final  String groupName;
/// 0: the record's teacher was replaced; 1: they stood in for the other one.
@override@JsonKey(name: 'direction', fromJson: _isCover) final  bool coversOther;
@override@JsonKey(fromJson: trimmedString) final  String otherMentorName;
/// Only a held lesson is paid.
@override@JsonKey() final  bool isHeld;
@override@JsonKey() final  bool isUnplanned;

/// Create a copy of PayrollSubstitution
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollSubstitutionCopyWith<_PayrollSubstitution> get copyWith => __$PayrollSubstitutionCopyWithImpl<_PayrollSubstitution>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollSubstitution&&(identical(other.date, date) || other.date == date)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.coversOther, coversOther) || other.coversOther == coversOther)&&(identical(other.otherMentorName, otherMentorName) || other.otherMentorName == otherMentorName)&&(identical(other.isHeld, isHeld) || other.isHeld == isHeld)&&(identical(other.isUnplanned, isUnplanned) || other.isUnplanned == isUnplanned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,groupName,coversOther,otherMentorName,isHeld,isUnplanned);
}

@override
String toString() {
    return 'PayrollSubstitution(date: $date, groupName: $groupName, coversOther: $coversOther, otherMentorName: $otherMentorName, isHeld: $isHeld, isUnplanned: $isUnplanned)';
}


}

/// @nodoc
abstract mixin class _$PayrollSubstitutionCopyWith<$Res> implements $PayrollSubstitutionCopyWith<$Res> {
  factory _$PayrollSubstitutionCopyWith(_PayrollSubstitution value, $Res Function(_PayrollSubstitution) _then) = __$PayrollSubstitutionCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: parseDay) DateTime? date,@JsonKey(fromJson: trimmedString) String groupName,@JsonKey(name: 'direction', fromJson: _isCover) bool coversOther,@JsonKey(fromJson: trimmedString) String otherMentorName, bool isHeld, bool isUnplanned
});




}
/// @nodoc
class __$PayrollSubstitutionCopyWithImpl<$Res>
    implements _$PayrollSubstitutionCopyWith<$Res> {
  __$PayrollSubstitutionCopyWithImpl(this._self, this._then);

  final _PayrollSubstitution _self;
  final $Res Function(_PayrollSubstitution) _then;

/// Create a copy of PayrollSubstitution
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = freezed,Object? groupName = null,Object? coversOther = null,Object? otherMentorName = null,Object? isHeld = null,Object? isUnplanned = null,}) {
  return _then(_PayrollSubstitution(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,coversOther: null == coversOther ? _self.coversOther : coversOther // ignore: cast_nullable_to_non_nullable
as bool,otherMentorName: null == otherMentorName ? _self.otherMentorName : otherMentorName // ignore: cast_nullable_to_non_nullable
as String,isHeld: null == isHeld ? _self.isHeld : isHeld // ignore: cast_nullable_to_non_nullable
as bool,isUnplanned: null == isUnplanned ? _self.isUnplanned : isUnplanned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_close.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollIssue {

@JsonKey(fromJson: _code) PayrollCloseIssue get code;@JsonKey(fromJson: PayrollCloseLevel.fromValue) PayrollCloseLevel get level; int? get count;/// The days of the lessons nobody marked as held.
@JsonKey(fromJson: _days) List<DateTime> get dates;
/// Create a copy of PayrollIssue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollIssueCopyWith<PayrollIssue> get copyWith => _$PayrollIssueCopyWithImpl<PayrollIssue>(this as PayrollIssue, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollIssue;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollIssue&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.count, _this.count) || other.count == _this.count)&&const DeepCollectionEquality().equals(other.dates, _this.dates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollIssue;
  return Object.hash(runtimeType,_this.code,_this.level,_this.count,const DeepCollectionEquality().hash(_this.dates));
}

@override
String toString() {
  final _this = this as PayrollIssue;
  return 'PayrollIssue(code: ${_this.code}, level: ${_this.level}, count: ${_this.count}, dates: ${_this.dates})';
}


}

/// @nodoc
abstract mixin class $PayrollIssueCopyWith<$Res>  {
  factory $PayrollIssueCopyWith(PayrollIssue value, $Res Function(PayrollIssue) _then) = _$PayrollIssueCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _code) PayrollCloseIssue code,@JsonKey(fromJson: PayrollCloseLevel.fromValue) PayrollCloseLevel level, int? count,@JsonKey(fromJson: _days) List<DateTime> dates
});




}
/// @nodoc
class _$PayrollIssueCopyWithImpl<$Res>
    implements $PayrollIssueCopyWith<$Res> {
  _$PayrollIssueCopyWithImpl(this._self, this._then);

  final PayrollIssue _self;
  final $Res Function(PayrollIssue) _then;

/// Create a copy of PayrollIssue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? level = null,Object? count = freezed,Object? dates = null,}) {
  return _then(PayrollIssue(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as PayrollCloseIssue,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as PayrollCloseLevel,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,dates: null == dates ? _self.dates : dates // ignore: cast_nullable_to_non_nullable
as List<DateTime>,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollIssue].
extension PayrollIssuePatterns on PayrollIssue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollIssue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollIssue() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollIssue value)  $default,){
final _that = this;
switch (_that) {
case _PayrollIssue():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollIssue value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollIssue() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _code)  PayrollCloseIssue code, @JsonKey(fromJson: PayrollCloseLevel.fromValue)  PayrollCloseLevel level,  int? count, @JsonKey(fromJson: _days)  List<DateTime> dates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollIssue() when $default != null:
return $default(_that.code,_that.level,_that.count,_that.dates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _code)  PayrollCloseIssue code, @JsonKey(fromJson: PayrollCloseLevel.fromValue)  PayrollCloseLevel level,  int? count, @JsonKey(fromJson: _days)  List<DateTime> dates)  $default,) {final _that = this;
switch (_that) {
case _PayrollIssue():
return $default(_that.code,_that.level,_that.count,_that.dates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _code)  PayrollCloseIssue code, @JsonKey(fromJson: PayrollCloseLevel.fromValue)  PayrollCloseLevel level,  int? count, @JsonKey(fromJson: _days)  List<DateTime> dates)?  $default,) {final _that = this;
switch (_that) {
case _PayrollIssue() when $default != null:
return $default(_that.code,_that.level,_that.count,_that.dates);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollIssue implements PayrollIssue {
  const _PayrollIssue({@JsonKey(fromJson: _code) required this.code, @JsonKey(fromJson: PayrollCloseLevel.fromValue) required this.level, this.count, @JsonKey(fromJson: _days)  List<DateTime> dates = const <DateTime>[]}): _dates = dates;
  factory _PayrollIssue.fromJson(Map<String, dynamic> json) => _$PayrollIssueFromJson(json);

@override@JsonKey(fromJson: _code) final  PayrollCloseIssue code;
@override@JsonKey(fromJson: PayrollCloseLevel.fromValue) final  PayrollCloseLevel level;
@override final  int? count;
/// The days of the lessons nobody marked as held.
 final  List<DateTime> _dates;
/// The days of the lessons nobody marked as held.
@override@JsonKey(fromJson: _days) List<DateTime> get dates {
  if (_dates is EqualUnmodifiableListView) return _dates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dates);
}


/// Create a copy of PayrollIssue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollIssueCopyWith<_PayrollIssue> get copyWith => __$PayrollIssueCopyWithImpl<_PayrollIssue>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollIssue&&(identical(other.code, code) || other.code == code)&&(identical(other.level, level) || other.level == level)&&(identical(other.count, count) || other.count == count)&&const DeepCollectionEquality().equals(other.dates, _dates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,level,count,const DeepCollectionEquality().hash(_dates));
}

@override
String toString() {
    return 'PayrollIssue(code: $code, level: $level, count: $count, dates: $dates)';
}


}

/// @nodoc
abstract mixin class _$PayrollIssueCopyWith<$Res> implements $PayrollIssueCopyWith<$Res> {
  factory _$PayrollIssueCopyWith(_PayrollIssue value, $Res Function(_PayrollIssue) _then) = __$PayrollIssueCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _code) PayrollCloseIssue code,@JsonKey(fromJson: PayrollCloseLevel.fromValue) PayrollCloseLevel level, int? count,@JsonKey(fromJson: _days) List<DateTime> dates
});




}
/// @nodoc
class __$PayrollIssueCopyWithImpl<$Res>
    implements _$PayrollIssueCopyWith<$Res> {
  __$PayrollIssueCopyWithImpl(this._self, this._then);

  final _PayrollIssue _self;
  final $Res Function(_PayrollIssue) _then;

/// Create a copy of PayrollIssue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? level = null,Object? count = freezed,Object? dates = null,}) {
  return _then(_PayrollIssue(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as PayrollCloseIssue,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as PayrollCloseLevel,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,dates: null == dates ? _self._dates : dates // ignore: cast_nullable_to_non_nullable
as List<DateTime>,
  ));
}


}


/// @nodoc
mixin _$PayrollCloseRow {

/// `null`: nothing is calculated for the month yet.
 int? get recordId; int? get mentorId; int? get employeeUserId;@JsonKey(fromJson: trimmedString) String get fullName;@JsonKey(name: 'imagePath', fromJson: fileUrl) String? get imageUrl;/// `null`: no record yet.
@JsonKey(fromJson: _status) PayrollStatus? get status;@JsonKey(fromJson: PayrollCloseLevel.fromValue) PayrollCloseLevel get level;@JsonKey(fromJson: PayrollCloseAction.fromValue) PayrollCloseAction get nextAction; num get grossAmount; num get netAmount;/// [netAmount] in whole somoni (see `PayrollRecord.roundedNetAmount`).
 num? get roundedNetAmount;@JsonKey(readValue: _knownIssues) List<PayrollIssue> get issues;
/// Create a copy of PayrollCloseRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollCloseRowCopyWith<PayrollCloseRow> get copyWith => _$PayrollCloseRowCopyWithImpl<PayrollCloseRow>(this as PayrollCloseRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollCloseRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollCloseRow&&(identical(other.recordId, _this.recordId) || other.recordId == _this.recordId)&&(identical(other.mentorId, _this.mentorId) || other.mentorId == _this.mentorId)&&(identical(other.employeeUserId, _this.employeeUserId) || other.employeeUserId == _this.employeeUserId)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.nextAction, _this.nextAction) || other.nextAction == _this.nextAction)&&(identical(other.grossAmount, _this.grossAmount) || other.grossAmount == _this.grossAmount)&&(identical(other.netAmount, _this.netAmount) || other.netAmount == _this.netAmount)&&(identical(other.roundedNetAmount, _this.roundedNetAmount) || other.roundedNetAmount == _this.roundedNetAmount)&&const DeepCollectionEquality().equals(other.issues, _this.issues));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollCloseRow;
  return Object.hash(runtimeType,_this.recordId,_this.mentorId,_this.employeeUserId,_this.fullName,_this.imageUrl,_this.status,_this.level,_this.nextAction,_this.grossAmount,_this.netAmount,_this.roundedNetAmount,const DeepCollectionEquality().hash(_this.issues));
}

@override
String toString() {
  final _this = this as PayrollCloseRow;
  return 'PayrollCloseRow(recordId: ${_this.recordId}, mentorId: ${_this.mentorId}, employeeUserId: ${_this.employeeUserId}, fullName: ${_this.fullName}, imageUrl: ${_this.imageUrl}, status: ${_this.status}, level: ${_this.level}, nextAction: ${_this.nextAction}, grossAmount: ${_this.grossAmount}, netAmount: ${_this.netAmount}, roundedNetAmount: ${_this.roundedNetAmount}, issues: ${_this.issues})';
}


}

/// @nodoc
abstract mixin class $PayrollCloseRowCopyWith<$Res>  {
  factory $PayrollCloseRowCopyWith(PayrollCloseRow value, $Res Function(PayrollCloseRow) _then) = _$PayrollCloseRowCopyWithImpl;
@useResult
$Res call({
 int? recordId, int? mentorId, int? employeeUserId,@JsonKey(fromJson: trimmedString) String fullName,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(fromJson: _status) PayrollStatus? status,@JsonKey(fromJson: PayrollCloseLevel.fromValue) PayrollCloseLevel level,@JsonKey(fromJson: PayrollCloseAction.fromValue) PayrollCloseAction nextAction, num grossAmount, num netAmount, num? roundedNetAmount,@JsonKey(readValue: _knownIssues) List<PayrollIssue> issues
});




}
/// @nodoc
class _$PayrollCloseRowCopyWithImpl<$Res>
    implements $PayrollCloseRowCopyWith<$Res> {
  _$PayrollCloseRowCopyWithImpl(this._self, this._then);

  final PayrollCloseRow _self;
  final $Res Function(PayrollCloseRow) _then;

/// Create a copy of PayrollCloseRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? recordId = freezed,Object? mentorId = freezed,Object? employeeUserId = freezed,Object? fullName = null,Object? imageUrl = freezed,Object? status = freezed,Object? level = null,Object? nextAction = null,Object? grossAmount = null,Object? netAmount = null,Object? roundedNetAmount = freezed,Object? issues = null,}) {
  return _then(PayrollCloseRow(
recordId: freezed == recordId ? _self.recordId : recordId // ignore: cast_nullable_to_non_nullable
as int?,mentorId: freezed == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int?,employeeUserId: freezed == employeeUserId ? _self.employeeUserId : employeeUserId // ignore: cast_nullable_to_non_nullable
as int?,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PayrollStatus?,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as PayrollCloseLevel,nextAction: null == nextAction ? _self.nextAction : nextAction // ignore: cast_nullable_to_non_nullable
as PayrollCloseAction,grossAmount: null == grossAmount ? _self.grossAmount : grossAmount // ignore: cast_nullable_to_non_nullable
as num,netAmount: null == netAmount ? _self.netAmount : netAmount // ignore: cast_nullable_to_non_nullable
as num,roundedNetAmount: freezed == roundedNetAmount ? _self.roundedNetAmount : roundedNetAmount // ignore: cast_nullable_to_non_nullable
as num?,issues: null == issues ? _self.issues : issues // ignore: cast_nullable_to_non_nullable
as List<PayrollIssue>,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollCloseRow].
extension PayrollCloseRowPatterns on PayrollCloseRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollCloseRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollCloseRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollCloseRow value)  $default,){
final _that = this;
switch (_that) {
case _PayrollCloseRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollCloseRow value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollCloseRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? recordId,  int? mentorId,  int? employeeUserId, @JsonKey(fromJson: trimmedString)  String fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: _status)  PayrollStatus? status, @JsonKey(fromJson: PayrollCloseLevel.fromValue)  PayrollCloseLevel level, @JsonKey(fromJson: PayrollCloseAction.fromValue)  PayrollCloseAction nextAction,  num grossAmount,  num netAmount,  num? roundedNetAmount, @JsonKey(readValue: _knownIssues)  List<PayrollIssue> issues)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollCloseRow() when $default != null:
return $default(_that.recordId,_that.mentorId,_that.employeeUserId,_that.fullName,_that.imageUrl,_that.status,_that.level,_that.nextAction,_that.grossAmount,_that.netAmount,_that.roundedNetAmount,_that.issues);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? recordId,  int? mentorId,  int? employeeUserId, @JsonKey(fromJson: trimmedString)  String fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: _status)  PayrollStatus? status, @JsonKey(fromJson: PayrollCloseLevel.fromValue)  PayrollCloseLevel level, @JsonKey(fromJson: PayrollCloseAction.fromValue)  PayrollCloseAction nextAction,  num grossAmount,  num netAmount,  num? roundedNetAmount, @JsonKey(readValue: _knownIssues)  List<PayrollIssue> issues)  $default,) {final _that = this;
switch (_that) {
case _PayrollCloseRow():
return $default(_that.recordId,_that.mentorId,_that.employeeUserId,_that.fullName,_that.imageUrl,_that.status,_that.level,_that.nextAction,_that.grossAmount,_that.netAmount,_that.roundedNetAmount,_that.issues);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? recordId,  int? mentorId,  int? employeeUserId, @JsonKey(fromJson: trimmedString)  String fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl)  String? imageUrl, @JsonKey(fromJson: _status)  PayrollStatus? status, @JsonKey(fromJson: PayrollCloseLevel.fromValue)  PayrollCloseLevel level, @JsonKey(fromJson: PayrollCloseAction.fromValue)  PayrollCloseAction nextAction,  num grossAmount,  num netAmount,  num? roundedNetAmount, @JsonKey(readValue: _knownIssues)  List<PayrollIssue> issues)?  $default,) {final _that = this;
switch (_that) {
case _PayrollCloseRow() when $default != null:
return $default(_that.recordId,_that.mentorId,_that.employeeUserId,_that.fullName,_that.imageUrl,_that.status,_that.level,_that.nextAction,_that.grossAmount,_that.netAmount,_that.roundedNetAmount,_that.issues);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollCloseRow extends PayrollCloseRow {
  const _PayrollCloseRow({this.recordId, this.mentorId, this.employeeUserId, @JsonKey(fromJson: trimmedString) required this.fullName, @JsonKey(name: 'imagePath', fromJson: fileUrl) this.imageUrl, @JsonKey(fromJson: _status) this.status, @JsonKey(fromJson: PayrollCloseLevel.fromValue) required this.level, @JsonKey(fromJson: PayrollCloseAction.fromValue) required this.nextAction, this.grossAmount = 0, this.netAmount = 0, this.roundedNetAmount, @JsonKey(readValue: _knownIssues)  List<PayrollIssue> issues = const <PayrollIssue>[]}): _issues = issues,super._();
  factory _PayrollCloseRow.fromJson(Map<String, dynamic> json) => _$PayrollCloseRowFromJson(json);

/// `null`: nothing is calculated for the month yet.
@override final  int? recordId;
@override final  int? mentorId;
@override final  int? employeeUserId;
@override@JsonKey(fromJson: trimmedString) final  String fullName;
@override@JsonKey(name: 'imagePath', fromJson: fileUrl) final  String? imageUrl;
/// `null`: no record yet.
@override@JsonKey(fromJson: _status) final  PayrollStatus? status;
@override@JsonKey(fromJson: PayrollCloseLevel.fromValue) final  PayrollCloseLevel level;
@override@JsonKey(fromJson: PayrollCloseAction.fromValue) final  PayrollCloseAction nextAction;
@override@JsonKey() final  num grossAmount;
@override@JsonKey() final  num netAmount;
/// [netAmount] in whole somoni (see `PayrollRecord.roundedNetAmount`).
@override final  num? roundedNetAmount;
 final  List<PayrollIssue> _issues;
@override@JsonKey(readValue: _knownIssues) List<PayrollIssue> get issues {
  if (_issues is EqualUnmodifiableListView) return _issues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_issues);
}


/// Create a copy of PayrollCloseRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollCloseRowCopyWith<_PayrollCloseRow> get copyWith => __$PayrollCloseRowCopyWithImpl<_PayrollCloseRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollCloseRow&&(identical(other.recordId, recordId) || other.recordId == recordId)&&(identical(other.mentorId, mentorId) || other.mentorId == mentorId)&&(identical(other.employeeUserId, employeeUserId) || other.employeeUserId == employeeUserId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.status, status) || other.status == status)&&(identical(other.level, level) || other.level == level)&&(identical(other.nextAction, nextAction) || other.nextAction == nextAction)&&(identical(other.grossAmount, grossAmount) || other.grossAmount == grossAmount)&&(identical(other.netAmount, netAmount) || other.netAmount == netAmount)&&(identical(other.roundedNetAmount, roundedNetAmount) || other.roundedNetAmount == roundedNetAmount)&&const DeepCollectionEquality().equals(other.issues, _issues));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,recordId,mentorId,employeeUserId,fullName,imageUrl,status,level,nextAction,grossAmount,netAmount,roundedNetAmount,const DeepCollectionEquality().hash(_issues));
}

@override
String toString() {
    return 'PayrollCloseRow(recordId: $recordId, mentorId: $mentorId, employeeUserId: $employeeUserId, fullName: $fullName, imageUrl: $imageUrl, status: $status, level: $level, nextAction: $nextAction, grossAmount: $grossAmount, netAmount: $netAmount, roundedNetAmount: $roundedNetAmount, issues: $issues)';
}


}

/// @nodoc
abstract mixin class _$PayrollCloseRowCopyWith<$Res> implements $PayrollCloseRowCopyWith<$Res> {
  factory _$PayrollCloseRowCopyWith(_PayrollCloseRow value, $Res Function(_PayrollCloseRow) _then) = __$PayrollCloseRowCopyWithImpl;
@override @useResult
$Res call({
 int? recordId, int? mentorId, int? employeeUserId,@JsonKey(fromJson: trimmedString) String fullName,@JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,@JsonKey(fromJson: _status) PayrollStatus? status,@JsonKey(fromJson: PayrollCloseLevel.fromValue) PayrollCloseLevel level,@JsonKey(fromJson: PayrollCloseAction.fromValue) PayrollCloseAction nextAction, num grossAmount, num netAmount, num? roundedNetAmount,@JsonKey(readValue: _knownIssues) List<PayrollIssue> issues
});




}
/// @nodoc
class __$PayrollCloseRowCopyWithImpl<$Res>
    implements _$PayrollCloseRowCopyWith<$Res> {
  __$PayrollCloseRowCopyWithImpl(this._self, this._then);

  final _PayrollCloseRow _self;
  final $Res Function(_PayrollCloseRow) _then;

/// Create a copy of PayrollCloseRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? recordId = freezed,Object? mentorId = freezed,Object? employeeUserId = freezed,Object? fullName = null,Object? imageUrl = freezed,Object? status = freezed,Object? level = null,Object? nextAction = null,Object? grossAmount = null,Object? netAmount = null,Object? roundedNetAmount = freezed,Object? issues = null,}) {
  return _then(_PayrollCloseRow(
recordId: freezed == recordId ? _self.recordId : recordId // ignore: cast_nullable_to_non_nullable
as int?,mentorId: freezed == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int?,employeeUserId: freezed == employeeUserId ? _self.employeeUserId : employeeUserId // ignore: cast_nullable_to_non_nullable
as int?,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PayrollStatus?,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as PayrollCloseLevel,nextAction: null == nextAction ? _self.nextAction : nextAction // ignore: cast_nullable_to_non_nullable
as PayrollCloseAction,grossAmount: null == grossAmount ? _self.grossAmount : grossAmount // ignore: cast_nullable_to_non_nullable
as num,netAmount: null == netAmount ? _self.netAmount : netAmount // ignore: cast_nullable_to_non_nullable
as num,roundedNetAmount: freezed == roundedNetAmount ? _self.roundedNetAmount : roundedNetAmount // ignore: cast_nullable_to_non_nullable
as num?,issues: null == issues ? _self._issues : issues // ignore: cast_nullable_to_non_nullable
as List<PayrollIssue>,
  ));
}


}


/// @nodoc
mixin _$PayrollCloseTotals {

 int get staffCount; int get notCalculatedCount; int get calculatedCount; int get approvedCount; int get paidCount;/// To be approved.
 num get calculatedNetAmount;/// Left to pay.
 num get approvedNetAmount; num get paidNetAmount; num get totalNetAmount;/// The sum of the calculated rows' `roundedNetAmount`; `null` from an older server.
 num? get calculatedRoundedNetAmount;
/// Create a copy of PayrollCloseTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollCloseTotalsCopyWith<PayrollCloseTotals> get copyWith => _$PayrollCloseTotalsCopyWithImpl<PayrollCloseTotals>(this as PayrollCloseTotals, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollCloseTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollCloseTotals&&(identical(other.staffCount, _this.staffCount) || other.staffCount == _this.staffCount)&&(identical(other.notCalculatedCount, _this.notCalculatedCount) || other.notCalculatedCount == _this.notCalculatedCount)&&(identical(other.calculatedCount, _this.calculatedCount) || other.calculatedCount == _this.calculatedCount)&&(identical(other.approvedCount, _this.approvedCount) || other.approvedCount == _this.approvedCount)&&(identical(other.paidCount, _this.paidCount) || other.paidCount == _this.paidCount)&&(identical(other.calculatedNetAmount, _this.calculatedNetAmount) || other.calculatedNetAmount == _this.calculatedNetAmount)&&(identical(other.approvedNetAmount, _this.approvedNetAmount) || other.approvedNetAmount == _this.approvedNetAmount)&&(identical(other.paidNetAmount, _this.paidNetAmount) || other.paidNetAmount == _this.paidNetAmount)&&(identical(other.totalNetAmount, _this.totalNetAmount) || other.totalNetAmount == _this.totalNetAmount)&&(identical(other.calculatedRoundedNetAmount, _this.calculatedRoundedNetAmount) || other.calculatedRoundedNetAmount == _this.calculatedRoundedNetAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollCloseTotals;
  return Object.hash(runtimeType,_this.staffCount,_this.notCalculatedCount,_this.calculatedCount,_this.approvedCount,_this.paidCount,_this.calculatedNetAmount,_this.approvedNetAmount,_this.paidNetAmount,_this.totalNetAmount,_this.calculatedRoundedNetAmount);
}

@override
String toString() {
  final _this = this as PayrollCloseTotals;
  return 'PayrollCloseTotals(staffCount: ${_this.staffCount}, notCalculatedCount: ${_this.notCalculatedCount}, calculatedCount: ${_this.calculatedCount}, approvedCount: ${_this.approvedCount}, paidCount: ${_this.paidCount}, calculatedNetAmount: ${_this.calculatedNetAmount}, approvedNetAmount: ${_this.approvedNetAmount}, paidNetAmount: ${_this.paidNetAmount}, totalNetAmount: ${_this.totalNetAmount}, calculatedRoundedNetAmount: ${_this.calculatedRoundedNetAmount})';
}


}

/// @nodoc
abstract mixin class $PayrollCloseTotalsCopyWith<$Res>  {
  factory $PayrollCloseTotalsCopyWith(PayrollCloseTotals value, $Res Function(PayrollCloseTotals) _then) = _$PayrollCloseTotalsCopyWithImpl;
@useResult
$Res call({
 int staffCount, int notCalculatedCount, int calculatedCount, int approvedCount, int paidCount, num calculatedNetAmount, num approvedNetAmount, num paidNetAmount, num totalNetAmount, num? calculatedRoundedNetAmount
});




}
/// @nodoc
class _$PayrollCloseTotalsCopyWithImpl<$Res>
    implements $PayrollCloseTotalsCopyWith<$Res> {
  _$PayrollCloseTotalsCopyWithImpl(this._self, this._then);

  final PayrollCloseTotals _self;
  final $Res Function(PayrollCloseTotals) _then;

/// Create a copy of PayrollCloseTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? staffCount = null,Object? notCalculatedCount = null,Object? calculatedCount = null,Object? approvedCount = null,Object? paidCount = null,Object? calculatedNetAmount = null,Object? approvedNetAmount = null,Object? paidNetAmount = null,Object? totalNetAmount = null,Object? calculatedRoundedNetAmount = freezed,}) {
  return _then(PayrollCloseTotals(
staffCount: null == staffCount ? _self.staffCount : staffCount // ignore: cast_nullable_to_non_nullable
as int,notCalculatedCount: null == notCalculatedCount ? _self.notCalculatedCount : notCalculatedCount // ignore: cast_nullable_to_non_nullable
as int,calculatedCount: null == calculatedCount ? _self.calculatedCount : calculatedCount // ignore: cast_nullable_to_non_nullable
as int,approvedCount: null == approvedCount ? _self.approvedCount : approvedCount // ignore: cast_nullable_to_non_nullable
as int,paidCount: null == paidCount ? _self.paidCount : paidCount // ignore: cast_nullable_to_non_nullable
as int,calculatedNetAmount: null == calculatedNetAmount ? _self.calculatedNetAmount : calculatedNetAmount // ignore: cast_nullable_to_non_nullable
as num,approvedNetAmount: null == approvedNetAmount ? _self.approvedNetAmount : approvedNetAmount // ignore: cast_nullable_to_non_nullable
as num,paidNetAmount: null == paidNetAmount ? _self.paidNetAmount : paidNetAmount // ignore: cast_nullable_to_non_nullable
as num,totalNetAmount: null == totalNetAmount ? _self.totalNetAmount : totalNetAmount // ignore: cast_nullable_to_non_nullable
as num,calculatedRoundedNetAmount: freezed == calculatedRoundedNetAmount ? _self.calculatedRoundedNetAmount : calculatedRoundedNetAmount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollCloseTotals].
extension PayrollCloseTotalsPatterns on PayrollCloseTotals {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollCloseTotals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollCloseTotals() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollCloseTotals value)  $default,){
final _that = this;
switch (_that) {
case _PayrollCloseTotals():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollCloseTotals value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollCloseTotals() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int staffCount,  int notCalculatedCount,  int calculatedCount,  int approvedCount,  int paidCount,  num calculatedNetAmount,  num approvedNetAmount,  num paidNetAmount,  num totalNetAmount,  num? calculatedRoundedNetAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollCloseTotals() when $default != null:
return $default(_that.staffCount,_that.notCalculatedCount,_that.calculatedCount,_that.approvedCount,_that.paidCount,_that.calculatedNetAmount,_that.approvedNetAmount,_that.paidNetAmount,_that.totalNetAmount,_that.calculatedRoundedNetAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int staffCount,  int notCalculatedCount,  int calculatedCount,  int approvedCount,  int paidCount,  num calculatedNetAmount,  num approvedNetAmount,  num paidNetAmount,  num totalNetAmount,  num? calculatedRoundedNetAmount)  $default,) {final _that = this;
switch (_that) {
case _PayrollCloseTotals():
return $default(_that.staffCount,_that.notCalculatedCount,_that.calculatedCount,_that.approvedCount,_that.paidCount,_that.calculatedNetAmount,_that.approvedNetAmount,_that.paidNetAmount,_that.totalNetAmount,_that.calculatedRoundedNetAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int staffCount,  int notCalculatedCount,  int calculatedCount,  int approvedCount,  int paidCount,  num calculatedNetAmount,  num approvedNetAmount,  num paidNetAmount,  num totalNetAmount,  num? calculatedRoundedNetAmount)?  $default,) {final _that = this;
switch (_that) {
case _PayrollCloseTotals() when $default != null:
return $default(_that.staffCount,_that.notCalculatedCount,_that.calculatedCount,_that.approvedCount,_that.paidCount,_that.calculatedNetAmount,_that.approvedNetAmount,_that.paidNetAmount,_that.totalNetAmount,_that.calculatedRoundedNetAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollCloseTotals implements PayrollCloseTotals {
  const _PayrollCloseTotals({this.staffCount = 0, this.notCalculatedCount = 0, this.calculatedCount = 0, this.approvedCount = 0, this.paidCount = 0, this.calculatedNetAmount = 0, this.approvedNetAmount = 0, this.paidNetAmount = 0, this.totalNetAmount = 0, this.calculatedRoundedNetAmount});
  factory _PayrollCloseTotals.fromJson(Map<String, dynamic> json) => _$PayrollCloseTotalsFromJson(json);

@override@JsonKey() final  int staffCount;
@override@JsonKey() final  int notCalculatedCount;
@override@JsonKey() final  int calculatedCount;
@override@JsonKey() final  int approvedCount;
@override@JsonKey() final  int paidCount;
/// To be approved.
@override@JsonKey() final  num calculatedNetAmount;
/// Left to pay.
@override@JsonKey() final  num approvedNetAmount;
@override@JsonKey() final  num paidNetAmount;
@override@JsonKey() final  num totalNetAmount;
/// The sum of the calculated rows' `roundedNetAmount`; `null` from an older server.
@override final  num? calculatedRoundedNetAmount;

/// Create a copy of PayrollCloseTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollCloseTotalsCopyWith<_PayrollCloseTotals> get copyWith => __$PayrollCloseTotalsCopyWithImpl<_PayrollCloseTotals>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollCloseTotals&&(identical(other.staffCount, staffCount) || other.staffCount == staffCount)&&(identical(other.notCalculatedCount, notCalculatedCount) || other.notCalculatedCount == notCalculatedCount)&&(identical(other.calculatedCount, calculatedCount) || other.calculatedCount == calculatedCount)&&(identical(other.approvedCount, approvedCount) || other.approvedCount == approvedCount)&&(identical(other.paidCount, paidCount) || other.paidCount == paidCount)&&(identical(other.calculatedNetAmount, calculatedNetAmount) || other.calculatedNetAmount == calculatedNetAmount)&&(identical(other.approvedNetAmount, approvedNetAmount) || other.approvedNetAmount == approvedNetAmount)&&(identical(other.paidNetAmount, paidNetAmount) || other.paidNetAmount == paidNetAmount)&&(identical(other.totalNetAmount, totalNetAmount) || other.totalNetAmount == totalNetAmount)&&(identical(other.calculatedRoundedNetAmount, calculatedRoundedNetAmount) || other.calculatedRoundedNetAmount == calculatedRoundedNetAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,staffCount,notCalculatedCount,calculatedCount,approvedCount,paidCount,calculatedNetAmount,approvedNetAmount,paidNetAmount,totalNetAmount,calculatedRoundedNetAmount);
}

@override
String toString() {
    return 'PayrollCloseTotals(staffCount: $staffCount, notCalculatedCount: $notCalculatedCount, calculatedCount: $calculatedCount, approvedCount: $approvedCount, paidCount: $paidCount, calculatedNetAmount: $calculatedNetAmount, approvedNetAmount: $approvedNetAmount, paidNetAmount: $paidNetAmount, totalNetAmount: $totalNetAmount, calculatedRoundedNetAmount: $calculatedRoundedNetAmount)';
}


}

/// @nodoc
abstract mixin class _$PayrollCloseTotalsCopyWith<$Res> implements $PayrollCloseTotalsCopyWith<$Res> {
  factory _$PayrollCloseTotalsCopyWith(_PayrollCloseTotals value, $Res Function(_PayrollCloseTotals) _then) = __$PayrollCloseTotalsCopyWithImpl;
@override @useResult
$Res call({
 int staffCount, int notCalculatedCount, int calculatedCount, int approvedCount, int paidCount, num calculatedNetAmount, num approvedNetAmount, num paidNetAmount, num totalNetAmount, num? calculatedRoundedNetAmount
});




}
/// @nodoc
class __$PayrollCloseTotalsCopyWithImpl<$Res>
    implements _$PayrollCloseTotalsCopyWith<$Res> {
  __$PayrollCloseTotalsCopyWithImpl(this._self, this._then);

  final _PayrollCloseTotals _self;
  final $Res Function(_PayrollCloseTotals) _then;

/// Create a copy of PayrollCloseTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? staffCount = null,Object? notCalculatedCount = null,Object? calculatedCount = null,Object? approvedCount = null,Object? paidCount = null,Object? calculatedNetAmount = null,Object? approvedNetAmount = null,Object? paidNetAmount = null,Object? totalNetAmount = null,Object? calculatedRoundedNetAmount = freezed,}) {
  return _then(_PayrollCloseTotals(
staffCount: null == staffCount ? _self.staffCount : staffCount // ignore: cast_nullable_to_non_nullable
as int,notCalculatedCount: null == notCalculatedCount ? _self.notCalculatedCount : notCalculatedCount // ignore: cast_nullable_to_non_nullable
as int,calculatedCount: null == calculatedCount ? _self.calculatedCount : calculatedCount // ignore: cast_nullable_to_non_nullable
as int,approvedCount: null == approvedCount ? _self.approvedCount : approvedCount // ignore: cast_nullable_to_non_nullable
as int,paidCount: null == paidCount ? _self.paidCount : paidCount // ignore: cast_nullable_to_non_nullable
as int,calculatedNetAmount: null == calculatedNetAmount ? _self.calculatedNetAmount : calculatedNetAmount // ignore: cast_nullable_to_non_nullable
as num,approvedNetAmount: null == approvedNetAmount ? _self.approvedNetAmount : approvedNetAmount // ignore: cast_nullable_to_non_nullable
as num,paidNetAmount: null == paidNetAmount ? _self.paidNetAmount : paidNetAmount // ignore: cast_nullable_to_non_nullable
as num,totalNetAmount: null == totalNetAmount ? _self.totalNetAmount : totalNetAmount // ignore: cast_nullable_to_non_nullable
as num,calculatedRoundedNetAmount: freezed == calculatedRoundedNetAmount ? _self.calculatedRoundedNetAmount : calculatedRoundedNetAmount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}


/// @nodoc
mixin _$PayrollMonthClose {

/// Everyone of the month is paid (`false` for a month without people).
 bool get isClosed; PayrollCloseTotals get totals;@JsonKey(readValue: objectList) List<PayrollCloseRow> get rows;@JsonKey(readValue: objectList) List<PayrollUnpaidMentor> get mentorsWithoutContract;
/// Create a copy of PayrollMonthClose
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollMonthCloseCopyWith<PayrollMonthClose> get copyWith => _$PayrollMonthCloseCopyWithImpl<PayrollMonthClose>(this as PayrollMonthClose, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollMonthClose;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollMonthClose&&(identical(other.isClosed, _this.isClosed) || other.isClosed == _this.isClosed)&&(identical(other.totals, _this.totals) || other.totals == _this.totals)&&const DeepCollectionEquality().equals(other.rows, _this.rows)&&const DeepCollectionEquality().equals(other.mentorsWithoutContract, _this.mentorsWithoutContract));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollMonthClose;
  return Object.hash(runtimeType,_this.isClosed,_this.totals,const DeepCollectionEquality().hash(_this.rows),const DeepCollectionEquality().hash(_this.mentorsWithoutContract));
}

@override
String toString() {
  final _this = this as PayrollMonthClose;
  return 'PayrollMonthClose(isClosed: ${_this.isClosed}, totals: ${_this.totals}, rows: ${_this.rows}, mentorsWithoutContract: ${_this.mentorsWithoutContract})';
}


}

/// @nodoc
abstract mixin class $PayrollMonthCloseCopyWith<$Res>  {
  factory $PayrollMonthCloseCopyWith(PayrollMonthClose value, $Res Function(PayrollMonthClose) _then) = _$PayrollMonthCloseCopyWithImpl;
@useResult
$Res call({
 bool isClosed, PayrollCloseTotals totals,@JsonKey(readValue: objectList) List<PayrollCloseRow> rows,@JsonKey(readValue: objectList) List<PayrollUnpaidMentor> mentorsWithoutContract
});


$PayrollCloseTotalsCopyWith<$Res> get totals;

}
/// @nodoc
class _$PayrollMonthCloseCopyWithImpl<$Res>
    implements $PayrollMonthCloseCopyWith<$Res> {
  _$PayrollMonthCloseCopyWithImpl(this._self, this._then);

  final PayrollMonthClose _self;
  final $Res Function(PayrollMonthClose) _then;

/// Create a copy of PayrollMonthClose
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isClosed = null,Object? totals = null,Object? rows = null,Object? mentorsWithoutContract = null,}) {
  return _then(PayrollMonthClose(
isClosed: null == isClosed ? _self.isClosed : isClosed // ignore: cast_nullable_to_non_nullable
as bool,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as PayrollCloseTotals,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<PayrollCloseRow>,mentorsWithoutContract: null == mentorsWithoutContract ? _self.mentorsWithoutContract : mentorsWithoutContract // ignore: cast_nullable_to_non_nullable
as List<PayrollUnpaidMentor>,
  ));
}
/// Create a copy of PayrollMonthClose
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayrollCloseTotalsCopyWith<$Res> get totals {
  
  return $PayrollCloseTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}


/// Adds pattern-matching-related methods to [PayrollMonthClose].
extension PayrollMonthClosePatterns on PayrollMonthClose {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollMonthClose value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollMonthClose() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollMonthClose value)  $default,){
final _that = this;
switch (_that) {
case _PayrollMonthClose():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollMonthClose value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollMonthClose() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isClosed,  PayrollCloseTotals totals, @JsonKey(readValue: objectList)  List<PayrollCloseRow> rows, @JsonKey(readValue: objectList)  List<PayrollUnpaidMentor> mentorsWithoutContract)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollMonthClose() when $default != null:
return $default(_that.isClosed,_that.totals,_that.rows,_that.mentorsWithoutContract);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isClosed,  PayrollCloseTotals totals, @JsonKey(readValue: objectList)  List<PayrollCloseRow> rows, @JsonKey(readValue: objectList)  List<PayrollUnpaidMentor> mentorsWithoutContract)  $default,) {final _that = this;
switch (_that) {
case _PayrollMonthClose():
return $default(_that.isClosed,_that.totals,_that.rows,_that.mentorsWithoutContract);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isClosed,  PayrollCloseTotals totals, @JsonKey(readValue: objectList)  List<PayrollCloseRow> rows, @JsonKey(readValue: objectList)  List<PayrollUnpaidMentor> mentorsWithoutContract)?  $default,) {final _that = this;
switch (_that) {
case _PayrollMonthClose() when $default != null:
return $default(_that.isClosed,_that.totals,_that.rows,_that.mentorsWithoutContract);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollMonthClose implements PayrollMonthClose {
  const _PayrollMonthClose({this.isClosed = false, this.totals = const PayrollCloseTotals(), @JsonKey(readValue: objectList)  List<PayrollCloseRow> rows = const <PayrollCloseRow>[], @JsonKey(readValue: objectList)  List<PayrollUnpaidMentor> mentorsWithoutContract = const <PayrollUnpaidMentor>[]}): _rows = rows,_mentorsWithoutContract = mentorsWithoutContract;
  factory _PayrollMonthClose.fromJson(Map<String, dynamic> json) => _$PayrollMonthCloseFromJson(json);

/// Everyone of the month is paid (`false` for a month without people).
@override@JsonKey() final  bool isClosed;
@override@JsonKey() final  PayrollCloseTotals totals;
 final  List<PayrollCloseRow> _rows;
@override@JsonKey(readValue: objectList) List<PayrollCloseRow> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}

 final  List<PayrollUnpaidMentor> _mentorsWithoutContract;
@override@JsonKey(readValue: objectList) List<PayrollUnpaidMentor> get mentorsWithoutContract {
  if (_mentorsWithoutContract is EqualUnmodifiableListView) return _mentorsWithoutContract;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mentorsWithoutContract);
}


/// Create a copy of PayrollMonthClose
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollMonthCloseCopyWith<_PayrollMonthClose> get copyWith => __$PayrollMonthCloseCopyWithImpl<_PayrollMonthClose>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollMonthClose&&(identical(other.isClosed, isClosed) || other.isClosed == isClosed)&&(identical(other.totals, totals) || other.totals == totals)&&const DeepCollectionEquality().equals(other.rows, _rows)&&const DeepCollectionEquality().equals(other.mentorsWithoutContract, _mentorsWithoutContract));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,isClosed,totals,const DeepCollectionEquality().hash(_rows),const DeepCollectionEquality().hash(_mentorsWithoutContract));
}

@override
String toString() {
    return 'PayrollMonthClose(isClosed: $isClosed, totals: $totals, rows: $rows, mentorsWithoutContract: $mentorsWithoutContract)';
}


}

/// @nodoc
abstract mixin class _$PayrollMonthCloseCopyWith<$Res> implements $PayrollMonthCloseCopyWith<$Res> {
  factory _$PayrollMonthCloseCopyWith(_PayrollMonthClose value, $Res Function(_PayrollMonthClose) _then) = __$PayrollMonthCloseCopyWithImpl;
@override @useResult
$Res call({
 bool isClosed, PayrollCloseTotals totals,@JsonKey(readValue: objectList) List<PayrollCloseRow> rows,@JsonKey(readValue: objectList) List<PayrollUnpaidMentor> mentorsWithoutContract
});


@override $PayrollCloseTotalsCopyWith<$Res> get totals;

}
/// @nodoc
class __$PayrollMonthCloseCopyWithImpl<$Res>
    implements _$PayrollMonthCloseCopyWith<$Res> {
  __$PayrollMonthCloseCopyWithImpl(this._self, this._then);

  final _PayrollMonthClose _self;
  final $Res Function(_PayrollMonthClose) _then;

/// Create a copy of PayrollMonthClose
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isClosed = null,Object? totals = null,Object? rows = null,Object? mentorsWithoutContract = null,}) {
  return _then(_PayrollMonthClose(
isClosed: null == isClosed ? _self.isClosed : isClosed // ignore: cast_nullable_to_non_nullable
as bool,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as PayrollCloseTotals,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<PayrollCloseRow>,mentorsWithoutContract: null == mentorsWithoutContract ? _self._mentorsWithoutContract : mentorsWithoutContract // ignore: cast_nullable_to_non_nullable
as List<PayrollUnpaidMentor>,
  ));
}

/// Create a copy of PayrollMonthClose
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayrollCloseTotalsCopyWith<$Res> get totals {
  
  return $PayrollCloseTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}

// dart format on

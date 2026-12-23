// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_month_grid.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalCell {

/// The cell's own id: what `PATCH /api/Journal/entry/{id}` needs. Never shown.
@JsonKey(name: 'id', defaultValue: 0) int get entryId;@JsonKey(defaultValue: 0) int get lessonId;/// `null`: not marked yet.
@JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue) AttendanceStatus? get attendance;/// `null`: no grade. The month payload sends `0` for that, and `0` is not a grade here.
@JsonKey(fromJson: journalPoints) double? get grade;@JsonKey(fromJson: journalPoints) double? get bonusPoints;@JsonKey(fromJson: journalText) String? get comment;@JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue) CommentCategory? get category;/// Who marked the cell last, and when.
@JsonKey(fromJson: AuditStamp.tryParse) AuditStamp? get audit;
/// Create a copy of JournalCell
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalCellCopyWith<JournalCell> get copyWith => _$JournalCellCopyWithImpl<JournalCell>(this as JournalCell, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JournalCell;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalCell&&(identical(other.entryId, _this.entryId) || other.entryId == _this.entryId)&&(identical(other.lessonId, _this.lessonId) || other.lessonId == _this.lessonId)&&(identical(other.attendance, _this.attendance) || other.attendance == _this.attendance)&&(identical(other.grade, _this.grade) || other.grade == _this.grade)&&(identical(other.bonusPoints, _this.bonusPoints) || other.bonusPoints == _this.bonusPoints)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.audit, _this.audit) || other.audit == _this.audit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalCell;
  return Object.hash(runtimeType,_this.entryId,_this.lessonId,_this.attendance,_this.grade,_this.bonusPoints,_this.comment,_this.category,_this.audit);
}

@override
String toString() {
  final _this = this as JournalCell;
  return 'JournalCell(entryId: ${_this.entryId}, lessonId: ${_this.lessonId}, attendance: ${_this.attendance}, grade: ${_this.grade}, bonusPoints: ${_this.bonusPoints}, comment: ${_this.comment}, category: ${_this.category}, audit: ${_this.audit})';
}


}

/// @nodoc
abstract mixin class $JournalCellCopyWith<$Res>  {
  factory $JournalCellCopyWith(JournalCell value, $Res Function(JournalCell) _then) = _$JournalCellCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id', defaultValue: 0) int entryId,@JsonKey(defaultValue: 0) int lessonId,@JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue) AttendanceStatus? attendance,@JsonKey(fromJson: journalPoints) double? grade,@JsonKey(fromJson: journalPoints) double? bonusPoints,@JsonKey(fromJson: journalText) String? comment,@JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue) CommentCategory? category,@JsonKey(fromJson: AuditStamp.tryParse) AuditStamp? audit
});


$AuditStampCopyWith<$Res>? get audit;

}
/// @nodoc
class _$JournalCellCopyWithImpl<$Res>
    implements $JournalCellCopyWith<$Res> {
  _$JournalCellCopyWithImpl(this._self, this._then);

  final JournalCell _self;
  final $Res Function(JournalCell) _then;

/// Create a copy of JournalCell
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entryId = null,Object? lessonId = null,Object? attendance = freezed,Object? grade = freezed,Object? bonusPoints = freezed,Object? comment = freezed,Object? category = freezed,Object? audit = freezed,}) {
  return _then(JournalCell(
entryId: null == entryId ? _self.entryId : entryId // ignore: cast_nullable_to_non_nullable
as int,lessonId: null == lessonId ? _self.lessonId : lessonId // ignore: cast_nullable_to_non_nullable
as int,attendance: freezed == attendance ? _self.attendance : attendance // ignore: cast_nullable_to_non_nullable
as AttendanceStatus?,grade: freezed == grade ? _self.grade : grade // ignore: cast_nullable_to_non_nullable
as double?,bonusPoints: freezed == bonusPoints ? _self.bonusPoints : bonusPoints // ignore: cast_nullable_to_non_nullable
as double?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CommentCategory?,audit: freezed == audit ? _self.audit : audit // ignore: cast_nullable_to_non_nullable
as AuditStamp?,
  ));
}
/// Create a copy of JournalCell
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuditStampCopyWith<$Res>? get audit {
    if (_self.audit == null) {
    return null;
  }

  return $AuditStampCopyWith<$Res>(_self.audit!, (value) {
    return _then(_self.copyWith(audit: value));
  });
}
}


/// Adds pattern-matching-related methods to [JournalCell].
extension JournalCellPatterns on JournalCell {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalCell value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalCell() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalCell value)  $default,){
final _that = this;
switch (_that) {
case _JournalCell():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalCell value)?  $default,){
final _that = this;
switch (_that) {
case _JournalCell() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id', defaultValue: 0)  int entryId, @JsonKey(defaultValue: 0)  int lessonId, @JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue)  AttendanceStatus? attendance, @JsonKey(fromJson: journalPoints)  double? grade, @JsonKey(fromJson: journalPoints)  double? bonusPoints, @JsonKey(fromJson: journalText)  String? comment, @JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue)  CommentCategory? category, @JsonKey(fromJson: AuditStamp.tryParse)  AuditStamp? audit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalCell() when $default != null:
return $default(_that.entryId,_that.lessonId,_that.attendance,_that.grade,_that.bonusPoints,_that.comment,_that.category,_that.audit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id', defaultValue: 0)  int entryId, @JsonKey(defaultValue: 0)  int lessonId, @JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue)  AttendanceStatus? attendance, @JsonKey(fromJson: journalPoints)  double? grade, @JsonKey(fromJson: journalPoints)  double? bonusPoints, @JsonKey(fromJson: journalText)  String? comment, @JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue)  CommentCategory? category, @JsonKey(fromJson: AuditStamp.tryParse)  AuditStamp? audit)  $default,) {final _that = this;
switch (_that) {
case _JournalCell():
return $default(_that.entryId,_that.lessonId,_that.attendance,_that.grade,_that.bonusPoints,_that.comment,_that.category,_that.audit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id', defaultValue: 0)  int entryId, @JsonKey(defaultValue: 0)  int lessonId, @JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue)  AttendanceStatus? attendance, @JsonKey(fromJson: journalPoints)  double? grade, @JsonKey(fromJson: journalPoints)  double? bonusPoints, @JsonKey(fromJson: journalText)  String? comment, @JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue)  CommentCategory? category, @JsonKey(fromJson: AuditStamp.tryParse)  AuditStamp? audit)?  $default,) {final _that = this;
switch (_that) {
case _JournalCell() when $default != null:
return $default(_that.entryId,_that.lessonId,_that.attendance,_that.grade,_that.bonusPoints,_that.comment,_that.category,_that.audit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _JournalCell extends JournalCell {
  const _JournalCell({@JsonKey(name: 'id', defaultValue: 0) required this.entryId, @JsonKey(defaultValue: 0) required this.lessonId, @JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue) this.attendance, @JsonKey(fromJson: journalPoints) this.grade, @JsonKey(fromJson: journalPoints) this.bonusPoints, @JsonKey(fromJson: journalText) this.comment, @JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue) this.category, @JsonKey(fromJson: AuditStamp.tryParse) this.audit}): super._();
  factory _JournalCell.fromJson(Map<String, dynamic> json) => _$JournalCellFromJson(json);

/// The cell's own id: what `PATCH /api/Journal/entry/{id}` needs. Never shown.
@override@JsonKey(name: 'id', defaultValue: 0) final  int entryId;
@override@JsonKey(defaultValue: 0) final  int lessonId;
/// `null`: not marked yet.
@override@JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue) final  AttendanceStatus? attendance;
/// `null`: no grade. The month payload sends `0` for that, and `0` is not a grade here.
@override@JsonKey(fromJson: journalPoints) final  double? grade;
@override@JsonKey(fromJson: journalPoints) final  double? bonusPoints;
@override@JsonKey(fromJson: journalText) final  String? comment;
@override@JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue) final  CommentCategory? category;
/// Who marked the cell last, and when.
@override@JsonKey(fromJson: AuditStamp.tryParse) final  AuditStamp? audit;

/// Create a copy of JournalCell
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalCellCopyWith<_JournalCell> get copyWith => __$JournalCellCopyWithImpl<_JournalCell>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalCell&&(identical(other.entryId, entryId) || other.entryId == entryId)&&(identical(other.lessonId, lessonId) || other.lessonId == lessonId)&&(identical(other.attendance, attendance) || other.attendance == attendance)&&(identical(other.grade, grade) || other.grade == grade)&&(identical(other.bonusPoints, bonusPoints) || other.bonusPoints == bonusPoints)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.category, category) || other.category == category)&&(identical(other.audit, audit) || other.audit == audit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,entryId,lessonId,attendance,grade,bonusPoints,comment,category,audit);
}

@override
String toString() {
    return 'JournalCell(entryId: $entryId, lessonId: $lessonId, attendance: $attendance, grade: $grade, bonusPoints: $bonusPoints, comment: $comment, category: $category, audit: $audit)';
}


}

/// @nodoc
abstract mixin class _$JournalCellCopyWith<$Res> implements $JournalCellCopyWith<$Res> {
  factory _$JournalCellCopyWith(_JournalCell value, $Res Function(_JournalCell) _then) = __$JournalCellCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id', defaultValue: 0) int entryId,@JsonKey(defaultValue: 0) int lessonId,@JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue) AttendanceStatus? attendance,@JsonKey(fromJson: journalPoints) double? grade,@JsonKey(fromJson: journalPoints) double? bonusPoints,@JsonKey(fromJson: journalText) String? comment,@JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue) CommentCategory? category,@JsonKey(fromJson: AuditStamp.tryParse) AuditStamp? audit
});


@override $AuditStampCopyWith<$Res>? get audit;

}
/// @nodoc
class __$JournalCellCopyWithImpl<$Res>
    implements _$JournalCellCopyWith<$Res> {
  __$JournalCellCopyWithImpl(this._self, this._then);

  final _JournalCell _self;
  final $Res Function(_JournalCell) _then;

/// Create a copy of JournalCell
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entryId = null,Object? lessonId = null,Object? attendance = freezed,Object? grade = freezed,Object? bonusPoints = freezed,Object? comment = freezed,Object? category = freezed,Object? audit = freezed,}) {
  return _then(_JournalCell(
entryId: null == entryId ? _self.entryId : entryId // ignore: cast_nullable_to_non_nullable
as int,lessonId: null == lessonId ? _self.lessonId : lessonId // ignore: cast_nullable_to_non_nullable
as int,attendance: freezed == attendance ? _self.attendance : attendance // ignore: cast_nullable_to_non_nullable
as AttendanceStatus?,grade: freezed == grade ? _self.grade : grade // ignore: cast_nullable_to_non_nullable
as double?,bonusPoints: freezed == bonusPoints ? _self.bonusPoints : bonusPoints // ignore: cast_nullable_to_non_nullable
as double?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CommentCategory?,audit: freezed == audit ? _self.audit : audit // ignore: cast_nullable_to_non_nullable
as AuditStamp?,
  ));
}

/// Create a copy of JournalCell
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuditStampCopyWith<$Res>? get audit {
    if (_self.audit == null) {
    return null;
  }

  return $AuditStampCopyWith<$Res>(_self.audit!, (value) {
    return _then(_self.copyWith(audit: value));
  });
}
}


/// @nodoc
mixin _$JournalGridStudent {

/// Used only as a list key, never shown.
@JsonKey(defaultValue: 0) int get studentId;@JsonKey(name: 'studentName', defaultValue: '') String get name;/// Sum of grades and bonus points of the month, as the server counts it.
@JsonKey(name: 'monthlyTotalScores', defaultValue: 0) double get totalPoints;/// By lesson id. A lesson the student has no cell in is missing.
@JsonKey(name: 'studentEntries', fromJson: _cellsByLesson) Map<int, JournalCell> get cells;/// Whether the student is in the group now (not in the month on screen).
@JsonKey(fromJson: StudentMembership.fromValue) StudentMembership get membership;/// When they left, were removed or moved; `null` for a student of the group.
@JsonKey(fromJson: parseDay) DateTime? get leftDate;
/// Create a copy of JournalGridStudent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalGridStudentCopyWith<JournalGridStudent> get copyWith => _$JournalGridStudentCopyWithImpl<JournalGridStudent>(this as JournalGridStudent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JournalGridStudent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalGridStudent&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.totalPoints, _this.totalPoints) || other.totalPoints == _this.totalPoints)&&const DeepCollectionEquality().equals(other.cells, _this.cells)&&(identical(other.membership, _this.membership) || other.membership == _this.membership)&&(identical(other.leftDate, _this.leftDate) || other.leftDate == _this.leftDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalGridStudent;
  return Object.hash(runtimeType,_this.studentId,_this.name,_this.totalPoints,const DeepCollectionEquality().hash(_this.cells),_this.membership,_this.leftDate);
}

@override
String toString() {
  final _this = this as JournalGridStudent;
  return 'JournalGridStudent(studentId: ${_this.studentId}, name: ${_this.name}, totalPoints: ${_this.totalPoints}, cells: ${_this.cells}, membership: ${_this.membership}, leftDate: ${_this.leftDate})';
}


}

/// @nodoc
abstract mixin class $JournalGridStudentCopyWith<$Res>  {
  factory $JournalGridStudentCopyWith(JournalGridStudent value, $Res Function(JournalGridStudent) _then) = _$JournalGridStudentCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(name: 'studentName', defaultValue: '') String name,@JsonKey(name: 'monthlyTotalScores', defaultValue: 0) double totalPoints,@JsonKey(name: 'studentEntries', fromJson: _cellsByLesson) Map<int, JournalCell> cells,@JsonKey(fromJson: StudentMembership.fromValue) StudentMembership membership,@JsonKey(fromJson: parseDay) DateTime? leftDate
});




}
/// @nodoc
class _$JournalGridStudentCopyWithImpl<$Res>
    implements $JournalGridStudentCopyWith<$Res> {
  _$JournalGridStudentCopyWithImpl(this._self, this._then);

  final JournalGridStudent _self;
  final $Res Function(JournalGridStudent) _then;

/// Create a copy of JournalGridStudent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,Object? name = null,Object? totalPoints = null,Object? cells = null,Object? membership = null,Object? leftDate = freezed,}) {
  return _then(JournalGridStudent(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,totalPoints: null == totalPoints ? _self.totalPoints : totalPoints // ignore: cast_nullable_to_non_nullable
as double,cells: null == cells ? _self.cells : cells // ignore: cast_nullable_to_non_nullable
as Map<int, JournalCell>,membership: null == membership ? _self.membership : membership // ignore: cast_nullable_to_non_nullable
as StudentMembership,leftDate: freezed == leftDate ? _self.leftDate : leftDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalGridStudent].
extension JournalGridStudentPatterns on JournalGridStudent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalGridStudent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalGridStudent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalGridStudent value)  $default,){
final _that = this;
switch (_that) {
case _JournalGridStudent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalGridStudent value)?  $default,){
final _that = this;
switch (_that) {
case _JournalGridStudent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(name: 'studentName', defaultValue: '')  String name, @JsonKey(name: 'monthlyTotalScores', defaultValue: 0)  double totalPoints, @JsonKey(name: 'studentEntries', fromJson: _cellsByLesson)  Map<int, JournalCell> cells, @JsonKey(fromJson: StudentMembership.fromValue)  StudentMembership membership, @JsonKey(fromJson: parseDay)  DateTime? leftDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalGridStudent() when $default != null:
return $default(_that.studentId,_that.name,_that.totalPoints,_that.cells,_that.membership,_that.leftDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(name: 'studentName', defaultValue: '')  String name, @JsonKey(name: 'monthlyTotalScores', defaultValue: 0)  double totalPoints, @JsonKey(name: 'studentEntries', fromJson: _cellsByLesson)  Map<int, JournalCell> cells, @JsonKey(fromJson: StudentMembership.fromValue)  StudentMembership membership, @JsonKey(fromJson: parseDay)  DateTime? leftDate)  $default,) {final _that = this;
switch (_that) {
case _JournalGridStudent():
return $default(_that.studentId,_that.name,_that.totalPoints,_that.cells,_that.membership,_that.leftDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(name: 'studentName', defaultValue: '')  String name, @JsonKey(name: 'monthlyTotalScores', defaultValue: 0)  double totalPoints, @JsonKey(name: 'studentEntries', fromJson: _cellsByLesson)  Map<int, JournalCell> cells, @JsonKey(fromJson: StudentMembership.fromValue)  StudentMembership membership, @JsonKey(fromJson: parseDay)  DateTime? leftDate)?  $default,) {final _that = this;
switch (_that) {
case _JournalGridStudent() when $default != null:
return $default(_that.studentId,_that.name,_that.totalPoints,_that.cells,_that.membership,_that.leftDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _JournalGridStudent extends JournalGridStudent {
  const _JournalGridStudent({@JsonKey(defaultValue: 0) required this.studentId, @JsonKey(name: 'studentName', defaultValue: '') required this.name, @JsonKey(name: 'monthlyTotalScores', defaultValue: 0) required this.totalPoints, @JsonKey(name: 'studentEntries', fromJson: _cellsByLesson) required  Map<int, JournalCell> cells, @JsonKey(fromJson: StudentMembership.fromValue) this.membership = StudentMembership.studying, @JsonKey(fromJson: parseDay) this.leftDate}): _cells = cells,super._();
  factory _JournalGridStudent.fromJson(Map<String, dynamic> json) => _$JournalGridStudentFromJson(json);

/// Used only as a list key, never shown.
@override@JsonKey(defaultValue: 0) final  int studentId;
@override@JsonKey(name: 'studentName', defaultValue: '') final  String name;
/// Sum of grades and bonus points of the month, as the server counts it.
@override@JsonKey(name: 'monthlyTotalScores', defaultValue: 0) final  double totalPoints;
/// By lesson id. A lesson the student has no cell in is missing.
 final  Map<int, JournalCell> _cells;
/// By lesson id. A lesson the student has no cell in is missing.
@override@JsonKey(name: 'studentEntries', fromJson: _cellsByLesson) Map<int, JournalCell> get cells {
  if (_cells is EqualUnmodifiableMapView) return _cells;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_cells);
}

/// Whether the student is in the group now (not in the month on screen).
@override@JsonKey(fromJson: StudentMembership.fromValue) final  StudentMembership membership;
/// When they left, were removed or moved; `null` for a student of the group.
@override@JsonKey(fromJson: parseDay) final  DateTime? leftDate;

/// Create a copy of JournalGridStudent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalGridStudentCopyWith<_JournalGridStudent> get copyWith => __$JournalGridStudentCopyWithImpl<_JournalGridStudent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalGridStudent&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.name, name) || other.name == name)&&(identical(other.totalPoints, totalPoints) || other.totalPoints == totalPoints)&&const DeepCollectionEquality().equals(other.cells, _cells)&&(identical(other.membership, membership) || other.membership == membership)&&(identical(other.leftDate, leftDate) || other.leftDate == leftDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId,name,totalPoints,const DeepCollectionEquality().hash(_cells),membership,leftDate);
}

@override
String toString() {
    return 'JournalGridStudent(studentId: $studentId, name: $name, totalPoints: $totalPoints, cells: $cells, membership: $membership, leftDate: $leftDate)';
}


}

/// @nodoc
abstract mixin class _$JournalGridStudentCopyWith<$Res> implements $JournalGridStudentCopyWith<$Res> {
  factory _$JournalGridStudentCopyWith(_JournalGridStudent value, $Res Function(_JournalGridStudent) _then) = __$JournalGridStudentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(name: 'studentName', defaultValue: '') String name,@JsonKey(name: 'monthlyTotalScores', defaultValue: 0) double totalPoints,@JsonKey(name: 'studentEntries', fromJson: _cellsByLesson) Map<int, JournalCell> cells,@JsonKey(fromJson: StudentMembership.fromValue) StudentMembership membership,@JsonKey(fromJson: parseDay) DateTime? leftDate
});




}
/// @nodoc
class __$JournalGridStudentCopyWithImpl<$Res>
    implements _$JournalGridStudentCopyWith<$Res> {
  __$JournalGridStudentCopyWithImpl(this._self, this._then);

  final _JournalGridStudent _self;
  final $Res Function(_JournalGridStudent) _then;

/// Create a copy of JournalGridStudent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,Object? name = null,Object? totalPoints = null,Object? cells = null,Object? membership = null,Object? leftDate = freezed,}) {
  return _then(_JournalGridStudent(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,totalPoints: null == totalPoints ? _self.totalPoints : totalPoints // ignore: cast_nullable_to_non_nullable
as double,cells: null == cells ? _self._cells : cells // ignore: cast_nullable_to_non_nullable
as Map<int, JournalCell>,membership: null == membership ? _self.membership : membership // ignore: cast_nullable_to_non_nullable
as StudentMembership,leftDate: freezed == leftDate ? _self.leftDate : leftDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$JournalMonthGrid {

@JsonKey(defaultValue: '') String get groupName;@JsonKey(defaultValue: 0) int get year;@JsonKey(defaultValue: 0) int get month;/// In date order, as the API sends them.
@JsonKey(readValue: objectList, defaultValue: <JournalLesson>[]) List<JournalLesson> get lessons;@JsonKey(name: 'progresses', readValue: objectList, defaultValue: <JournalGridStudent>[]) List<JournalGridStudent> get students;
/// Create a copy of JournalMonthGrid
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalMonthGridCopyWith<JournalMonthGrid> get copyWith => _$JournalMonthGridCopyWithImpl<JournalMonthGrid>(this as JournalMonthGrid, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JournalMonthGrid;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalMonthGrid&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.month, _this.month) || other.month == _this.month)&&const DeepCollectionEquality().equals(other.lessons, _this.lessons)&&const DeepCollectionEquality().equals(other.students, _this.students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalMonthGrid;
  return Object.hash(runtimeType,_this.groupName,_this.year,_this.month,const DeepCollectionEquality().hash(_this.lessons),const DeepCollectionEquality().hash(_this.students));
}

@override
String toString() {
  final _this = this as JournalMonthGrid;
  return 'JournalMonthGrid(groupName: ${_this.groupName}, year: ${_this.year}, month: ${_this.month}, lessons: ${_this.lessons}, students: ${_this.students})';
}


}

/// @nodoc
abstract mixin class $JournalMonthGridCopyWith<$Res>  {
  factory $JournalMonthGridCopyWith(JournalMonthGrid value, $Res Function(JournalMonthGrid) _then) = _$JournalMonthGridCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: 0) int year,@JsonKey(defaultValue: 0) int month,@JsonKey(readValue: objectList, defaultValue: <JournalLesson>[]) List<JournalLesson> lessons,@JsonKey(name: 'progresses', readValue: objectList, defaultValue: <JournalGridStudent>[]) List<JournalGridStudent> students
});




}
/// @nodoc
class _$JournalMonthGridCopyWithImpl<$Res>
    implements $JournalMonthGridCopyWith<$Res> {
  _$JournalMonthGridCopyWithImpl(this._self, this._then);

  final JournalMonthGrid _self;
  final $Res Function(JournalMonthGrid) _then;

/// Create a copy of JournalMonthGrid
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groupName = null,Object? year = null,Object? month = null,Object? lessons = null,Object? students = null,}) {
  return _then(JournalMonthGrid(
groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,lessons: null == lessons ? _self.lessons : lessons // ignore: cast_nullable_to_non_nullable
as List<JournalLesson>,students: null == students ? _self.students : students // ignore: cast_nullable_to_non_nullable
as List<JournalGridStudent>,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalMonthGrid].
extension JournalMonthGridPatterns on JournalMonthGrid {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalMonthGrid value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalMonthGrid() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalMonthGrid value)  $default,){
final _that = this;
switch (_that) {
case _JournalMonthGrid():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalMonthGrid value)?  $default,){
final _that = this;
switch (_that) {
case _JournalMonthGrid() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: 0)  int year, @JsonKey(defaultValue: 0)  int month, @JsonKey(readValue: objectList, defaultValue: <JournalLesson>[])  List<JournalLesson> lessons, @JsonKey(name: 'progresses', readValue: objectList, defaultValue: <JournalGridStudent>[])  List<JournalGridStudent> students)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalMonthGrid() when $default != null:
return $default(_that.groupName,_that.year,_that.month,_that.lessons,_that.students);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: 0)  int year, @JsonKey(defaultValue: 0)  int month, @JsonKey(readValue: objectList, defaultValue: <JournalLesson>[])  List<JournalLesson> lessons, @JsonKey(name: 'progresses', readValue: objectList, defaultValue: <JournalGridStudent>[])  List<JournalGridStudent> students)  $default,) {final _that = this;
switch (_that) {
case _JournalMonthGrid():
return $default(_that.groupName,_that.year,_that.month,_that.lessons,_that.students);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: 0)  int year, @JsonKey(defaultValue: 0)  int month, @JsonKey(readValue: objectList, defaultValue: <JournalLesson>[])  List<JournalLesson> lessons, @JsonKey(name: 'progresses', readValue: objectList, defaultValue: <JournalGridStudent>[])  List<JournalGridStudent> students)?  $default,) {final _that = this;
switch (_that) {
case _JournalMonthGrid() when $default != null:
return $default(_that.groupName,_that.year,_that.month,_that.lessons,_that.students);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _JournalMonthGrid extends JournalMonthGrid {
  const _JournalMonthGrid({@JsonKey(defaultValue: '') required this.groupName, @JsonKey(defaultValue: 0) required this.year, @JsonKey(defaultValue: 0) required this.month, @JsonKey(readValue: objectList, defaultValue: <JournalLesson>[]) required  List<JournalLesson> lessons, @JsonKey(name: 'progresses', readValue: objectList, defaultValue: <JournalGridStudent>[]) required  List<JournalGridStudent> students}): _lessons = lessons,_students = students,super._();
  factory _JournalMonthGrid.fromJson(Map<String, dynamic> json) => _$JournalMonthGridFromJson(json);

@override@JsonKey(defaultValue: '') final  String groupName;
@override@JsonKey(defaultValue: 0) final  int year;
@override@JsonKey(defaultValue: 0) final  int month;
/// In date order, as the API sends them.
 final  List<JournalLesson> _lessons;
/// In date order, as the API sends them.
@override@JsonKey(readValue: objectList, defaultValue: <JournalLesson>[]) List<JournalLesson> get lessons {
  if (_lessons is EqualUnmodifiableListView) return _lessons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lessons);
}

 final  List<JournalGridStudent> _students;
@override@JsonKey(name: 'progresses', readValue: objectList, defaultValue: <JournalGridStudent>[]) List<JournalGridStudent> get students {
  if (_students is EqualUnmodifiableListView) return _students;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_students);
}


/// Create a copy of JournalMonthGrid
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalMonthGridCopyWith<_JournalMonthGrid> get copyWith => __$JournalMonthGridCopyWithImpl<_JournalMonthGrid>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalMonthGrid&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.year, year) || other.year == year)&&(identical(other.month, month) || other.month == month)&&const DeepCollectionEquality().equals(other.lessons, _lessons)&&const DeepCollectionEquality().equals(other.students, _students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,groupName,year,month,const DeepCollectionEquality().hash(_lessons),const DeepCollectionEquality().hash(_students));
}

@override
String toString() {
    return 'JournalMonthGrid(groupName: $groupName, year: $year, month: $month, lessons: $lessons, students: $students)';
}


}

/// @nodoc
abstract mixin class _$JournalMonthGridCopyWith<$Res> implements $JournalMonthGridCopyWith<$Res> {
  factory _$JournalMonthGridCopyWith(_JournalMonthGrid value, $Res Function(_JournalMonthGrid) _then) = __$JournalMonthGridCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: 0) int year,@JsonKey(defaultValue: 0) int month,@JsonKey(readValue: objectList, defaultValue: <JournalLesson>[]) List<JournalLesson> lessons,@JsonKey(name: 'progresses', readValue: objectList, defaultValue: <JournalGridStudent>[]) List<JournalGridStudent> students
});




}
/// @nodoc
class __$JournalMonthGridCopyWithImpl<$Res>
    implements _$JournalMonthGridCopyWith<$Res> {
  __$JournalMonthGridCopyWithImpl(this._self, this._then);

  final _JournalMonthGrid _self;
  final $Res Function(_JournalMonthGrid) _then;

/// Create a copy of JournalMonthGrid
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groupName = null,Object? year = null,Object? month = null,Object? lessons = null,Object? students = null,}) {
  return _then(_JournalMonthGrid(
groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,lessons: null == lessons ? _self._lessons : lessons // ignore: cast_nullable_to_non_nullable
as List<JournalLesson>,students: null == students ? _self._students : students // ignore: cast_nullable_to_non_nullable
as List<JournalGridStudent>,
  ));
}


}

// dart format on

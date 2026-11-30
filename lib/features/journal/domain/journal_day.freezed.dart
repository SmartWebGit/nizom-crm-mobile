// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_day.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalStudentEntry {

/// Used only as a list key, never shown.
@JsonKey(defaultValue: 0) int get studentId;@JsonKey(defaultValue: '') String get studentName;/// `null`: the student has no cell for this lesson, so there is nothing to edit.
 int? get entryId;@JsonKey(fromJson: journalPoints) double? get grade;@JsonKey(fromJson: journalPoints) double? get bonusPoints;/// `null`: not marked yet.
@JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue) AttendanceStatus? get attendance;@JsonKey(fromJson: journalText) String? get comment;@JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue) CommentCategory? get category;/// Who marked the cell last, and when; `null` for a student without a cell.
@JsonKey(fromJson: AuditStamp.tryParse) AuditStamp? get audit;
/// Create a copy of JournalStudentEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalStudentEntryCopyWith<JournalStudentEntry> get copyWith => _$JournalStudentEntryCopyWithImpl<JournalStudentEntry>(this as JournalStudentEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JournalStudentEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalStudentEntry&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.studentName, _this.studentName) || other.studentName == _this.studentName)&&(identical(other.entryId, _this.entryId) || other.entryId == _this.entryId)&&(identical(other.grade, _this.grade) || other.grade == _this.grade)&&(identical(other.bonusPoints, _this.bonusPoints) || other.bonusPoints == _this.bonusPoints)&&(identical(other.attendance, _this.attendance) || other.attendance == _this.attendance)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.audit, _this.audit) || other.audit == _this.audit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalStudentEntry;
  return Object.hash(runtimeType,_this.studentId,_this.studentName,_this.entryId,_this.grade,_this.bonusPoints,_this.attendance,_this.comment,_this.category,_this.audit);
}

@override
String toString() {
  final _this = this as JournalStudentEntry;
  return 'JournalStudentEntry(studentId: ${_this.studentId}, studentName: ${_this.studentName}, entryId: ${_this.entryId}, grade: ${_this.grade}, bonusPoints: ${_this.bonusPoints}, attendance: ${_this.attendance}, comment: ${_this.comment}, category: ${_this.category}, audit: ${_this.audit})';
}


}

/// @nodoc
abstract mixin class $JournalStudentEntryCopyWith<$Res>  {
  factory $JournalStudentEntryCopyWith(JournalStudentEntry value, $Res Function(JournalStudentEntry) _then) = _$JournalStudentEntryCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(defaultValue: '') String studentName, int? entryId,@JsonKey(fromJson: journalPoints) double? grade,@JsonKey(fromJson: journalPoints) double? bonusPoints,@JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue) AttendanceStatus? attendance,@JsonKey(fromJson: journalText) String? comment,@JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue) CommentCategory? category,@JsonKey(fromJson: AuditStamp.tryParse) AuditStamp? audit
});


$AuditStampCopyWith<$Res>? get audit;

}
/// @nodoc
class _$JournalStudentEntryCopyWithImpl<$Res>
    implements $JournalStudentEntryCopyWith<$Res> {
  _$JournalStudentEntryCopyWithImpl(this._self, this._then);

  final JournalStudentEntry _self;
  final $Res Function(JournalStudentEntry) _then;

/// Create a copy of JournalStudentEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,Object? studentName = null,Object? entryId = freezed,Object? grade = freezed,Object? bonusPoints = freezed,Object? attendance = freezed,Object? comment = freezed,Object? category = freezed,Object? audit = freezed,}) {
  return _then(JournalStudentEntry(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,studentName: null == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String,entryId: freezed == entryId ? _self.entryId : entryId // ignore: cast_nullable_to_non_nullable
as int?,grade: freezed == grade ? _self.grade : grade // ignore: cast_nullable_to_non_nullable
as double?,bonusPoints: freezed == bonusPoints ? _self.bonusPoints : bonusPoints // ignore: cast_nullable_to_non_nullable
as double?,attendance: freezed == attendance ? _self.attendance : attendance // ignore: cast_nullable_to_non_nullable
as AttendanceStatus?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CommentCategory?,audit: freezed == audit ? _self.audit : audit // ignore: cast_nullable_to_non_nullable
as AuditStamp?,
  ));
}
/// Create a copy of JournalStudentEntry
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


/// Adds pattern-matching-related methods to [JournalStudentEntry].
extension JournalStudentEntryPatterns on JournalStudentEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalStudentEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalStudentEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalStudentEntry value)  $default,){
final _that = this;
switch (_that) {
case _JournalStudentEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalStudentEntry value)?  $default,){
final _that = this;
switch (_that) {
case _JournalStudentEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String studentName,  int? entryId, @JsonKey(fromJson: journalPoints)  double? grade, @JsonKey(fromJson: journalPoints)  double? bonusPoints, @JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue)  AttendanceStatus? attendance, @JsonKey(fromJson: journalText)  String? comment, @JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue)  CommentCategory? category, @JsonKey(fromJson: AuditStamp.tryParse)  AuditStamp? audit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalStudentEntry() when $default != null:
return $default(_that.studentId,_that.studentName,_that.entryId,_that.grade,_that.bonusPoints,_that.attendance,_that.comment,_that.category,_that.audit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String studentName,  int? entryId, @JsonKey(fromJson: journalPoints)  double? grade, @JsonKey(fromJson: journalPoints)  double? bonusPoints, @JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue)  AttendanceStatus? attendance, @JsonKey(fromJson: journalText)  String? comment, @JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue)  CommentCategory? category, @JsonKey(fromJson: AuditStamp.tryParse)  AuditStamp? audit)  $default,) {final _that = this;
switch (_that) {
case _JournalStudentEntry():
return $default(_that.studentId,_that.studentName,_that.entryId,_that.grade,_that.bonusPoints,_that.attendance,_that.comment,_that.category,_that.audit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int studentId, @JsonKey(defaultValue: '')  String studentName,  int? entryId, @JsonKey(fromJson: journalPoints)  double? grade, @JsonKey(fromJson: journalPoints)  double? bonusPoints, @JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue)  AttendanceStatus? attendance, @JsonKey(fromJson: journalText)  String? comment, @JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue)  CommentCategory? category, @JsonKey(fromJson: AuditStamp.tryParse)  AuditStamp? audit)?  $default,) {final _that = this;
switch (_that) {
case _JournalStudentEntry() when $default != null:
return $default(_that.studentId,_that.studentName,_that.entryId,_that.grade,_that.bonusPoints,_that.attendance,_that.comment,_that.category,_that.audit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _JournalStudentEntry extends JournalStudentEntry {
  const _JournalStudentEntry({@JsonKey(defaultValue: 0) required this.studentId, @JsonKey(defaultValue: '') required this.studentName, this.entryId, @JsonKey(fromJson: journalPoints) this.grade, @JsonKey(fromJson: journalPoints) this.bonusPoints, @JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue) this.attendance, @JsonKey(fromJson: journalText) this.comment, @JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue) this.category, @JsonKey(fromJson: AuditStamp.tryParse) this.audit}): super._();
  factory _JournalStudentEntry.fromJson(Map<String, dynamic> json) => _$JournalStudentEntryFromJson(json);

/// Used only as a list key, never shown.
@override@JsonKey(defaultValue: 0) final  int studentId;
@override@JsonKey(defaultValue: '') final  String studentName;
/// `null`: the student has no cell for this lesson, so there is nothing to edit.
@override final  int? entryId;
@override@JsonKey(fromJson: journalPoints) final  double? grade;
@override@JsonKey(fromJson: journalPoints) final  double? bonusPoints;
/// `null`: not marked yet.
@override@JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue) final  AttendanceStatus? attendance;
@override@JsonKey(fromJson: journalText) final  String? comment;
@override@JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue) final  CommentCategory? category;
/// Who marked the cell last, and when; `null` for a student without a cell.
@override@JsonKey(fromJson: AuditStamp.tryParse) final  AuditStamp? audit;

/// Create a copy of JournalStudentEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalStudentEntryCopyWith<_JournalStudentEntry> get copyWith => __$JournalStudentEntryCopyWithImpl<_JournalStudentEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalStudentEntry&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.studentName, studentName) || other.studentName == studentName)&&(identical(other.entryId, entryId) || other.entryId == entryId)&&(identical(other.grade, grade) || other.grade == grade)&&(identical(other.bonusPoints, bonusPoints) || other.bonusPoints == bonusPoints)&&(identical(other.attendance, attendance) || other.attendance == attendance)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.category, category) || other.category == category)&&(identical(other.audit, audit) || other.audit == audit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId,studentName,entryId,grade,bonusPoints,attendance,comment,category,audit);
}

@override
String toString() {
    return 'JournalStudentEntry(studentId: $studentId, studentName: $studentName, entryId: $entryId, grade: $grade, bonusPoints: $bonusPoints, attendance: $attendance, comment: $comment, category: $category, audit: $audit)';
}


}

/// @nodoc
abstract mixin class _$JournalStudentEntryCopyWith<$Res> implements $JournalStudentEntryCopyWith<$Res> {
  factory _$JournalStudentEntryCopyWith(_JournalStudentEntry value, $Res Function(_JournalStudentEntry) _then) = __$JournalStudentEntryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int studentId,@JsonKey(defaultValue: '') String studentName, int? entryId,@JsonKey(fromJson: journalPoints) double? grade,@JsonKey(fromJson: journalPoints) double? bonusPoints,@JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue) AttendanceStatus? attendance,@JsonKey(fromJson: journalText) String? comment,@JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue) CommentCategory? category,@JsonKey(fromJson: AuditStamp.tryParse) AuditStamp? audit
});


@override $AuditStampCopyWith<$Res>? get audit;

}
/// @nodoc
class __$JournalStudentEntryCopyWithImpl<$Res>
    implements _$JournalStudentEntryCopyWith<$Res> {
  __$JournalStudentEntryCopyWithImpl(this._self, this._then);

  final _JournalStudentEntry _self;
  final $Res Function(_JournalStudentEntry) _then;

/// Create a copy of JournalStudentEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,Object? studentName = null,Object? entryId = freezed,Object? grade = freezed,Object? bonusPoints = freezed,Object? attendance = freezed,Object? comment = freezed,Object? category = freezed,Object? audit = freezed,}) {
  return _then(_JournalStudentEntry(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,studentName: null == studentName ? _self.studentName : studentName // ignore: cast_nullable_to_non_nullable
as String,entryId: freezed == entryId ? _self.entryId : entryId // ignore: cast_nullable_to_non_nullable
as int?,grade: freezed == grade ? _self.grade : grade // ignore: cast_nullable_to_non_nullable
as double?,bonusPoints: freezed == bonusPoints ? _self.bonusPoints : bonusPoints // ignore: cast_nullable_to_non_nullable
as double?,attendance: freezed == attendance ? _self.attendance : attendance // ignore: cast_nullable_to_non_nullable
as AttendanceStatus?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CommentCategory?,audit: freezed == audit ? _self.audit : audit // ignore: cast_nullable_to_non_nullable
as AuditStamp?,
  ));
}

/// Create a copy of JournalStudentEntry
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
mixin _$JournalDay {

@JsonKey(defaultValue: 0) int get lessonId;@JsonKey(defaultValue: '') String get groupName;/// Calendar day of the lesson (Dushanbe).
@JsonKey(name: 'lessonDate', fromJson: parseDate) DateTime? get date;@JsonKey(name: 'dayOfWeek', fromJson: journalWeekday) Weekday? get weekday;@JsonKey(name: 'lessonType', fromJson: LessonType.fromValue) LessonType get type;@JsonKey(fromJson: LessonStatus.fromValue) LessonStatus get status;@JsonKey(defaultValue: false) bool get canEdit;@JsonKey(defaultValue: false) bool get canSetHeld;@JsonKey(readValue: objectList, defaultValue: <JournalStudentEntry>[]) List<JournalStudentEntry> get students;@JsonKey(fromJson: journalText) String? get topic;@JsonKey(fromJson: journalText) String? get homework;@JsonKey(fromJson: journalText) String? get mentorName;/// Teacher of this lesson; `null` when the payload has none (an old lesson).
 int? get mentorId;/// `HH:mm`, or `null` when the lesson has no students (and so no time in the payload).
@JsonKey(readValue: _readLessonTime) String? get startTime;@JsonKey(readValue: _readLessonTime) String? get endTime;
/// Create a copy of JournalDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalDayCopyWith<JournalDay> get copyWith => _$JournalDayCopyWithImpl<JournalDay>(this as JournalDay, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JournalDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalDay&&(identical(other.lessonId, _this.lessonId) || other.lessonId == _this.lessonId)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.weekday, _this.weekday) || other.weekday == _this.weekday)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&(identical(other.canSetHeld, _this.canSetHeld) || other.canSetHeld == _this.canSetHeld)&&const DeepCollectionEquality().equals(other.students, _this.students)&&(identical(other.topic, _this.topic) || other.topic == _this.topic)&&(identical(other.homework, _this.homework) || other.homework == _this.homework)&&(identical(other.mentorName, _this.mentorName) || other.mentorName == _this.mentorName)&&(identical(other.mentorId, _this.mentorId) || other.mentorId == _this.mentorId)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalDay;
  return Object.hash(runtimeType,_this.lessonId,_this.groupName,_this.date,_this.weekday,_this.type,_this.status,_this.canEdit,_this.canSetHeld,const DeepCollectionEquality().hash(_this.students),_this.topic,_this.homework,_this.mentorName,_this.mentorId,_this.startTime,_this.endTime);
}

@override
String toString() {
  final _this = this as JournalDay;
  return 'JournalDay(lessonId: ${_this.lessonId}, groupName: ${_this.groupName}, date: ${_this.date}, weekday: ${_this.weekday}, type: ${_this.type}, status: ${_this.status}, canEdit: ${_this.canEdit}, canSetHeld: ${_this.canSetHeld}, students: ${_this.students}, topic: ${_this.topic}, homework: ${_this.homework}, mentorName: ${_this.mentorName}, mentorId: ${_this.mentorId}, startTime: ${_this.startTime}, endTime: ${_this.endTime})';
}


}

/// @nodoc
abstract mixin class $JournalDayCopyWith<$Res>  {
  factory $JournalDayCopyWith(JournalDay value, $Res Function(JournalDay) _then) = _$JournalDayCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int lessonId,@JsonKey(defaultValue: '') String groupName,@JsonKey(name: 'lessonDate', fromJson: parseDate) DateTime? date,@JsonKey(name: 'dayOfWeek', fromJson: journalWeekday) Weekday? weekday,@JsonKey(name: 'lessonType', fromJson: LessonType.fromValue) LessonType type,@JsonKey(fromJson: LessonStatus.fromValue) LessonStatus status,@JsonKey(defaultValue: false) bool canEdit,@JsonKey(defaultValue: false) bool canSetHeld,@JsonKey(readValue: objectList, defaultValue: <JournalStudentEntry>[]) List<JournalStudentEntry> students,@JsonKey(fromJson: journalText) String? topic,@JsonKey(fromJson: journalText) String? homework,@JsonKey(fromJson: journalText) String? mentorName, int? mentorId,@JsonKey(readValue: _readLessonTime) String? startTime,@JsonKey(readValue: _readLessonTime) String? endTime
});




}
/// @nodoc
class _$JournalDayCopyWithImpl<$Res>
    implements $JournalDayCopyWith<$Res> {
  _$JournalDayCopyWithImpl(this._self, this._then);

  final JournalDay _self;
  final $Res Function(JournalDay) _then;

/// Create a copy of JournalDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lessonId = null,Object? groupName = null,Object? date = freezed,Object? weekday = freezed,Object? type = null,Object? status = null,Object? canEdit = null,Object? canSetHeld = null,Object? students = null,Object? topic = freezed,Object? homework = freezed,Object? mentorName = freezed,Object? mentorId = freezed,Object? startTime = freezed,Object? endTime = freezed,}) {
  return _then(JournalDay(
lessonId: null == lessonId ? _self.lessonId : lessonId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,weekday: freezed == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as Weekday?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LessonType,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LessonStatus,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canSetHeld: null == canSetHeld ? _self.canSetHeld : canSetHeld // ignore: cast_nullable_to_non_nullable
as bool,students: null == students ? _self.students : students // ignore: cast_nullable_to_non_nullable
as List<JournalStudentEntry>,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String?,homework: freezed == homework ? _self.homework : homework // ignore: cast_nullable_to_non_nullable
as String?,mentorName: freezed == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String?,mentorId: freezed == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalDay].
extension JournalDayPatterns on JournalDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalDay value)  $default,){
final _that = this;
switch (_that) {
case _JournalDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalDay value)?  $default,){
final _that = this;
switch (_that) {
case _JournalDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int lessonId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(name: 'lessonDate', fromJson: parseDate)  DateTime? date, @JsonKey(name: 'dayOfWeek', fromJson: journalWeekday)  Weekday? weekday, @JsonKey(name: 'lessonType', fromJson: LessonType.fromValue)  LessonType type, @JsonKey(fromJson: LessonStatus.fromValue)  LessonStatus status, @JsonKey(defaultValue: false)  bool canEdit, @JsonKey(defaultValue: false)  bool canSetHeld, @JsonKey(readValue: objectList, defaultValue: <JournalStudentEntry>[])  List<JournalStudentEntry> students, @JsonKey(fromJson: journalText)  String? topic, @JsonKey(fromJson: journalText)  String? homework, @JsonKey(fromJson: journalText)  String? mentorName,  int? mentorId, @JsonKey(readValue: _readLessonTime)  String? startTime, @JsonKey(readValue: _readLessonTime)  String? endTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalDay() when $default != null:
return $default(_that.lessonId,_that.groupName,_that.date,_that.weekday,_that.type,_that.status,_that.canEdit,_that.canSetHeld,_that.students,_that.topic,_that.homework,_that.mentorName,_that.mentorId,_that.startTime,_that.endTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int lessonId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(name: 'lessonDate', fromJson: parseDate)  DateTime? date, @JsonKey(name: 'dayOfWeek', fromJson: journalWeekday)  Weekday? weekday, @JsonKey(name: 'lessonType', fromJson: LessonType.fromValue)  LessonType type, @JsonKey(fromJson: LessonStatus.fromValue)  LessonStatus status, @JsonKey(defaultValue: false)  bool canEdit, @JsonKey(defaultValue: false)  bool canSetHeld, @JsonKey(readValue: objectList, defaultValue: <JournalStudentEntry>[])  List<JournalStudentEntry> students, @JsonKey(fromJson: journalText)  String? topic, @JsonKey(fromJson: journalText)  String? homework, @JsonKey(fromJson: journalText)  String? mentorName,  int? mentorId, @JsonKey(readValue: _readLessonTime)  String? startTime, @JsonKey(readValue: _readLessonTime)  String? endTime)  $default,) {final _that = this;
switch (_that) {
case _JournalDay():
return $default(_that.lessonId,_that.groupName,_that.date,_that.weekday,_that.type,_that.status,_that.canEdit,_that.canSetHeld,_that.students,_that.topic,_that.homework,_that.mentorName,_that.mentorId,_that.startTime,_that.endTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int lessonId, @JsonKey(defaultValue: '')  String groupName, @JsonKey(name: 'lessonDate', fromJson: parseDate)  DateTime? date, @JsonKey(name: 'dayOfWeek', fromJson: journalWeekday)  Weekday? weekday, @JsonKey(name: 'lessonType', fromJson: LessonType.fromValue)  LessonType type, @JsonKey(fromJson: LessonStatus.fromValue)  LessonStatus status, @JsonKey(defaultValue: false)  bool canEdit, @JsonKey(defaultValue: false)  bool canSetHeld, @JsonKey(readValue: objectList, defaultValue: <JournalStudentEntry>[])  List<JournalStudentEntry> students, @JsonKey(fromJson: journalText)  String? topic, @JsonKey(fromJson: journalText)  String? homework, @JsonKey(fromJson: journalText)  String? mentorName,  int? mentorId, @JsonKey(readValue: _readLessonTime)  String? startTime, @JsonKey(readValue: _readLessonTime)  String? endTime)?  $default,) {final _that = this;
switch (_that) {
case _JournalDay() when $default != null:
return $default(_that.lessonId,_that.groupName,_that.date,_that.weekday,_that.type,_that.status,_that.canEdit,_that.canSetHeld,_that.students,_that.topic,_that.homework,_that.mentorName,_that.mentorId,_that.startTime,_that.endTime);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _JournalDay extends JournalDay {
  const _JournalDay({@JsonKey(defaultValue: 0) required this.lessonId, @JsonKey(defaultValue: '') required this.groupName, @JsonKey(name: 'lessonDate', fromJson: parseDate) required this.date, @JsonKey(name: 'dayOfWeek', fromJson: journalWeekday) required this.weekday, @JsonKey(name: 'lessonType', fromJson: LessonType.fromValue) required this.type, @JsonKey(fromJson: LessonStatus.fromValue) required this.status, @JsonKey(defaultValue: false) required this.canEdit, @JsonKey(defaultValue: false) required this.canSetHeld, @JsonKey(readValue: objectList, defaultValue: <JournalStudentEntry>[]) required  List<JournalStudentEntry> students, @JsonKey(fromJson: journalText) this.topic, @JsonKey(fromJson: journalText) this.homework, @JsonKey(fromJson: journalText) this.mentorName, this.mentorId, @JsonKey(readValue: _readLessonTime) this.startTime, @JsonKey(readValue: _readLessonTime) this.endTime}): _students = students,super._();
  factory _JournalDay.fromJson(Map<String, dynamic> json) => _$JournalDayFromJson(json);

@override@JsonKey(defaultValue: 0) final  int lessonId;
@override@JsonKey(defaultValue: '') final  String groupName;
/// Calendar day of the lesson (Dushanbe).
@override@JsonKey(name: 'lessonDate', fromJson: parseDate) final  DateTime? date;
@override@JsonKey(name: 'dayOfWeek', fromJson: journalWeekday) final  Weekday? weekday;
@override@JsonKey(name: 'lessonType', fromJson: LessonType.fromValue) final  LessonType type;
@override@JsonKey(fromJson: LessonStatus.fromValue) final  LessonStatus status;
@override@JsonKey(defaultValue: false) final  bool canEdit;
@override@JsonKey(defaultValue: false) final  bool canSetHeld;
 final  List<JournalStudentEntry> _students;
@override@JsonKey(readValue: objectList, defaultValue: <JournalStudentEntry>[]) List<JournalStudentEntry> get students {
  if (_students is EqualUnmodifiableListView) return _students;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_students);
}

@override@JsonKey(fromJson: journalText) final  String? topic;
@override@JsonKey(fromJson: journalText) final  String? homework;
@override@JsonKey(fromJson: journalText) final  String? mentorName;
/// Teacher of this lesson; `null` when the payload has none (an old lesson).
@override final  int? mentorId;
/// `HH:mm`, or `null` when the lesson has no students (and so no time in the payload).
@override@JsonKey(readValue: _readLessonTime) final  String? startTime;
@override@JsonKey(readValue: _readLessonTime) final  String? endTime;

/// Create a copy of JournalDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalDayCopyWith<_JournalDay> get copyWith => __$JournalDayCopyWithImpl<_JournalDay>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalDay&&(identical(other.lessonId, lessonId) || other.lessonId == lessonId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.date, date) || other.date == date)&&(identical(other.weekday, weekday) || other.weekday == weekday)&&(identical(other.type, type) || other.type == type)&&(identical(other.status, status) || other.status == status)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.canSetHeld, canSetHeld) || other.canSetHeld == canSetHeld)&&const DeepCollectionEquality().equals(other.students, _students)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.homework, homework) || other.homework == homework)&&(identical(other.mentorName, mentorName) || other.mentorName == mentorName)&&(identical(other.mentorId, mentorId) || other.mentorId == mentorId)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lessonId,groupName,date,weekday,type,status,canEdit,canSetHeld,const DeepCollectionEquality().hash(_students),topic,homework,mentorName,mentorId,startTime,endTime);
}

@override
String toString() {
    return 'JournalDay(lessonId: $lessonId, groupName: $groupName, date: $date, weekday: $weekday, type: $type, status: $status, canEdit: $canEdit, canSetHeld: $canSetHeld, students: $students, topic: $topic, homework: $homework, mentorName: $mentorName, mentorId: $mentorId, startTime: $startTime, endTime: $endTime)';
}


}

/// @nodoc
abstract mixin class _$JournalDayCopyWith<$Res> implements $JournalDayCopyWith<$Res> {
  factory _$JournalDayCopyWith(_JournalDay value, $Res Function(_JournalDay) _then) = __$JournalDayCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int lessonId,@JsonKey(defaultValue: '') String groupName,@JsonKey(name: 'lessonDate', fromJson: parseDate) DateTime? date,@JsonKey(name: 'dayOfWeek', fromJson: journalWeekday) Weekday? weekday,@JsonKey(name: 'lessonType', fromJson: LessonType.fromValue) LessonType type,@JsonKey(fromJson: LessonStatus.fromValue) LessonStatus status,@JsonKey(defaultValue: false) bool canEdit,@JsonKey(defaultValue: false) bool canSetHeld,@JsonKey(readValue: objectList, defaultValue: <JournalStudentEntry>[]) List<JournalStudentEntry> students,@JsonKey(fromJson: journalText) String? topic,@JsonKey(fromJson: journalText) String? homework,@JsonKey(fromJson: journalText) String? mentorName, int? mentorId,@JsonKey(readValue: _readLessonTime) String? startTime,@JsonKey(readValue: _readLessonTime) String? endTime
});




}
/// @nodoc
class __$JournalDayCopyWithImpl<$Res>
    implements _$JournalDayCopyWith<$Res> {
  __$JournalDayCopyWithImpl(this._self, this._then);

  final _JournalDay _self;
  final $Res Function(_JournalDay) _then;

/// Create a copy of JournalDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lessonId = null,Object? groupName = null,Object? date = freezed,Object? weekday = freezed,Object? type = null,Object? status = null,Object? canEdit = null,Object? canSetHeld = null,Object? students = null,Object? topic = freezed,Object? homework = freezed,Object? mentorName = freezed,Object? mentorId = freezed,Object? startTime = freezed,Object? endTime = freezed,}) {
  return _then(_JournalDay(
lessonId: null == lessonId ? _self.lessonId : lessonId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,weekday: freezed == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as Weekday?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LessonType,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LessonStatus,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canSetHeld: null == canSetHeld ? _self.canSetHeld : canSetHeld // ignore: cast_nullable_to_non_nullable
as bool,students: null == students ? _self._students : students // ignore: cast_nullable_to_non_nullable
as List<JournalStudentEntry>,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String?,homework: freezed == homework ? _self.homework : homework // ignore: cast_nullable_to_non_nullable
as String?,mentorName: freezed == mentorName ? _self.mentorName : mentorName // ignore: cast_nullable_to_non_nullable
as String?,mentorId: freezed == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

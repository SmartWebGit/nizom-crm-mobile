// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_lesson.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalLesson {

@JsonKey(defaultValue: 0) int get id;/// Calendar day of the lesson (Dushanbe). `null` if the payload has no usable date.
@JsonKey(name: 'lessonDate', fromJson: parseDate) DateTime? get date;@JsonKey(name: 'dayOfWeek', fromJson: journalWeekday) Weekday? get weekday;@JsonKey(name: 'lessonType', fromJson: LessonType.fromValue) LessonType get type;@JsonKey(fromJson: LessonStatus.fromValue) LessonStatus get status;@JsonKey(defaultValue: false) bool get canEdit;@JsonKey(defaultValue: false) bool get canSetHeld;/// Who teaches the lesson (is paid for it).
 int? get mentorId;/// The teacher by the schedule (since 2026-11-26). Another than [mentorId]: a substitution.
 int? get scheduledMentorId;@JsonKey(fromJson: journalText) String? get scheduledMentorName;/// An extra lesson outside the schedule (journal.md §11).
 bool get isUnplanned;/// What the lesson was about and the homework given; only the month grid sends them.
@JsonKey(fromJson: journalText) String? get topic;@JsonKey(fromJson: journalText) String? get homework;
/// Create a copy of JournalLesson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalLessonCopyWith<JournalLesson> get copyWith => _$JournalLessonCopyWithImpl<JournalLesson>(this as JournalLesson, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JournalLesson;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalLesson&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.weekday, _this.weekday) || other.weekday == _this.weekday)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&(identical(other.canSetHeld, _this.canSetHeld) || other.canSetHeld == _this.canSetHeld)&&(identical(other.mentorId, _this.mentorId) || other.mentorId == _this.mentorId)&&(identical(other.scheduledMentorId, _this.scheduledMentorId) || other.scheduledMentorId == _this.scheduledMentorId)&&(identical(other.scheduledMentorName, _this.scheduledMentorName) || other.scheduledMentorName == _this.scheduledMentorName)&&(identical(other.isUnplanned, _this.isUnplanned) || other.isUnplanned == _this.isUnplanned)&&(identical(other.topic, _this.topic) || other.topic == _this.topic)&&(identical(other.homework, _this.homework) || other.homework == _this.homework));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalLesson;
  return Object.hash(runtimeType,_this.id,_this.date,_this.weekday,_this.type,_this.status,_this.canEdit,_this.canSetHeld,_this.mentorId,_this.scheduledMentorId,_this.scheduledMentorName,_this.isUnplanned,_this.topic,_this.homework);
}

@override
String toString() {
  final _this = this as JournalLesson;
  return 'JournalLesson(id: ${_this.id}, date: ${_this.date}, weekday: ${_this.weekday}, type: ${_this.type}, status: ${_this.status}, canEdit: ${_this.canEdit}, canSetHeld: ${_this.canSetHeld}, mentorId: ${_this.mentorId}, scheduledMentorId: ${_this.scheduledMentorId}, scheduledMentorName: ${_this.scheduledMentorName}, isUnplanned: ${_this.isUnplanned}, topic: ${_this.topic}, homework: ${_this.homework})';
}


}

/// @nodoc
abstract mixin class $JournalLessonCopyWith<$Res>  {
  factory $JournalLessonCopyWith(JournalLesson value, $Res Function(JournalLesson) _then) = _$JournalLessonCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(name: 'lessonDate', fromJson: parseDate) DateTime? date,@JsonKey(name: 'dayOfWeek', fromJson: journalWeekday) Weekday? weekday,@JsonKey(name: 'lessonType', fromJson: LessonType.fromValue) LessonType type,@JsonKey(fromJson: LessonStatus.fromValue) LessonStatus status,@JsonKey(defaultValue: false) bool canEdit,@JsonKey(defaultValue: false) bool canSetHeld, int? mentorId, int? scheduledMentorId,@JsonKey(fromJson: journalText) String? scheduledMentorName, bool isUnplanned,@JsonKey(fromJson: journalText) String? topic,@JsonKey(fromJson: journalText) String? homework
});




}
/// @nodoc
class _$JournalLessonCopyWithImpl<$Res>
    implements $JournalLessonCopyWith<$Res> {
  _$JournalLessonCopyWithImpl(this._self, this._then);

  final JournalLesson _self;
  final $Res Function(JournalLesson) _then;

/// Create a copy of JournalLesson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? date = freezed,Object? weekday = freezed,Object? type = null,Object? status = null,Object? canEdit = null,Object? canSetHeld = null,Object? mentorId = freezed,Object? scheduledMentorId = freezed,Object? scheduledMentorName = freezed,Object? isUnplanned = null,Object? topic = freezed,Object? homework = freezed,}) {
  return _then(JournalLesson(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,weekday: freezed == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as Weekday?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LessonType,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LessonStatus,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canSetHeld: null == canSetHeld ? _self.canSetHeld : canSetHeld // ignore: cast_nullable_to_non_nullable
as bool,mentorId: freezed == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int?,scheduledMentorId: freezed == scheduledMentorId ? _self.scheduledMentorId : scheduledMentorId // ignore: cast_nullable_to_non_nullable
as int?,scheduledMentorName: freezed == scheduledMentorName ? _self.scheduledMentorName : scheduledMentorName // ignore: cast_nullable_to_non_nullable
as String?,isUnplanned: null == isUnplanned ? _self.isUnplanned : isUnplanned // ignore: cast_nullable_to_non_nullable
as bool,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String?,homework: freezed == homework ? _self.homework : homework // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalLesson].
extension JournalLessonPatterns on JournalLesson {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalLesson value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalLesson() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalLesson value)  $default,){
final _that = this;
switch (_that) {
case _JournalLesson():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalLesson value)?  $default,){
final _that = this;
switch (_that) {
case _JournalLesson() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(name: 'lessonDate', fromJson: parseDate)  DateTime? date, @JsonKey(name: 'dayOfWeek', fromJson: journalWeekday)  Weekday? weekday, @JsonKey(name: 'lessonType', fromJson: LessonType.fromValue)  LessonType type, @JsonKey(fromJson: LessonStatus.fromValue)  LessonStatus status, @JsonKey(defaultValue: false)  bool canEdit, @JsonKey(defaultValue: false)  bool canSetHeld,  int? mentorId,  int? scheduledMentorId, @JsonKey(fromJson: journalText)  String? scheduledMentorName,  bool isUnplanned, @JsonKey(fromJson: journalText)  String? topic, @JsonKey(fromJson: journalText)  String? homework)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalLesson() when $default != null:
return $default(_that.id,_that.date,_that.weekday,_that.type,_that.status,_that.canEdit,_that.canSetHeld,_that.mentorId,_that.scheduledMentorId,_that.scheduledMentorName,_that.isUnplanned,_that.topic,_that.homework);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(name: 'lessonDate', fromJson: parseDate)  DateTime? date, @JsonKey(name: 'dayOfWeek', fromJson: journalWeekday)  Weekday? weekday, @JsonKey(name: 'lessonType', fromJson: LessonType.fromValue)  LessonType type, @JsonKey(fromJson: LessonStatus.fromValue)  LessonStatus status, @JsonKey(defaultValue: false)  bool canEdit, @JsonKey(defaultValue: false)  bool canSetHeld,  int? mentorId,  int? scheduledMentorId, @JsonKey(fromJson: journalText)  String? scheduledMentorName,  bool isUnplanned, @JsonKey(fromJson: journalText)  String? topic, @JsonKey(fromJson: journalText)  String? homework)  $default,) {final _that = this;
switch (_that) {
case _JournalLesson():
return $default(_that.id,_that.date,_that.weekday,_that.type,_that.status,_that.canEdit,_that.canSetHeld,_that.mentorId,_that.scheduledMentorId,_that.scheduledMentorName,_that.isUnplanned,_that.topic,_that.homework);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(name: 'lessonDate', fromJson: parseDate)  DateTime? date, @JsonKey(name: 'dayOfWeek', fromJson: journalWeekday)  Weekday? weekday, @JsonKey(name: 'lessonType', fromJson: LessonType.fromValue)  LessonType type, @JsonKey(fromJson: LessonStatus.fromValue)  LessonStatus status, @JsonKey(defaultValue: false)  bool canEdit, @JsonKey(defaultValue: false)  bool canSetHeld,  int? mentorId,  int? scheduledMentorId, @JsonKey(fromJson: journalText)  String? scheduledMentorName,  bool isUnplanned, @JsonKey(fromJson: journalText)  String? topic, @JsonKey(fromJson: journalText)  String? homework)?  $default,) {final _that = this;
switch (_that) {
case _JournalLesson() when $default != null:
return $default(_that.id,_that.date,_that.weekday,_that.type,_that.status,_that.canEdit,_that.canSetHeld,_that.mentorId,_that.scheduledMentorId,_that.scheduledMentorName,_that.isUnplanned,_that.topic,_that.homework);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _JournalLesson extends JournalLesson {
  const _JournalLesson({@JsonKey(defaultValue: 0) required this.id, @JsonKey(name: 'lessonDate', fromJson: parseDate) required this.date, @JsonKey(name: 'dayOfWeek', fromJson: journalWeekday) required this.weekday, @JsonKey(name: 'lessonType', fromJson: LessonType.fromValue) required this.type, @JsonKey(fromJson: LessonStatus.fromValue) required this.status, @JsonKey(defaultValue: false) required this.canEdit, @JsonKey(defaultValue: false) required this.canSetHeld, this.mentorId, this.scheduledMentorId, @JsonKey(fromJson: journalText) this.scheduledMentorName, this.isUnplanned = false, @JsonKey(fromJson: journalText) this.topic, @JsonKey(fromJson: journalText) this.homework}): super._();
  factory _JournalLesson.fromJson(Map<String, dynamic> json) => _$JournalLessonFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
/// Calendar day of the lesson (Dushanbe). `null` if the payload has no usable date.
@override@JsonKey(name: 'lessonDate', fromJson: parseDate) final  DateTime? date;
@override@JsonKey(name: 'dayOfWeek', fromJson: journalWeekday) final  Weekday? weekday;
@override@JsonKey(name: 'lessonType', fromJson: LessonType.fromValue) final  LessonType type;
@override@JsonKey(fromJson: LessonStatus.fromValue) final  LessonStatus status;
@override@JsonKey(defaultValue: false) final  bool canEdit;
@override@JsonKey(defaultValue: false) final  bool canSetHeld;
/// Who teaches the lesson (is paid for it).
@override final  int? mentorId;
/// The teacher by the schedule (since 2026-11-26). Another than [mentorId]: a substitution.
@override final  int? scheduledMentorId;
@override@JsonKey(fromJson: journalText) final  String? scheduledMentorName;
/// An extra lesson outside the schedule (journal.md §11).
@override@JsonKey() final  bool isUnplanned;
/// What the lesson was about and the homework given; only the month grid sends them.
@override@JsonKey(fromJson: journalText) final  String? topic;
@override@JsonKey(fromJson: journalText) final  String? homework;

/// Create a copy of JournalLesson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalLessonCopyWith<_JournalLesson> get copyWith => __$JournalLessonCopyWithImpl<_JournalLesson>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalLesson&&(identical(other.id, id) || other.id == id)&&(identical(other.date, date) || other.date == date)&&(identical(other.weekday, weekday) || other.weekday == weekday)&&(identical(other.type, type) || other.type == type)&&(identical(other.status, status) || other.status == status)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.canSetHeld, canSetHeld) || other.canSetHeld == canSetHeld)&&(identical(other.mentorId, mentorId) || other.mentorId == mentorId)&&(identical(other.scheduledMentorId, scheduledMentorId) || other.scheduledMentorId == scheduledMentorId)&&(identical(other.scheduledMentorName, scheduledMentorName) || other.scheduledMentorName == scheduledMentorName)&&(identical(other.isUnplanned, isUnplanned) || other.isUnplanned == isUnplanned)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.homework, homework) || other.homework == homework));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,date,weekday,type,status,canEdit,canSetHeld,mentorId,scheduledMentorId,scheduledMentorName,isUnplanned,topic,homework);
}

@override
String toString() {
    return 'JournalLesson(id: $id, date: $date, weekday: $weekday, type: $type, status: $status, canEdit: $canEdit, canSetHeld: $canSetHeld, mentorId: $mentorId, scheduledMentorId: $scheduledMentorId, scheduledMentorName: $scheduledMentorName, isUnplanned: $isUnplanned, topic: $topic, homework: $homework)';
}


}

/// @nodoc
abstract mixin class _$JournalLessonCopyWith<$Res> implements $JournalLessonCopyWith<$Res> {
  factory _$JournalLessonCopyWith(_JournalLesson value, $Res Function(_JournalLesson) _then) = __$JournalLessonCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(name: 'lessonDate', fromJson: parseDate) DateTime? date,@JsonKey(name: 'dayOfWeek', fromJson: journalWeekday) Weekday? weekday,@JsonKey(name: 'lessonType', fromJson: LessonType.fromValue) LessonType type,@JsonKey(fromJson: LessonStatus.fromValue) LessonStatus status,@JsonKey(defaultValue: false) bool canEdit,@JsonKey(defaultValue: false) bool canSetHeld, int? mentorId, int? scheduledMentorId,@JsonKey(fromJson: journalText) String? scheduledMentorName, bool isUnplanned,@JsonKey(fromJson: journalText) String? topic,@JsonKey(fromJson: journalText) String? homework
});




}
/// @nodoc
class __$JournalLessonCopyWithImpl<$Res>
    implements _$JournalLessonCopyWith<$Res> {
  __$JournalLessonCopyWithImpl(this._self, this._then);

  final _JournalLesson _self;
  final $Res Function(_JournalLesson) _then;

/// Create a copy of JournalLesson
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? date = freezed,Object? weekday = freezed,Object? type = null,Object? status = null,Object? canEdit = null,Object? canSetHeld = null,Object? mentorId = freezed,Object? scheduledMentorId = freezed,Object? scheduledMentorName = freezed,Object? isUnplanned = null,Object? topic = freezed,Object? homework = freezed,}) {
  return _then(_JournalLesson(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,weekday: freezed == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as Weekday?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LessonType,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LessonStatus,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canSetHeld: null == canSetHeld ? _self.canSetHeld : canSetHeld // ignore: cast_nullable_to_non_nullable
as bool,mentorId: freezed == mentorId ? _self.mentorId : mentorId // ignore: cast_nullable_to_non_nullable
as int?,scheduledMentorId: freezed == scheduledMentorId ? _self.scheduledMentorId : scheduledMentorId // ignore: cast_nullable_to_non_nullable
as int?,scheduledMentorName: freezed == scheduledMentorName ? _self.scheduledMentorName : scheduledMentorName // ignore: cast_nullable_to_non_nullable
as String?,isUnplanned: null == isUnplanned ? _self.isUnplanned : isUnplanned // ignore: cast_nullable_to_non_nullable
as bool,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String?,homework: freezed == homework ? _self.homework : homework // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

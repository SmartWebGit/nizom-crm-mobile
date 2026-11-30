// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_journal_comment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudentJournalComment {

@JsonKey(defaultValue: 0) int get id;@JsonKey(defaultValue: '') String get groupName;@JsonKey(defaultValue: '') String get comment;@JsonKey(defaultValue: 0) int get commentCategory;@JsonKey(defaultValue: '') String get commentAuthorName;@JsonKey(fromJson: parseDate) DateTime? get entryDate;
/// Create a copy of StudentJournalComment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentJournalCommentCopyWith<StudentJournalComment> get copyWith => _$StudentJournalCommentCopyWithImpl<StudentJournalComment>(this as StudentJournalComment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudentJournalComment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentJournalComment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.commentCategory, _this.commentCategory) || other.commentCategory == _this.commentCategory)&&(identical(other.commentAuthorName, _this.commentAuthorName) || other.commentAuthorName == _this.commentAuthorName)&&(identical(other.entryDate, _this.entryDate) || other.entryDate == _this.entryDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudentJournalComment;
  return Object.hash(runtimeType,_this.id,_this.groupName,_this.comment,_this.commentCategory,_this.commentAuthorName,_this.entryDate);
}

@override
String toString() {
  final _this = this as StudentJournalComment;
  return 'StudentJournalComment(id: ${_this.id}, groupName: ${_this.groupName}, comment: ${_this.comment}, commentCategory: ${_this.commentCategory}, commentAuthorName: ${_this.commentAuthorName}, entryDate: ${_this.entryDate})';
}


}

/// @nodoc
abstract mixin class $StudentJournalCommentCopyWith<$Res>  {
  factory $StudentJournalCommentCopyWith(StudentJournalComment value, $Res Function(StudentJournalComment) _then) = _$StudentJournalCommentCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: '') String comment,@JsonKey(defaultValue: 0) int commentCategory,@JsonKey(defaultValue: '') String commentAuthorName,@JsonKey(fromJson: parseDate) DateTime? entryDate
});




}
/// @nodoc
class _$StudentJournalCommentCopyWithImpl<$Res>
    implements $StudentJournalCommentCopyWith<$Res> {
  _$StudentJournalCommentCopyWithImpl(this._self, this._then);

  final StudentJournalComment _self;
  final $Res Function(StudentJournalComment) _then;

/// Create a copy of StudentJournalComment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? groupName = null,Object? comment = null,Object? commentCategory = null,Object? commentAuthorName = null,Object? entryDate = freezed,}) {
  return _then(StudentJournalComment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,commentCategory: null == commentCategory ? _self.commentCategory : commentCategory // ignore: cast_nullable_to_non_nullable
as int,commentAuthorName: null == commentAuthorName ? _self.commentAuthorName : commentAuthorName // ignore: cast_nullable_to_non_nullable
as String,entryDate: freezed == entryDate ? _self.entryDate : entryDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentJournalComment].
extension StudentJournalCommentPatterns on StudentJournalComment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentJournalComment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentJournalComment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentJournalComment value)  $default,){
final _that = this;
switch (_that) {
case _StudentJournalComment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentJournalComment value)?  $default,){
final _that = this;
switch (_that) {
case _StudentJournalComment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: '')  String comment, @JsonKey(defaultValue: 0)  int commentCategory, @JsonKey(defaultValue: '')  String commentAuthorName, @JsonKey(fromJson: parseDate)  DateTime? entryDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentJournalComment() when $default != null:
return $default(_that.id,_that.groupName,_that.comment,_that.commentCategory,_that.commentAuthorName,_that.entryDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: '')  String comment, @JsonKey(defaultValue: 0)  int commentCategory, @JsonKey(defaultValue: '')  String commentAuthorName, @JsonKey(fromJson: parseDate)  DateTime? entryDate)  $default,) {final _that = this;
switch (_that) {
case _StudentJournalComment():
return $default(_that.id,_that.groupName,_that.comment,_that.commentCategory,_that.commentAuthorName,_that.entryDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(defaultValue: '')  String groupName, @JsonKey(defaultValue: '')  String comment, @JsonKey(defaultValue: 0)  int commentCategory, @JsonKey(defaultValue: '')  String commentAuthorName, @JsonKey(fromJson: parseDate)  DateTime? entryDate)?  $default,) {final _that = this;
switch (_that) {
case _StudentJournalComment() when $default != null:
return $default(_that.id,_that.groupName,_that.comment,_that.commentCategory,_that.commentAuthorName,_that.entryDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StudentJournalComment implements StudentJournalComment {
  const _StudentJournalComment({@JsonKey(defaultValue: 0) required this.id, @JsonKey(defaultValue: '') required this.groupName, @JsonKey(defaultValue: '') required this.comment, @JsonKey(defaultValue: 0) required this.commentCategory, @JsonKey(defaultValue: '') required this.commentAuthorName, @JsonKey(fromJson: parseDate) this.entryDate});
  factory _StudentJournalComment.fromJson(Map<String, dynamic> json) => _$StudentJournalCommentFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(defaultValue: '') final  String groupName;
@override@JsonKey(defaultValue: '') final  String comment;
@override@JsonKey(defaultValue: 0) final  int commentCategory;
@override@JsonKey(defaultValue: '') final  String commentAuthorName;
@override@JsonKey(fromJson: parseDate) final  DateTime? entryDate;

/// Create a copy of StudentJournalComment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentJournalCommentCopyWith<_StudentJournalComment> get copyWith => __$StudentJournalCommentCopyWithImpl<_StudentJournalComment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentJournalComment&&(identical(other.id, id) || other.id == id)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.commentCategory, commentCategory) || other.commentCategory == commentCategory)&&(identical(other.commentAuthorName, commentAuthorName) || other.commentAuthorName == commentAuthorName)&&(identical(other.entryDate, entryDate) || other.entryDate == entryDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,groupName,comment,commentCategory,commentAuthorName,entryDate);
}

@override
String toString() {
    return 'StudentJournalComment(id: $id, groupName: $groupName, comment: $comment, commentCategory: $commentCategory, commentAuthorName: $commentAuthorName, entryDate: $entryDate)';
}


}

/// @nodoc
abstract mixin class _$StudentJournalCommentCopyWith<$Res> implements $StudentJournalCommentCopyWith<$Res> {
  factory _$StudentJournalCommentCopyWith(_StudentJournalComment value, $Res Function(_StudentJournalComment) _then) = __$StudentJournalCommentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(defaultValue: '') String groupName,@JsonKey(defaultValue: '') String comment,@JsonKey(defaultValue: 0) int commentCategory,@JsonKey(defaultValue: '') String commentAuthorName,@JsonKey(fromJson: parseDate) DateTime? entryDate
});




}
/// @nodoc
class __$StudentJournalCommentCopyWithImpl<$Res>
    implements _$StudentJournalCommentCopyWith<$Res> {
  __$StudentJournalCommentCopyWithImpl(this._self, this._then);

  final _StudentJournalComment _self;
  final $Res Function(_StudentJournalComment) _then;

/// Create a copy of StudentJournalComment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? groupName = null,Object? comment = null,Object? commentCategory = null,Object? commentAuthorName = null,Object? entryDate = freezed,}) {
  return _then(_StudentJournalComment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,commentCategory: null == commentCategory ? _self.commentCategory : commentCategory // ignore: cast_nullable_to_non_nullable
as int,commentAuthorName: null == commentAuthorName ? _self.commentAuthorName : commentAuthorName // ignore: cast_nullable_to_non_nullable
as String,entryDate: freezed == entryDate ? _self.entryDate : entryDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

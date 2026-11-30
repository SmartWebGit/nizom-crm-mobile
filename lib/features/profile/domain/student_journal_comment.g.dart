// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_journal_comment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudentJournalComment _$StudentJournalCommentFromJson(
  Map<String, dynamic> json,
) => _StudentJournalComment(
  id: (json['id'] as num?)?.toInt() ?? 0,
  groupName: json['groupName'] as String? ?? '',
  comment: json['comment'] as String? ?? '',
  commentCategory: (json['commentCategory'] as num?)?.toInt() ?? 0,
  commentAuthorName: json['commentAuthorName'] as String? ?? '',
  entryDate: parseDate(json['entryDate']),
);

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

part 'student_journal_comment.freezed.dart';
part 'student_journal_comment.g.dart';

/// A mentor comment about the student from the journal (`GET /api/Journal/student/{id}/comments`).
@Freezed(toJson: false)
abstract class StudentJournalComment with _$StudentJournalComment {
  const factory StudentJournalComment({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String groupName,
    @JsonKey(defaultValue: '') required String comment,
    @JsonKey(defaultValue: 0) required int commentCategory,
    @JsonKey(defaultValue: '') required String commentAuthorName,
    @JsonKey(fromJson: parseDate) DateTime? entryDate,
  }) = _StudentJournalComment;

  factory StudentJournalComment.fromJson(Map<String, dynamic> json) =>
      _$StudentJournalCommentFromJson(json);
}

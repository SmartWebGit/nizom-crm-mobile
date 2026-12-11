import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';

part 'mentor_conflict.freezed.dart';
part 'mentor_conflict.g.dart';

/// `code` of the 409 answer "the teacher already teaches another group at this time"
/// (`nizom-docs/api/clusters.md` §4). It is a warning, not a ban: the same request repeated with
/// `confirmMentorConflict: true` goes through and both lessons are paid.
const String mentorTimeConflictCode = 'MENTOR_TIME_CONFLICT';

/// `code` of the 409 answer "another group has the classroom at this time" (group create and edit,
/// `nizom-docs/api/groups.md`). A warning too: the same confirmation lets the group be saved.
const String classroomTimeConflictCode = 'CLASSROOM_TIME_CONFLICT';

/// One clash from `data.mentorConflicts[]`: what the user needs to decide, nothing else. The ids of
/// the teacher and of the other group come in the answer too, but are never shown.
@Freezed(toJson: false)
abstract class MentorConflict with _$MentorConflict {
  const factory MentorConflict({
    /// The day of the other lesson as the API sent it (read it with `parseDate` / `formatDate`).
    required Object? date,
    @JsonKey(fromJson: _text) required String mentorName,
    @JsonKey(fromJson: _text) required String groupName,

    /// `HH:mm:ss` as the API sent it (read it with `formatTime`).
    @JsonKey(fromJson: _optionalText) String? startTime,
    @JsonKey(fromJson: _optionalText) String? endTime,
  }) = _MentorConflict;

  factory MentorConflict.fromJson(Map<String, dynamic> json) =>
      _$MentorConflictFromJson(json);
}

String _text(Object? value) => value?.toString() ?? '';

String? _optionalText(Object? value) => value?.toString();

extension MentorConflictOnApiException on ApiException {
  bool get isMentorTimeConflict =>
      statusCode == 409 && code == mentorTimeConflictCode;

  /// Only the classroom is taken (the teacher is free).
  bool get isClassroomTimeConflict =>
      statusCode == 409 && code == classroomTimeConflictCode;

  /// The teacher or the classroom is busy: one confirmation saves anyway.
  bool get isTimeConflict => isMentorTimeConflict || isClassroomTimeConflict;

  /// The clashes listed in the answer; empty when the endpoint sent only a text.
  List<MentorConflict> get mentorConflicts {
    final body = data;
    if (body is! Map) return const [];
    final list = body['mentorConflicts'];
    if (list is! List) return const [];
    return [
      for (final item in list)
        if (item is Map<String, dynamic>) MentorConflict.fromJson(item),
    ];
  }
}

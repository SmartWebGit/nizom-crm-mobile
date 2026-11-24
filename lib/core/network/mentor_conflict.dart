import 'package:nizom_crm_mobile/core/network/api_exception.dart';

/// `code` of the 409 answer "the teacher already teaches another group at this time"
/// (`nizom-docs/api/clusters.md` §4). It is a warning, not a ban: the same request repeated with
/// `confirmMentorConflict: true` goes through and both lessons are paid.
const String mentorTimeConflictCode = 'MENTOR_TIME_CONFLICT';

/// One clash from `data.mentorConflicts[]`: what the user needs to decide, nothing else. The ids of
/// the teacher and of the other group come in the answer too, but are never shown.
class MentorConflict {
  const MentorConflict({
    required this.date,
    required this.mentorName,
    required this.groupName,
    this.startTime,
    this.endTime,
  });

  factory MentorConflict.fromJson(Map<String, dynamic> json) {
    return MentorConflict(
      date: json['date'],
      mentorName: json['mentorName']?.toString() ?? '',
      groupName: json['groupName']?.toString() ?? '',
      startTime: json['startTime']?.toString(),
      endTime: json['endTime']?.toString(),
    );
  }

  /// The day of the other lesson as the API sent it (read it with `parseDate` / `formatDate`).
  final Object? date;
  final String mentorName;
  final String groupName;

  /// `HH:mm:ss` as the API sent it (read it with `formatTime`).
  final String? startTime;
  final String? endTime;
}

extension MentorConflictOnApiException on ApiException {
  bool get isMentorTimeConflict =>
      statusCode == 409 && code == mentorTimeConflictCode;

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

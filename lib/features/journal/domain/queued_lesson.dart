import 'package:nizom_crm_mobile/core/utils/date.dart';

/// A journal save that could not reach the server and waits in the phone for a connection
/// (DESIGN.md, "Офлайн"). The [body] is exactly what `PATCH /Journal/lesson/{id}/batch` takes, so
/// nothing is rebuilt from models when it is sent later.
class QueuedLesson {
  const QueuedLesson({
    required this.userId,
    required this.groupId,
    required this.lessonId,
    required this.body,
    required this.queuedAt,
  });

  factory QueuedLesson.fromJson(Map<String, dynamic> json) => QueuedLesson(
    userId: json['userId'] as String? ?? '',
    groupId: (json['groupId'] as num?)?.toInt() ?? 0,
    lessonId: (json['lessonId'] as num?)?.toInt() ?? 0,
    body: Map<String, dynamic>.from(json['body'] as Map? ?? const {}),
    queuedAt:
        parseDate(json['queuedAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
  );

  /// Whose changes: a queue is never sent under another account.
  final String userId;
  final int groupId;
  final int lessonId;
  final Map<String, dynamic> body;
  final DateTime queuedAt;

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'groupId': groupId,
    'lessonId': lessonId,
    'body': body,
    'queuedAt': queuedAt.toIso8601String(),
  };

  /// This entry with [newer] (a later save of the same lesson) on top: lesson fields of the newer
  /// one win, and cells are merged field by field, so marks queued earlier are not lost when the
  /// mentor saves again from a fresh screen.
  QueuedLesson mergedWith(QueuedLesson newer) {
    final merged = {...body, ...newer.body}..remove('entries');
    final cells = <int, Map<String, dynamic>>{};
    for (final source in [body, newer.body]) {
      for (final cell in (source['entries'] as List? ?? const [])) {
        final map = Map<String, dynamic>.from(cell as Map);
        final id = (map['entryId'] as num).toInt();
        cells[id] = {...?cells[id], ...map};
      }
    }
    if (cells.isNotEmpty) merged['entries'] = cells.values.toList();
    return QueuedLesson(
      userId: newer.userId,
      groupId: newer.groupId,
      lessonId: newer.lessonId,
      body: merged,
      queuedAt: queuedAt,
    );
  }
}

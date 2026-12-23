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

  /// The same changes without the new lesson type and without the grades put on its scale: what is
  /// still safe to send when the server asks before it resets the lesson's grades. In the queue
  /// there is nobody to ask, and the marks must not be lost because of it.
  QueuedLesson withoutLessonType() {
    final rest = {...body}
      ..remove('lessonType')
      ..remove('confirmGradeReset')
      ..remove('entries');
    final cells = [
      for (final cell in (body['entries'] as List? ?? const []))
        Map<String, dynamic>.from(cell as Map)..remove('grade'),
    ];
    // A cell with nothing but its id says nothing.
    cells.removeWhere((cell) => cell.length < 2);
    if (cells.isNotEmpty) rest['entries'] = cells;
    return QueuedLesson(
      userId: userId,
      groupId: groupId,
      lessonId: lessonId,
      body: rest,
      queuedAt: queuedAt,
    );
  }

  bool get _hasGrades => (body['entries'] as List? ?? const []).any(
    (cell) => (cell as Map).containsKey('grade'),
  );

  /// This entry with [newer] (a later save of the same lesson) on top: lesson fields of the newer
  /// one win, and cells are merged field by field, so marks queued earlier are not lost when the
  /// mentor saves again from a fresh screen.
  ///
  /// Grades go only with the lesson type they were typed for: a 9 out of 10 must not be sent as a 9
  /// out of 100. A later save on another scale takes the older type and grades out.
  QueuedLesson mergedWith(QueuedLesson newer) {
    final type = newer.body['lessonType'];
    final rescaled =
        type != body['lessonType'] && (type != null || newer._hasGrades);
    final older = rescaled ? withoutLessonType().body : body;
    final merged = {...older, ...newer.body}..remove('entries');
    final cells = <int, Map<String, dynamic>>{};
    for (final source in [older, newer.body]) {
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

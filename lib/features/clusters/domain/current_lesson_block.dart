import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// The block of lessons of a subgroup "by dates" that still has lessons from tomorrow on
/// (`currentLessonBlock`, `nizom-docs/api/clusters.md` §3.1). New dates later than [to] either
/// continue it or open the next block.
class CurrentLessonBlock {
  const CurrentLessonBlock({
    required this.name,
    required this.to,
    required this.lessonsLeft,
  });

  factory CurrentLessonBlock.fromJson(Map<String, dynamic> json) =>
      CurrentLessonBlock(
        name: trimmedString(json['name']),
        to: parseDay(json['to']),
        lessonsLeft: looseInt(json['lessonsLeft']) ?? 0,
      );

  /// As the server words it: "Block 1: 1–5 December".
  final String name;

  /// Its last lesson.
  final DateTime? to;
  final int lessonsLeft;
}

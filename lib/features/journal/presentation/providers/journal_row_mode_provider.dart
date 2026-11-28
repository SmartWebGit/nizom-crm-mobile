import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the right side of a student row shows on the day: the four attendance keys, or the grade.
enum JournalRowMode { attendance, grades }

/// The row mode picked on the summary card, per group. Starts on attendance (the first thing a
/// mentor does in a lesson) and dies with the screen.
final journalRowModeProvider = StateProvider.autoDispose
    .family<JournalRowMode, int>((ref, groupId) => JournalRowMode.attendance);

/// What the plates of the month table show, per group: the attendance icons or the grades.
final journalMonthLayerProvider = StateProvider.autoDispose
    .family<JournalRowMode, int>((ref, groupId) => JournalRowMode.attendance);

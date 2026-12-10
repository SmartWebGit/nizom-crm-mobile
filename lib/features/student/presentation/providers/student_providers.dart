import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/student/data/student_repository.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_recent_lesson.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_upcoming_lesson.dart';

/// The `Student.Id` of the signed-in student (the `nameid` claim, not the account's `UserId`), or
/// `null` for any other role or a token without it.
final selfStudentIdProvider = Provider<int?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null || user.role != Role.student) return null;
  final id = looseInt(user.principalId);
  return id != null && id > 0 ? id : null;
});

/// The student's coming lessons, as many as the server gives (home and schedule share them).
/// Empty without a student.
final studentUpcomingLessonsProvider =
    FutureProvider.autoDispose<List<StudentUpcomingLesson>>((ref) {
      final id = ref.watch(selfStudentIdProvider);
      if (id == null) return const [];
      return ref.watch(studentRepositoryProvider).upcomingLessons(id);
    });

/// The newest five past lessons with their homework and the student's mark.
final studentRecentLessonsProvider =
    FutureProvider.autoDispose<List<StudentRecentLesson>>((ref) {
      final id = ref.watch(selfStudentIdProvider);
      if (id == null) return const [];
      return ref.watch(studentRepositoryProvider).recentLessons(id);
    });

/// How many past lessons the group screen shows.
const int studentGroupLessonsShown = 5;

/// The student's newest past lessons of one group, for the group screen: the server's last
/// [StudentRepository.maxLessons] over every group, narrowed to [groupId]. Empty without a student.
///
/// `recent-lessons` has no group filter (`api/students.md` §12.1), so a student with many groups
/// may see fewer than five here, or none, when the newest 50 lessons are all from other groups.
final studentGroupLessonsProvider = FutureProvider.autoDispose
    .family<List<StudentRecentLesson>, int>((ref, groupId) async {
      final id = ref.watch(selfStudentIdProvider);
      if (id == null) return const [];
      final lessons = await ref
          .watch(studentRepositoryProvider)
          .recentLessons(id, limit: StudentRepository.maxLessons);
      return [
        for (final lesson in lessons)
          if (lesson.groupId == groupId) lesson,
      ].take(studentGroupLessonsShown).toList();
    });

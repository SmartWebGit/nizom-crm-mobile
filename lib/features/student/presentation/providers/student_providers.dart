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

/// The next lessons of any student, for the staff's card of them.
final studentNextLessonsProvider = FutureProvider.autoDispose
    .family<List<StudentUpcomingLesson>, int>(
      (ref, studentId) => ref
          .watch(studentRepositoryProvider)
          .upcomingLessons(studentId, limit: studentNextLessonsShown),
    );

/// Enough to answer "when is the next lesson": about a week of them.
const int studentNextLessonsShown = 5;

/// The newest five past lessons with their homework and the student's mark.
final studentRecentLessonsProvider =
    FutureProvider.autoDispose<List<StudentRecentLesson>>((ref) {
      final id = ref.watch(selfStudentIdProvider);
      if (id == null) return const [];
      return ref.watch(studentRepositoryProvider).recentLessons(id);
    });

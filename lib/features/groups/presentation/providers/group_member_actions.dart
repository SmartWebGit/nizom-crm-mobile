import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/groups/data/group_extras_repository.dart';
import 'package:nizom_crm_mobile/features/groups/data/student_group_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/mentor_assignment.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_actions.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/my_students_provider.dart';

final groupMemberActionsProvider = Provider<GroupMemberActions>(
  GroupMemberActions.new,
);

/// The extra teachers of group `id`.
final groupMentorsProvider = FutureProvider.autoDispose
    .family<List<MentorAssignment>, int>(
      (ref, groupId) =>
          ref.watch(groupExtrasRepositoryProvider).mentors(groupId),
    );

/// Who is in a group and on what terms: students in and out, their discounts, the extra teachers.
/// The group, the students' list and their cards reload here.
class GroupMemberActions {
  GroupMemberActions(this._ref);

  final Ref _ref;

  StudentGroupRepository get _members =>
      _ref.read(studentGroupRepositoryProvider);

  GroupExtrasRepository get _extras => _ref.read(groupExtrasRepositoryProvider);

  Future<void> addStudents(
    int groupId,
    List<int> studentIds, {
    FirstPeriod? firstPeriod,
  }) async {
    await _members.addStudents(groupId, studentIds, firstPeriod: firstPeriod);
    _reload(groupId, studentIds);
  }

  /// See [StudentGroupRepository.transfer].
  Future<String?> transfer(
    int fromGroupId,
    int toGroupId,
    List<int> studentIds, {
    FirstPeriod? firstPeriod,
  }) async {
    final summary = await _members.transfer(
      fromGroupId,
      toGroupId,
      studentIds,
      firstPeriod: firstPeriod,
    );
    _reload(fromGroupId, studentIds);
    reloadGroupData(_ref, toGroupId);
    return summary;
  }

  Future<void> leave(int groupId, int studentId, String reason) async {
    await _members.leave(studentId, groupId, reason);
    _reload(groupId, [studentId]);
  }

  Future<void> bringBack(int groupId, int studentId) async {
    await _members.bringBack(studentId, groupId);
    _reload(groupId, [studentId]);
  }

  Future<void> remove(int groupId, int studentId) async {
    await _members.remove(studentId, groupId);
    _reload(groupId, [studentId]);
  }

  Future<void> setDiscount(int groupId, int studentId, num amount) async {
    await _extras.setDiscount(studentId, groupId, amount);
    _reload(groupId, [studentId]);
  }

  Future<void> removeDiscount(
    int groupId,
    int studentId,
    int discountId,
  ) async {
    await _extras.removeDiscount(discountId);
    _reload(groupId, [studentId]);
  }

  Future<void> addMentors(int groupId, List<int> mentorIds) async {
    await _extras.addMentors(groupId, mentorIds);
    _ref.invalidate(groupMentorsProvider(groupId));
    reloadGroupData(_ref, groupId);
  }

  Future<void> removeMentor(int groupId, int assignmentId) async {
    await _extras.removeMentor(assignmentId);
    _ref.invalidate(groupMentorsProvider(groupId));
    reloadGroupData(_ref, groupId);
  }

  void _reload(int groupId, List<int> studentIds) {
    reloadGroupData(_ref, groupId);
    _ref.invalidate(myStudentsProvider);
    for (final id in studentIds) {
      _ref
        ..invalidate(studentDetailProvider(id))
        ..invalidate(studentGroupsOverviewProvider(id));
    }
  }
}

import 'package:nizom_crm_mobile/core/permissions/role.dart';

/// Whether [role] may open a student's card: the people who teach or manage the group. A student
/// does not look into another student's month.
bool canOpenStudentCard(Role? role) =>
    role == Role.superAdmin ||
    role == Role.admin ||
    role == Role.manager ||
    role == Role.mentor;

/// Whether [role] sees the group as one of its students: their own lessons and the rating by
/// points, without the class list, the journal and anyone else's attendance.
bool seesGroupAsMember(Role? role) => role == Role.student;

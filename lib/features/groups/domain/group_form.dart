import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

/// What the group form sends to `POST /api/Group` and `PUT /api/Group/{id}`
/// (`nizom-docs/api/groups.md`). `PUT` replaces the group whole, so the edit form sends every
/// field, the current classroom too: a missing `ClassroomId` takes the classroom off.
class GroupForm {
  const GroupForm({
    required this.name,
    required this.courseId,
    required this.mentorId,
    required this.lessonDays,
    required this.lessonStart,
    required this.lessonEnd,
    this.classroomId,
    this.description = '',
  });

  final String name;
  final String description;
  final int courseId;
  final int mentorId;
  final int? classroomId;
  final Set<Weekday> lessonDays;
  final TimeOfDay lessonStart;
  final TimeOfDay lessonEnd;

  /// The `multipart/form-data` fields as the backend names them. The picture is not sent, so the
  /// group keeps the one it has.
  Map<String, String> toFields({required bool confirmConflicts}) => {
    'Name': name,
    'Description': description,
    'CourseId': '$courseId',
    'MentorId': '$mentorId',
    if (classroomId != null) 'ClassroomId': '$classroomId',
    'LessonDays': groupLessonDaysValue(lessonDays),
    'LessonStartTime': formatTime(lessonStart),
    'LessonEndTime': formatTime(lessonEnd),
    'ConfirmMentorConflicts': '$confirmConflicts',
  };
}

/// Limits of the form's fields. The backend checks the name only for being there; 100 keeps it
/// readable on a card.
abstract final class GroupFormRules {
  static const nameMax = 100;
  static const descriptionMax = 500;

  /// The lessons end after they start, on the same day.
  static bool endsAfterStart(TimeOfDay start, TimeOfDay end) =>
      end.hour * 60 + end.minute > start.hour * 60 + start.minute;
}

/// `{monday, wednesday, friday}` -> `"1,3,5"`, in week order.
String groupLessonDaysValue(Set<Weekday> days) => [
  for (final day in Weekday.values)
    if (days.contains(day)) day.number,
].join(',');

/// Whether [role] creates and edits course groups in the app: the branch's admin and manager.
/// A SuperAdmin may too on the web, but has no branch of their own there and picks one per group:
/// that stays on the web.
bool canManageGroups(Role? role) => role == Role.admin || role == Role.manager;

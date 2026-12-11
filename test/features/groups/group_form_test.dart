import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_form.dart';

void main() {
  const form = GroupForm(
    name: 'English A1',
    description: 'Утро',
    courseId: 9,
    mentorId: 17,
    classroomId: 4,
    lessonDays: {Weekday.friday, Weekday.monday, Weekday.wednesday},
    lessonStart: TimeOfDay(hour: 9, minute: 5),
    lessonEnd: TimeOfDay(hour: 10, minute: 30),
  );

  test('sends the fields as the backend names them, days in week order', () {
    expect(form.toFields(confirmConflicts: false), {
      'Name': 'English A1',
      'Description': 'Утро',
      'CourseId': '9',
      'MentorId': '17',
      'ClassroomId': '4',
      'LessonDays': '1,3,5',
      'LessonStartTime': '09:05',
      'LessonEndTime': '10:30',
      'ConfirmMentorConflicts': 'false',
    });
  });

  test('no classroom: the field is left out, so PUT takes it off', () {
    const bare = GroupForm(
      name: 'A',
      courseId: 1,
      mentorId: 2,
      lessonDays: {Weekday.sunday},
      lessonStart: TimeOfDay(hour: 18, minute: 0),
      lessonEnd: TimeOfDay(hour: 19, minute: 0),
    );
    final fields = bare.toFields(confirmConflicts: true);
    expect(fields.containsKey('ClassroomId'), isFalse);
    expect(fields['LessonDays'], '7');
    expect(fields['ConfirmMentorConflicts'], 'true');
  });

  test('the end must come after the start', () {
    const nine = TimeOfDay(hour: 9, minute: 0);
    expect(
      GroupFormRules.endsAfterStart(nine, const TimeOfDay(hour: 9, minute: 1)),
      isTrue,
    );
    expect(GroupFormRules.endsAfterStart(nine, nine), isFalse);
    expect(
      GroupFormRules.endsAfterStart(nine, const TimeOfDay(hour: 8, minute: 59)),
      isFalse,
    );
  });

  test('only the branch admin and manager edit groups in the app', () {
    expect(canManageGroups(Role.admin), isTrue);
    expect(canManageGroups(Role.manager), isTrue);
    expect(canManageGroups(Role.superAdmin), isFalse);
    expect(canManageGroups(Role.mentor), isFalse);
    expect(canManageGroups(Role.student), isFalse);
    expect(canManageGroups(null), isFalse);
  });

  test('the group knows its course id for the edit form', () {
    final group = Group.fromJson({
      'id': 41,
      'course': {'id': 9, 'courseName': 'Английский'},
    });
    expect(group.courseId, 9);
    expect(group.courseName, 'Английский');
    expect(Group.fromJson({'id': 1}).courseId, isNull);
  });
}

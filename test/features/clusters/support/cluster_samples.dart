/// A subgroup as the server sends it.
Map<String, dynamic> subgroupJson(
  int groupId,
  String subject, {
  int status = 0,
  bool expired = false,
}) => {
  'groupId': groupId,
  'name': 'Кластер 5 — $subject',
  'subjectId': 3,
  'subjectName': subject,
  'mentorId': 7,
  'mentorName': 'Каримов А.',
  'mentors': [
    {'id': 7, 'fullName': 'Каримов А.'},
    {'id': 12, 'fullName': 'Рахим М.'},
  ],
  'classroomName': 'Кабинет 204',
  'lessonDays': '3,1',
  'lessonStartTime': '14:00:00',
  'lessonEndTime': '15:30:00',
  'scheduleExpired': expired,
  'status': status,
  'useExplicitLessonDates': false,
};

/// A cluster group with two subjects: physics (group 120) and chemistry (group 121).
Map<String, dynamic> clusterJson({List<Map<String, dynamic>>? subgroups}) => {
  'id': 4,
  'name': 'Кластер 5',
  'clusterId': 2,
  'clusterName': 'Медицина',
  'status': 0,
  'started': true,
  'startDate': '2026-09-01T00:00:00+00:00',
  'endDate': '2027-05-31T00:00:00+00:00',
  'studentCount': 24,
  'subgroupCount': 2,
  'subgroups':
      subgroups ?? [subgroupJson(120, 'Физика'), subgroupJson(121, 'Химия')],
};

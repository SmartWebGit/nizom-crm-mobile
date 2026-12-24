/// Server answers of the dashboard tabs shared by the dashboard tests
/// (`nizom-docs/api/dashboard.md`, `course-income-stats.md`, `classrooms-schedule.md`).
const moneyDaysBody = {
  'statusCode': 200,
  'data': [
    {'date': '2026-12-01', 'income': 3000, 'expense': 1000},
    {'date': '2026-12-02', 'income': 0, 'expense': 0},
    {'date': '2026-12-03', 'income': 2000, 'expense': 500},
  ],
};

/// `nizom-docs/api/reports.md`, "Аналитика": the same period against the one before.
const moneyAnalyticsBody = {
  'statusCode': 200,
  'data': {
    'from': '2026-12-01',
    'to': '2026-12-03',
    'previousFrom': '2026-11-28',
    'previousTo': '2026-11-30',
    'cards': [
      {
        'key': 'cashIncome',
        'title': 'Доход',
        'type': 'money',
        'value': 5000,
        'deltaPercent': 25,
      },
      {
        'key': 'expense',
        'title': 'Расходы',
        'type': 'money',
        'value': 1500,
        'deltaPercent': 8.3,
      },
      {
        'key': 'net',
        'title': 'Чистый доход',
        'type': 'money',
        'value': 3500,
        'deltaPercent': 40,
      },
    ],
    'charts': [
      {
        'key': 'cashFlow',
        'title': 'Доход и расход',
        'series': [
          {'key': 'income', 'title': 'Доход'},
          {'key': 'expense', 'title': 'Расход'},
        ],
        'points': [
          {
            'label': '01.12.2026',
            'values': {'income': 3000, 'expense': 1000},
          },
        ],
      },
      {
        'key': 'expenseByCategory',
        'title': 'Расходы по категориям',
        'series': [
          {'key': 'amount', 'title': 'Сумма'},
        ],
        'points': [
          {
            'label': 'Аренда',
            'values': {'amount': 1000},
          },
          {
            'label': 'Реклама',
            'values': {'amount': 500},
          },
        ],
      },
      {
        'key': 'incomeByMethod',
        'title': 'Доход по способам оплаты',
        'series': [
          {'key': 'amount', 'title': 'Сумма'},
        ],
        'points': [
          {
            'label': 'Наличные',
            'values': {'amount': 5000},
          },
        ],
      },
    ],
  },
};

const paymentStatusBody = {
  'statusCode': 200,
  'data': {
    'summary': {
      'totalStudents': 40,
      'paidStudents': 30,
      'debtStudents': 10,
      'expectedAmount': 20000,
      'paidAmount': 15000,
      'debtAmount': 5000,
      'paidPercentage': 75,
    },
  },
};

const courseIncomeBody = {
  'statusCode': 200,
  'data': [
    {
      'courseName': 'Математика',
      'activeGroupsCount': 1,
      'totalStudentsCount': 8,
      'expectedMonthlyIncome': 4000,
      'actualMonthlyIncome': 3000,
    },
    {
      'courseName': 'Английский',
      'isCluster': true,
      'activeGroupsCount': 3,
      'totalStudentsCount': 25,
      'expectedMonthlyIncome': 12000,
      'actualMonthlyIncome': 9000,
      'mentorSalaryExpense': 4000,
      'netIncome': 5000,
    },
  ],
};

const trendsBody = {
  'statusCode': 200,
  'data': {
    'months': [
      {
        'month': '2026-11',
        'income': 18000,
        'expense': 9000,
        'collectionRate': 82,
        'activeStudents': 120,
        'joinedStudents': 10,
        'leftStudents': 4,
        'attendancePercent': 91,
      },
      {
        'month': '2026-12',
        'isCurrent': true,
        'income': 8000,
        'expense': 3000,
        'collectionRate': 40,
        'activeStudents': 125,
        'joinedStudents': 6,
        'leftStudents': 1,
        'attendancePercent': 88,
      },
    ],
  },
};

const groupAttendanceBody = {
  'statusCode': 200,
  'data': {
    'summary': {
      'totalEligibleGroups': 1,
      'totalStudents': 10,
      'totalArrived': 7,
      'totalLate': 1,
      'totalAbsent': 2,
    },
    'items': [
      {
        'groupId': 4,
        'groupName': 'Англ A1',
        'courseName': 'Английский',
        'lessonStartTime': '09:00:00',
        'lessonEndTime': '10:30:00',
        'totalStudents': 10,
        'arrivedCount': 7,
        'lateCount': 1,
        'absentCount': 2,
        'absentStudents': [
          {
            'studentId': 8,
            'fullName': 'Сино Раҳимова',
            'consecutiveAbsentDays': 3,
            'groupName': 'Англ A1',
          },
        ],
      },
    ],
  },
};

const coursesBody = {
  'statusCode': 200,
  'data': [
    {'id': 2, 'courseName': 'Английский'},
  ],
};

const dayLessonsBody = {
  'statusCode': 200,
  'data': {
    'summary': {'totalLessons': 2, 'filledCount': 1, 'missingCount': 1},
    'items': [
      {
        'lessonId': 1,
        'groupId': 4,
        'groupName': 'Англ A1',
        'mentorName': 'Шамсиддин Каримов',
        'scheduledMentorName': 'Нилуфар Саидова',
        'mentorId': 3,
        'scheduledMentorId': 6,
        'classroomName': 'Каб. 2',
        'startTime': '09:00:00',
        'endTime': '10:30:00',
        'status': 0,
      },
      {
        'lessonId': 2,
        'groupId': 5,
        'groupName': 'Матем 7',
        'startTime': '11:00:00',
        'endTime': '12:00:00',
        'status': 5,
      },
    ],
  },
};

const timelineBody = {
  'statusCode': 200,
  'data': {
    'stats': {
      'lessonsToday': 3,
      'totalClassrooms': 2,
      'freeClassroomsNow': 1,
      'activeGroups': 3,
      'conflictGroupsCount': 2,
      'occupancyPercent': 37.5,
    },
    'classrooms': [
      {
        'name': 'Каб. 1',
        'capacity': 12,
        'isAvailableNow': false,
        'lessons': [
          {
            'groupId': 7,
            'groupName': 'Физика 9',
            'mentorName': 'Шамсиддин Каримов',
            'startTime': '14:00:00',
            'endTime': '15:30:00',
            'isConflict': true,
            'conflictGroupNames': ['Химия 8'],
          },
          {
            'groupId': 4,
            'groupName': 'Англ A1',
            'startTime': '09:00:00',
            'endTime': '10:30:00',
          },
        ],
      },
      {'name': 'Каб. 2', 'isAvailableNow': true, 'lessons': []},
    ],
  },
};

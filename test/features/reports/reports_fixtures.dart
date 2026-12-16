/// Server answers of `/api/Reports` shared by the reports tests (`nizom-docs/api/reports.md`).
const catalogBody = {
  'statusCode': 200,
  'data': {
    'reports': [
      {
        'key': 'payments',
        'section': 'finance',
        'sectionTitle': 'Финансы',
        'title': 'Платежи',
        'period': {'type': 'range', 'required': true, 'maxDays': 366},
        'filters': [
          {
            'key': 'method',
            'title': 'Способ оплаты',
            'type': 'multiselect',
            'options': [
              {'value': 'cash', 'title': 'Наличные'},
              {'value': 'card', 'title': 'Карта'},
            ],
          },
          {
            'key': 'groupId',
            'title': 'Группа',
            'type': 'select',
            'source': 'groups',
            'dependsOn': ['courseId'],
          },
          {'key': 'weird', 'title': 'Новое', 'type': 'heatmap'},
        ],
        'groupings': [
          {'key': 'byDay', 'title': 'По дням'},
        ],
      },
      {
        'key': 'debts',
        'section': 'students',
        'sectionTitle': 'Студенты',
        'title': 'Долги студентов',
        'period': {'type': 'month'},
      },
      {'key': '', 'title': 'Без ключа'},
    ],
  },
};

const runBody = {
  'statusCode': 200,
  'pageNumber': 1,
  'pageSize': 30,
  'totalPages': 1,
  'totalRecords': 2,
  'data': {
    'title': 'Платежи',
    'periodTitle': '1–15 декабря 2026',
    'columns': [
      {'key': 'student', 'title': 'Студент', 'type': 'text'},
      {'key': 'amount', 'title': 'Сумма', 'type': 'money'},
      {'key': 'state', 'title': 'Статус', 'type': 'status'},
    ],
    'summary': [
      {
        'key': 'total',
        'title': 'Всего оплат',
        'valueType': 'money',
        'value': 1500,
      },
    ],
    'totals': {'amount': 1500},
    'rows': [
      {
        'student': 'Фаридун Эшонов',
        'amount': 1000,
        'state': {'text': 'Проведён', 'tone': 'success'},
        '_ref': {'type': 'student', 'id': 5},
      },
      {'student': 'Мадина Каримова', 'amount': 500, 'state': null},
    ],
  },
};

const analyticsBody = {
  'statusCode': 200,
  'data': {
    'from': '2026-12-01',
    'to': '2026-12-15',
    'previousFrom': '2026-11-16',
    'previousTo': '2026-11-30',
    'cards': [
      {
        'key': 'income',
        'title': 'Доход',
        'valueType': 'money',
        'value': 12000,
        'previousValue': 10000,
        'deltaPercent': 20,
        'link': {
          'reportKey': 'payments',
          'request': {
            'period': {'from': '2026-12-01', 'to': '2026-12-15'},
            'filters': {
              'method': ['cash'],
              'empty': '',
            },
          },
        },
      },
    ],
    'charts': [
      {
        'key': 'incomeByCourse',
        'title': 'Доход по курсам',
        'series': [
          {'key': 'income', 'title': 'Доход', 'valueType': 'money'},
        ],
        'points': [
          {
            'label': 'Английский',
            'values': {'income': 8000},
          },
          {
            'label': 'Математика',
            'values': {'income': 4000},
          },
        ],
      },
    ],
  },
};

const attentionBody = {
  'statusCode': 200,
  'data': {
    'items': [
      {
        'key': 'oldDebts',
        'title': 'Долги старше 30 дней',
        'severity': 'critical',
        'count': 4,
        'valueType': 'money',
        'value': 2400,
        'link': {
          'reportKey': 'debts',
          'request': {
            'filters': {'minDays': 30},
          },
        },
      },
      {
        'key': 'smallGroups',
        'title': 'Маленькие группы',
        'severity': 'warning',
        'count': 2,
      },
    ],
  },
};

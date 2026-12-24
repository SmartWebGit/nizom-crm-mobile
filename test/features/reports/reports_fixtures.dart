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
        'columns': [
          {
            'key': 'student',
            'title': 'Студент',
            'type': 'text',
            'default': true,
            'required': true,
            'sortable': true,
          },
          {
            'key': 'amount',
            'title': 'Сумма',
            'type': 'money',
            'default': true,
            'required': false,
            'sortable': true,
          },
          {
            'key': 'paidAt',
            'title': 'Дата оплаты',
            'type': 'date',
            'default': false,
            'required': false,
            'sortable': true,
          },
          {
            'key': 'comment',
            'title': 'Комментарий',
            'type': 'text',
            'default': false,
            'required': false,
            'sortable': false,
          },
        ],
        'defaultSort': {'key': 'paidAt', 'direction': 'desc'},
        'groupings': [
          {
            'key': 'byDay',
            'title': 'По дням',
            'columns': [
              {
                'key': 'day',
                'title': 'День',
                'type': 'date',
                'default': true,
                'required': true,
                'sortable': true,
              },
            ],
          },
        ],
      },
      {
        'key': 'debts',
        'section': 'students',
        'sectionTitle': 'Студенты',
        'title': 'Долги студентов',
        'period': {'type': 'month'},
        'filters': [
          {'key': 'search', 'title': 'Имя или телефон', 'type': 'text'},
          {'key': 'onlyActive', 'title': 'Только активные', 'type': 'bool'},
        ],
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

/// The templates of `payments`: a shared one of the manager and a personal one.
const templatesBody = {
  'statusCode': 200,
  'pageNumber': 1,
  'pageSize': 200,
  'totalPages': 1,
  'totalRecords': 2,
  'data': [
    {
      'id': 1,
      'name': 'Наличные за прошлый месяц',
      'reportKey': 'payments',
      'isShared': true,
      'canEdit': false,
      'ownerName': 'Сафаров Далер',
      'periodPreset': 'lastMonth',
      'settings': {
        'filters': {
          'method': ['cash'],
        },
        'columns': ['student', 'paidAt'],
        'groupBy': null,
        'sort': {'key': 'amount', 'direction': 'desc'},
      },
    },
    {
      'id': 2,
      'name': 'По дням',
      'reportKey': 'payments',
      'isShared': false,
      'canEdit': true,
      'ownerName': 'Каримова Мадина',
      'periodPreset': null,
      'settings': {
        'filters': <String, Object?>{},
        'columns': <String>[],
        'groupBy': 'byDay',
        'sort': null,
      },
    },
  ],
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
        'key': 'cashIncome',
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
        'key': 'cashFlow',
        'title': 'Доход и расход',
        'series': [
          {'key': 'income', 'title': 'Доход', 'type': 'money'},
          {'key': 'expense', 'title': 'Расход', 'type': 'money'},
        ],
        'points': [
          {
            'label': '01.12.2026',
            'values': {'income': 1500, 'expense': 0},
          },
          {
            'label': '02.12.2026',
            'values': {'income': 0, 'expense': 300},
          },
        ],
      },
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

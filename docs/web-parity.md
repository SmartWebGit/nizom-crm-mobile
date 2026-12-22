# Бэклог паритета с вебом

Малые функции веба (`nizom-frontend`), которых нет в мобилке. Правило: `.claude/rules/web-parity.md`. Сделал функцию: вычеркни строку в том же PR. Нашёл новую пропущенную: добавь строку (модуль, функция, путь на вебе).

Собрано 2026-12-19 чтением кода (три прохода, выборочно перепроверено через grep). Перед работой над пунктом ещё раз проверь по коду, что функции правда нет.

Пути веба считаются от `app/routes/(crm)/`, если не сказано иное.

## Общее

- [ ] Предупреждение о несохранённых правках в шторках форм (задача, сотрудник, ментор, ученик). Веб: `app/hooks/useLeaveGuard.ts`. В мобилке: `lib/shared/widgets/leave_guard_scope.dart`.
- [ ] Бейдж непроставленных уроков на вкладке: слот есть в `app_nav_item.dart`, не передаётся в `lib/app/app_shell.dart`. Веб: `app/hooks/useNavBadges.ts`.
- [ ] Статус подписки: запрос статуса, предупреждение grace и мало SMS, дата окончания. Веб: `app/hooks/useSubscriptionStatus.ts`.
- [ ] Перезагрузка данных при смене языка. Веб: `app/hooks/useRefetchOnLanguageChange.ts`.
- [ ] Обновление списков при возврате в приложение или realtime. Веб: `app/hooks/useRealtimeEvent.ts`.
- [ ] Печать чека с отслеживанием статуса. Веб: `app/hooks/useReceiptPrint.ts`.
- [ ] Глобальный поиск. Веб: `app/components/shared/CommandPalette.tsx`.
- [ ] Размер страницы и «свернуть к первой» (низкий приоритет). Веб: `app/components/shared/ListPagination.tsx`.

## Фильтры и поиск

- [ ] Ученики: дата рождения «с — по» (`birthdayFrom/To`, полная дата, не «день и месяц»; на телефоне нужнее ближайшие дни рождения, см. «Главная»). Веб: `students/configs/filters.ts`.
- [ ] Кластеры: длительность, цена. Веб: `clusters/configs/filters.ts`.
- [ ] Списания долгов: фильтр по ученику. Веб: `debt-write-offs/components/DebtWriteOffsToolbar.tsx`.
- [ ] Зарплата: фильтр по ментору и сотруднику. Веб: `finance/salary/configs/filters.ts`.
- [ ] Отчёты: поиск по каталогу и чипы разделов (`reports/components/ReportCatalogFilters.tsx`); сортировка по колонке (`reports/id/components/SortHeader.tsx`, в модели `report_query.dart` поле `sort` уже есть); PDF (`ReportDownloadMenu.tsx`); сохранённые шаблоны (`ReportTemplates.tsx`).

## Действия

- [ ] Зарплата: выбор отдельных строк для утверждения и оплаты; список отказов после массового действия. Веб: `finance/salary/month-close/*`.
- [ ] Кластеры: кнопка «Продлить» в баннере «срок блока истёк»; история дат занятий. Веб: `cluster-groups/id/subgroups/journal/SubgroupRenewal.tsx`, `lesson-dates/LessonHistoryList.tsx`.
- [ ] Журнал: разделитель «бывшие ученики» и статус выбытия; пояснение «окно отметки закрыто». Веб: `groups/id/journal/components/FormerStudentsDivider.tsx`, `HeldWindowNote.tsx`.
- [ ] Заявки: копирование телефона; история изменений. Веб: `candidates/route.tsx`.
- [ ] Доходы и расходы: история изменений строки. Веб: `finance/components/CashFlowPage.tsx`.
- [ ] Запись и перевод в группу в день запуска: суммы по вариантам «Полностью / По урокам» (`join-preview`) и «Как платят ученики…» для нескольких; на телефоне выбор вслепую после ответа сервера. Веб: `components/shared/JoinFirstPeriodChoice.tsx`, `hooks/useJoinFirstPeriod`.
- [ ] Кластеры: запись учеников в когорту в день её запуска (`firstPeriod`, код `JOIN_FIRST_PERIOD_REQUIRED`); перевод между когортами уже спрашивает. Веб: `cluster-groups/id/components/AddStudentsModal.tsx`.
- [ ] Контроль кассы: «История» расходов (аудит транзакции, `Action.AUDIT_VIEW`); имя ученика на «Номерах» ссылкой; на «Ошибках списаний» список списаний «сумма · дата» со ссылкой на онлайн-чек и ссылка на группу; ссылка на группу на «Не платят»; тип получателя (ученик/родитель) в «SMS не дошли» вместо префикса «Родитель:» от сервера. Веб: `cash-control/components/ExpensesTab.tsx`, `SuspiciousPhoneItem.tsx`, `AttendingNotPayingTab.tsx`, `ReceiptLink`.
- [ ] Перевод между группами и когортами через предпросмотр и подтверждение (`transfer/preview` → `confirm`, суммы, `warnings`, «не брать за пройденные уроки», своя сумма); когорты: ⚠️ BREAKING, `nizom-docs/changes/2026-12-20-cluster-transfer-preview-confirm.md`. Мобилка пока зовёт старые эндпоинты.
- [ ] Добавление и возврат ученика: выбор «полная сумма / по урокам» в любой день (`join-preview`), ⚠️ BREAKING `nizom-docs/changes/2026-12-20-full-or-lessons-choice.md`.

## Содержимое экранов

- [ ] Доходы: плашка «Списано долгов за период» со ссылкой в журнал списаний (`writtenOffAmount` уже разбирается в `cash_flow_totals.dart`, не выводится). Веб: `finance/components/CashFlowPage.tsx` (`WrittenOffDebtsSummary`).
- [ ] Расходы у Admin: пояснение, что зарплата исключена из списка и файла (`salary-visibility.md`). Веб: `finance/components/CashFlowPage.tsx` (`notice`, `expenseTitle`).
- [ ] Зарплата: итоги по премиям, штрафам, авансам, нетто. Веб: `finance/salary/route.tsx`.
- [ ] Группа и подгруппа: оплата, биллинг, скидка в строках учеников. Веб: `groups/id/configs/columns.tsx`.
- [ ] Карточка ментора для staff: расписание недели, активность, история выплат. Веб: `mentors/id/components/MentorOverview.tsx`.
- [ ] Сотрудник: последние входы. Веб: `employees/id/components/RecentLoginsPanel.tsx`.
- [ ] Табель: счётчик непроставленных уроков, легенда. Веб: `timesheet/components/TimesheetPersonRow.tsx`, `TimesheetLegend.tsx`.
- [ ] Главная: алерты кассы, подписки и сбойных задач, дни рождения, «сегодня по филиалам», приём оплаты. Веб: `home/components/*`.
- [ ] Дашборд: баннер истекающих подгрупп, сводный баннер конфликтов расписания. Веб: `dashboard/components/*Banner.tsx`.

## Целых модулей нет (низкий приоритет, в основном SuperAdmin)

- [ ] Центры (список, карточка, подписка, SMS-леджер, демо-центр). Веб: `centers/*`.
- [ ] Фоновые задачи. Веб: `background-jobs/*`.
- [ ] Биллинг. Веб: `billing/*`.
- [ ] Сравнение центров в отчётах. Веб: `reports/centers/*`.

## Решено не делать (с причиной)
- Excel: выбор столбцов перед выгрузкой (`ExportButton`, `columns`). Файл уходит со столбцами по умолчанию, их набор на сервере; столбцы таблицы мы не переносим (`.claude/rules/web-parity.md`).
- Excel зарплаты: на телефоне уходит месяц и поиск по людям. Чипы «Уровень» и «Статус» экрана (они считают готовность месяца, а не статус записи в API) в выгрузку не идут, поэтому с включённым чипом в файле может быть больше людей, чем на экране. Поиск экрана считается на телефоне, поиск файла на сервере: набор людей может чуть отличаться.
- Excel табеля и зарплаты: подсказка «Скачать Excel-файл за выбранный месяц» (`exportHint`). Кнопка подписана «Excel», как у всех.
- Заявки, преподаватели, сотрудники: отдельный фильтр по телефону. Поле `search` в API уже ищет по телефону у преподавателей и сотрудников; у заявок поиск теперь сам понимает цифры как телефон (`CandidateSearch`).
- Преподаватели, сотрудники: фильтр по точному возрасту (`age`). Малополезен на телефоне, возраст есть в карточке.
- Ученики: «от» и «до» для возраста числами. На телефоне это четыре отрезка (`StudentAgeRange`), одно нажатие.

# Полный технический аудит Nizom CRM Web (`nizom-crm`)

> **Источник истины:** Production-репозиторий `nizom-crm` (React Router v7 SPA, TypeScript, TanStack Query, Zustand, React Hook Form + Zod v4, Tailwind CSS + `@base-ui/react`, i18next `ru`/`en`/`tg`).
> Все данные ниже получены путём прямой верификации исходного кода (`app/routes.ts`, `app/config/*`, `app/api/*`, `app/types/*`, `app/validations/*`, `app/hooks/*`, `app/lib/*`, `app/components/*`, `app/routes/*`). Секреты и переменные окружения из `.env` исключены.

---

## 1. Сводная статистика Web-проекта

| Метрика | Количество | Источник в коде |
|---|---:|---|
| Пользовательские роли (`Role`) | **6** | `app/types/auth.ts` |
| Точечные разрешения (`Action`) | **98** | `app/config/actions.ts` (`ACTION_PERMISSIONS`) |
| Шаблоны маршрутов в матрице доступа (`ROUTE_PERMISSIONS`) | **59** | `app/config/permissions.ts` (58 активных + 1 legacy `/students/:id/cards/:cardId`) |
| Layout-обёртки маршрутизатора | **3** | `app/routes.ts` (`(auth)/layout`, `(crm)/layout`, `dashboard/layout`) |
| Маршруты страниц в `app/routes.ts` | **53** | 1 индексный редирект `/` + 52 маршрута (`route(...)`) |
| API-модули (`app/api/*.ts`) | **37** | `app/api/*.ts` |
| Экспортируемые API-функции | **248** (+ 1 URL-константа `RECEIPT_INSTALLER_URL`) | Сумма всех методов в 37 файлах `app/api/*.ts` |
| Файлы типов (`app/types/*.ts`) | **39** | 37 доменных `.ts` + 2 `.d.ts` (`build.d.ts`, `table.d.ts`) |
| Схемы валидации Zod (`app/validations/*.ts`) | **27** | `app/validations/*.ts` |
| Кастомные хуки (`app/hooks` + `routes/**/hooks`) | **34** | 23 глобальных в `app/hooks/*.ts` + 11 локальных в `app/routes/(crm)/**/hooks/*.ts` |
| Утилиты и бизнес-хелперы (`app/lib/*.ts`) | **29** | `app/lib/*.ts` |
| Глобальные Zustand-сторы и фабрики (`app/store/*.ts`) | **8** | `app/store/*.ts` |
| Компоненты в `app/components/` | **223** | `layout` (13), `modals` (55), `shared` (119), `ui` (35) + `theme-provider` (1) |
| Локальные компоненты маршрутов (`app/routes/**/components/`) | **118** | `app/routes/**/components/*.tsx` |
| **Всего файлов компонентов UI** | **341** | `223 + 118` |

---

## 2. Пользовательские роли, иерархия и права доступа

### 2.1. Перечень ролей (`app/types/auth.ts`)

1. **`SuperAdmin`** — Владелец платформы / SaaS-суперадминистратор.
   - Имеет доступ ко всем учебным центрам. Выбранный филиал хранится в `useSelectedCenterStore` (`localStorage['selected-center']`) и передаётся через `useSelectedCenter()` как `centerId` в query-параметрах, JSON-теле или `FormData` (заголовок `X-Center-Id` не используется).
   - Единственная роль с доступом к платформенным разделам: `/centers`, `/centers/create`, `/centers/demo`, `/centers/:id`, `/centers/:id/edit`, `/billing`, `/sms-logs`, `/sms-logs/new`, `/background-jobs`.
   - Имеет полный доступ ко всем операционным, финансовым, кадровым и аудиторским разделам любого выбранного центра (кроме личного кабинета зарплаты преподавателя `/my-salary`, который предназначен только для `Mentor`).
   - В списке сотрудников (`/employees`) запись `SuperAdmin` доступна только для просмотра другому `SuperAdmin` и не может быть отредактирована или удалена через список сотрудников.

2. **`Manager`** — Руководитель / Директор учебного центра.
   - Полный управленческий доступ в рамках своего филиала (`CenterId` встроен в JWT).
   - Имеет доступ к закрытым от кассира (`Admin`) разделам:
     - Зарплата и закрытие месяца (`/finance/salary`, `/finance/salary/month-close`) и все действия `FINANCE_SALARY_*`.
     - Договоры сотрудников и менторов (`EMPLOYEES_CONTRACT` — создание, изменение, удаление, история версий).
     - Контроль кассы и антифрод (`/cash-control`, `CASH_CONTROL_VIEW`, уведомления контроля кассы `/CashControlNotifications`).
     - Редактирование расписания и уроков задним числом (`SCHEDULE_EDIT_PAST` с обязательным указанием причины 5–500 символов).
     - Отключение защищённых кассовых SMS-шаблонов (`SMS_CASH_DESK_DISABLE`).
     - Журнал изменений (`/settings/audit`), журнал входов (`/settings/login-log`) и журнал выгрузок (`/settings/export-logs`).
     - Управление преподавателями (`/mentors` — создание, редактирование, удаление) и администраторами (`ADMINS_*`).

3. **`Admin`** — Администратор / Кассир учебного центра.
   - Операционная работа с клиентами и кассой:
     - Дашборд (`/dashboard/*`), Студенты (`/students/*` включая пополнение/возврат кошелька, печать чека, сторно), Группы (`/groups/*`), Кластерные группы (`/cluster-groups/*`), Курсы (`/courses`), Кластеры (`/clusters/*`), Аудитории (`/auditoriums`), Кандидаты (`/candidates/*`), Табель (`/timesheet`), Приход/Расход (`/finance/income`, `/finance/expenses`), Сотрудники (`/employees/*` — просмотр и управление в рамках иерархии рангов), Настройки (`/settings/subjects`, `/settings/printers`, `/settings/sms-templates` без права отключать кассовые SMS, `/settings/sms-logs`, `/settings/sms-logs/new`).
   - **Ограничения `Admin` (возвращают 403 на бэкенде и скрыты на фронте):**
     - Нет доступа к `/finance/salary` и `/finance/salary/month-close` (кроме права `FINANCE_SALARY_EXPORT`).
     - Нет доступа к `/cash-control` (так как `cash-control` контролирует самого кассира).
     - Нет доступа к `/settings/audit`, `/settings/login-log`, `/settings/export-logs`.
     - Нет права `SCHEDULE_EDIT_PAST` (не может добавлять/отменять уроки и менять даты подгрупп за прошлые дни).
     - Нет права `SMS_CASH_DESK_DISABLE` (не может отключить SMS о приёме/возврате/отмене оплаты).
     - Нет права `EMPLOYEES_CONTRACT` (не видит и не редактирует трудовые договоры).

4. **`Mentor`** — Преподаватель (Ментор).
   - После входа перенаправляется с `/` на `/groups`.
   - Доступные разделы:
     - `/profile` — отображает полноценный дашборд преподавателя (`MentorDashboard` через `GET /Mentor/dashboard`: статистика, недельное расписание, группы, последние уроки, активности) + боковую панель своей зарплаты (`MentorSalaryAside`) + меню смены пароля/почты/аватара.
     - `/my-salary` и `/my-salary/:id` — личные расчётные листки и история выплат (`GET /MyPayroll/records`, `GET /MyPayroll/records/:id`).
     - `/notifications` — колокольчик уведомлений преподавателя о переводах студентов (`GET /MyNotifications`).
     - `/groups`, `/groups/:id`, `/groups/:id/journal` — просмотр своих групп, причин ухода учеников (`GROUPS_VIEW_LEFT_REASON`), ведение журнала (`JOURNAL_EDIT`: отметка посещаемости, оценок, бонусных баллов, комментариев, темы и ДЗ, проведение урока, добавление/отмена урока на сегодня или будущее). **Ограничения в журнале:** не может менять преподавателя урока (`JOURNAL_LESSON_MENTOR`), не может редактировать прошлые даты (`SCHEDULE_EDIT_PAST`), не видит статусы оплаты и скидки студентов в группе (`GROUPS_VIEW_STUDENT_DETAILS`).
     - `/cluster-groups`, `/cluster-groups/:id`, `/cluster-groups/:id/subgroups/:subgroupId/journal` — аналогично обычным группам.
     - `/students/:id` — карточка студента в режиме `showFinance={false}` (без кошелька, платежей и SMS-логов; видит комментарии по журналу). При переходе на `/students` перенаправляется на `/groups`.
     - `/mentors/:id` — просмотр только собственного профиля (при попытке открыть чужой `:id` или `/mentors` перенаправляется).

5. **`Student`** — Студент (Ученик).
   - После входа перенаправляется с `/` на `/groups`.
   - Доступные разделы:
     - `/profile` — отображает `StudentSelfProfile` (`StudentOverview` для своего `studentId`: свои KPI посещаемости/оценок, ближайшие занятия, свои группы и кластеры, комментарии преподавателей, баланс кошелька, история транзакций, сводка оплат по месяцам) + смена пароля/почты/аватара.
     - `/students/:id` — если `:id` совпадает с собственным `userId`, видит свой профиль; иначе перенаправляется на `/profile`.
     - `/groups`, `/groups/:id`, `/groups/:id/journal` — только чтение (свои группы, расписание, прогресс, журнал без права редактирования, список одногруппников со скрытыми телефонами через `hidePhoneNumber`, без финансовых данных и без причин ухода `GROUPS_VIEW_LEFT_REASON`).
     - `/cluster-groups`, `/cluster-groups/:id`, `/cluster-groups/:id/subgroups/:subgroupId/journal` — только чтение.

6. **`User`** — Базовая / нераспределённая роль в перечислении `Role`.
   - Имеет доступ только к маршрутам, не ограниченным в `ROUTE_PERMISSIONS` (`/profile`, `/login`, `/forgot-password`, `/r/:code`, `/create/candidate/:centerId`).

### 2.2. Иерархия ролей персонала (`app/config/actions.ts`)

```ts
const ROLE_RANK: Partial<Record<Role, number>> = {
  [Role.SuperAdmin]: 3,
  [Role.Manager]: 2,
  [Role.Admin]: 1,
};
```
- **Правило `canManageRole(actorRole, targetRole)`**: создавать пользователя, назначать роль или редактировать/удалять сотрудника можно только если ранг `actorRole` строго выше ранга `targetRole` (исключение: карточка `SuperAdmin` в `/employees` не редактируется и не удаляется).
- **Правило `getEmployeeRowAccess(actorRole, employeeRole, actorId, employeeId)`**: собственная карточка сотрудника (`isSelf`) всегда открыта только на просмотр (`canView: true, canEdit: false, canDelete: false`) — пользователь меняет своё фото/email/пароль через `/profile`.

### 2.3. Авторизация, управление сессией и HTTP-пайплайн (`app/lib/auth-utils.ts`, `app/lib/client.ts`, `app/lib/http.ts`)

- **Хранение токена:** JWT сохраняется в cookie `token` (`expires: 7` дней).
- **Поля декодированного JWT (`CustomJwtPayload` в `app/types/auth.ts`):** `UserId`, `Fullname`, `role` (`Role | Role[]`), `CenterId`, `PrincipalType`, `exp`, `iss`, `aud`.
- **Два Axios-клиента (`app/lib/client.ts`):**
  1. `apiClient` — авторизованный клиент (`Authorization: Bearer <token>`).
  2. `publicApiClient` — публичный клиент без токена, без `401`-редиректа и без глобальных тостов (используется в `authApi.login/sendOtp/verifyOtp/resetPassword` и `onlineReceiptApi.get/complain`).
- **Передача контекста филиала (`centerId`):** заголовок `X-Center-Id` в коде **не используется**. У обычных ролей `CenterId` зашит в JWT; `SuperAdmin` передаёт `centerId` из `useSelectedCenter()` в query-параметрах, JSON-теле или `FormData`.
- **Конвейер обработки ошибок `apiClient` (`app/lib/client.ts`):**
  1. `unwrapBlobError(error)` — если запрос с `responseType: 'blob'` (выгрузка Excel, PNG-превью чека) вернул JSON-ошибку внутри `Blob`, парсит текст обратно в `error.response.data`.
  2. `retryIdempotentRequest(apiClient, error)` — автоматически повторяет (до `MAX_ATTEMPTS = 3`) запросы с заголовком `Idempotency-Key` или флагом `retryOnConcurrentUpdate: true` при обрыве сети (`!error.response`), `409 IDEMPOTENCY_IN_PROGRESS` (задержка 1000 мс) или `409 CONCURRENT_UPDATE` (задержка 500 мс).
  3. `401 Unauthorized` — удаляет cookie `token` и выполняет `window.location.replace('/login')` (полный сброс кеша `QueryClient`).
  4. `402 Payment Required` с `code === 'SUBSCRIPTION_SUSPENDED'` — извлекает `{ expiresAt, graceUntil }`, вызывает `useSubscriptionStore.getState().setForcedSuspension(...)` и `setIsReadOnly(true)`.
  5. `SILENT_URLS` (`/auth/login`, `/auth/register`, `/ReceiptAgent/installer/info`, `/DemoData/`) — подавляет глобальный тост.
  6. `CONFIRMABLE_ERROR_CODES` (`['MENTOR_TIME_CONFLICT']`) — отклоняет промис без тоста, чтобы вызывающий код (`askMentorConflict` в `useMentorConflictStore.ts`) открыл `MentorConflictDialog` и повторил запрос с `confirmMentorConflict(s): true`.
  7. `ERROR_CODE_MESSAGES` (`PAYROLL_LOCKED`, `PAYROLL_CENTER_REQUIRED`, `PAYROLL_LINE_NOT_FOUND`, `MENTOR_NO_CONTRACT`, `MENTOR_LAST_TEACHER`, `PAST_EDIT_FORBIDDEN`, `PAST_EDIT_REASON_REQUIRED`) — показывает локализованный заголовок тоста из словаря `common` и серверный `message` в описании.
  8. Фолбэк по HTTP-статусу (`ERROR_MESSAGES`: `400`, `403`, `404`, `422`, `429`, `500`, `502`, `503`).

### 2.4. Полная матрица разрешений `Action` (98 действий в `app/config/actions.ts`)

| Категория | Действия (`Action`) | Разрешённые роли |
|---|---|---|
| SuperAdmins | `SUPERADMINS_VIEW`, `SUPERADMINS_CREATE`, `SUPERADMINS_EDIT`, `SUPERADMINS_DELETE` | `SuperAdmin` |
| Managers | `MANAGERS_VIEW` | `SuperAdmin`, `Manager` |
| Managers (мутации) | `MANAGERS_CREATE`, `MANAGERS_EDIT`, `MANAGERS_DELETE` | `SuperAdmin` |
| Admins | `ADMINS_VIEW`, `ADMINS_CREATE`, `ADMINS_EDIT`, `ADMINS_DELETE` | `SuperAdmin`, `Manager` |
| Students (просмотр) | `STUDENTS_VIEW` | `SuperAdmin`, `Admin`, `Manager`, `Mentor`, `Student` |
| Students (редактирование) | `STUDENTS_EDIT` | `SuperAdmin`, `Admin`, `Manager`, `Mentor` |
| Students (создание/удаление/финансы/SMS/экспорт) | `STUDENTS_CREATE`, `STUDENTS_DELETE`, `STUDENTS_VIEW_SENSITIVE`, `STUDENTS_SMS_VIEW`, `STUDENTS_EXPORT` | `SuperAdmin`, `Admin`, `Manager` |
| Mentors (CRUD) | `MENTORS_VIEW`, `MENTORS_CREATE`, `MENTORS_EDIT`, `MENTORS_DELETE` | `SuperAdmin`, `Manager` |
| Mentors (дашборд и экспорт) | `MENTORS_VIEW_DASHBOARD`, `MENTORS_EXPORT` | `SuperAdmin`, `Admin`, `Manager` |
| Courses | `COURSES_VIEW`, `COURSES_CREATE`, `COURSES_EDIT`, `COURSES_DELETE` | `SuperAdmin`, `Admin`, `Manager` |
| Clusters | `CLUSTERS_VIEW`, `CLUSTERS_CREATE`, `CLUSTERS_EDIT`, `CLUSTERS_DELETE` | `SuperAdmin`, `Admin`, `Manager` |
| Cluster Groups | `CLUSTER_GROUPS_VIEW`, `CLUSTER_GROUPS_CREATE`, `CLUSTER_GROUPS_EDIT`, `CLUSTER_GROUPS_DELETE`, `CLUSTER_GROUPS_ACTIVATE` | `SuperAdmin`, `Admin`, `Manager` |
| Groups (штатные) | `GROUPS_VIEW`, `GROUPS_VIEW_STUDENT`, `GROUPS_VIEW_STUDENT_DETAILS`, `GROUPS_CREATE`, `GROUPS_EDIT`, `GROUPS_DELETE` | `SuperAdmin`, `Admin`, `Manager` |
| Groups (причина ухода) | `GROUPS_VIEW_LEFT_REASON` | `SuperAdmin`, `Admin`, `Manager`, `Mentor` |
| Journal & Schedule | `JOURNAL_EDIT` | `SuperAdmin`, `Admin`, `Manager`, `Mentor` |
| Замена ментора урока | `JOURNAL_LESSON_MENTOR` | `SuperAdmin`, `Admin`, `Manager` |
| Правка расписания в прошлом | `SCHEDULE_EDIT_PAST` | `SuperAdmin`, `Manager` |
| Employees (CRUD/экспорт) | `EMPLOYEES_VIEW`, `EMPLOYEES_CREATE`, `EMPLOYEES_EDIT`, `EMPLOYEES_DELETE`, `EMPLOYEES_EXPORT` | `SuperAdmin`, `Manager`, `Admin` |
| Employees (договоры) | `EMPLOYEES_CONTRACT` | `SuperAdmin`, `Manager` |
| Classrooms | `CLASSROOMS_VIEW`, `CLASSROOMS_CREATE`, `CLASSROOMS_EDIT`, `CLASSROOMS_DELETE` | `SuperAdmin`, `Admin`, `Manager` |
| Candidates | `CANDIDATES_VIEW`, `CANDIDATES_CREATE`, `CANDIDATES_EDIT`, `CANDIDATES_EXPORT` | `SuperAdmin`, `Admin`, `Manager` |
| Dashboard | `DASHBOARD_VIEW`, `DEBTS_EXPORT`, `FINANCE_EXPORT`, `ATTENDANCE_EXPORT` | `SuperAdmin`, `Admin`, `Manager` |
| Centers & SaaS | `CENTERS_VIEW`, `CENTERS_CREATE`, `CENTERS_EDIT`, `CENTERS_DELETE`, `DEMO_CENTER_GENERATE`, `BILLING_VIEW`, `SMS_LOGS_VIEW`, `BACKGROUND_JOBS_VIEW` | `SuperAdmin` |
| Finance (Приход/Расход/Касса) | `INCOME_VIEW`, `EXPENSES_VIEW`, `FINANCE_TRANSACTIONS_CREATE`, `TRANSACTIONS_PRINT`, `TRANSACTIONS_REVERSE` | `SuperAdmin`, `Manager`, `Admin` |
| Finance (Зарплата) | `SALARY_VIEW`, `FINANCE_SALARY_APPROVE`, `FINANCE_SALARY_PAY`, `FINANCE_SALARY_ADJUST`, `FINANCE_SALARY_CALCULATE`, `FINANCE_SALARY_CARRY_DEBT`, `FINANCE_SALARY_UNAPPROVE` | `SuperAdmin`, `Manager` |
| Экспорт зарплаты | `FINANCE_SALARY_EXPORT` | `SuperAdmin`, `Admin`, `Manager` |
| Cash Control | `CASH_CONTROL_VIEW` | `SuperAdmin`, `Manager` |
| Mentor Notifications | `MENTOR_NOTIFICATIONS_VIEW` | `Mentor` |
| Timesheet | `TIMESHEET_VIEW` | `SuperAdmin`, `Admin`, `Manager` |
| Settings (общие) | `SETTINGS_VIEW` | `SuperAdmin`, `Admin`, `Manager`, `Mentor`, `Student` |
| Settings (предметы/принтеры/шаблоны/SMS) | `SETTINGS_SUBJECTS_VIEW`, `SETTINGS_PRINTERS_VIEW`, `SETTINGS_SMS_TEMPLATES_VIEW`, `SETTINGS_SMS_LOGS_VIEW` | `SuperAdmin`, `Admin`, `Manager` |
| Отключение кассовых SMS | `SMS_CASH_DESK_DISABLE` | `SuperAdmin`, `Manager` |
| Аудит и выгрузки | `AUDIT_VIEW`, `EXPORT_LOGS_VIEW` | `SuperAdmin`, `Manager` |

---

## 3. Все страницы и маршруты (`app/routes.ts` — 53 маршрута)

### 3.1. Публичные и Auth-маршруты (вне `(crm)/layout.tsx` — 4 маршрута)

| № | Маршрут | Файл маршрута | Доступ | Назначение, компоненты, состояния и действия |
|---:|---|---|---|---|
| 1 | `/login` | `routes/(auth)/login/route.tsx` | Публичный | Вход по логину и паролю (`createLoginSchema`). Скрытие/показ пароля (`FormPasswordInput`), ссылка на `/forgot-password`, вывод ошибок блокировки и rate-limit (429), переключение языка (`LanguageSwitcher`). |
| 2 | `/forgot-password` | `routes/(auth)/forgot-password/route.tsx` | Публичный | 3-шаговое восстановление пароля: 1) `UsernameStep` (`POST /Account/send-otp`), 2) `OtpStep` (`POST /Account/verify-otp` с таймером `useCountdown` 60 сек), 3) `NewPasswordStep` (`POST /Account/reset-password`). |
| 3 | `/create/candidate/:centerId` | `routes/(crm)/candidates/(create)/create/[id]/route.tsx` | Публичный | Публичная анкета записи кандидата в филиал `:centerId` (`POST /candidates/public`). Не вызывает `useSubscriptionStore`. |
| 4 | `/r/:code` | `routes/(public)/receipt/route.tsx` | Публичный | Страница электронного чека по QR/ссылке из SMS (`GET /OnlineReceipt/:code`). Отображает сумму, дату, кассира, остаток кошелька, баннер отмены (`ReceiptReversedBanner`) и форму жалобы (`POST /OnlineReceipt/:code/complaints`). |

### 3.2. Дашборд и аналитика (`routes/(crm)/dashboard/*` — 6 маршрутов)

| № | Маршрут | Файл маршрута | Роли | Назначение, компоненты, фильтры и действия |
|---:|---|---|---|---|
| 5 | `/` | `routes/(crm)/dashboard/route.tsx` | Все авторизованные | Индексный маршрут-редирект: `Mentor` и `Student` → `/groups`; `SuperAdmin`, `Admin`, `Manager` → `/dashboard/finance`. |
| 6 | `/dashboard/finance` | `routes/(crm)/dashboard/finance/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Вкладка внутри `dashboard/layout.tsx` (`SummaryCards` + `DashboardNav`). Графики `FinanceChart` (`GET /Transaction/chart-data`), `CourseIncomeStats` (`GET /Course/income-stats`), фильтр периода/года/месяца, экспорт (`POST /Export/finance-dynamics`). |
| 7 | `/dashboard/payments` | `routes/(crm)/dashboard/payments/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Статус оплат и долгов (`GET /Dashboard/payment-debt-status`), экспорт (`POST /Export/payment-status`); таблица должников (`GET /Dashboard/debts`) с экспортом (`POST /Export/debts`). |
| 8 | `/dashboard/journal` | `routes/(crm)/dashboard/journal/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Дневная сводка посещаемости по группам (`GET /Dashboard/daily-group-attendance`), список отсутствующих учеников, экспорт (`POST /Export/attendance`). |
| 9 | `/dashboard/lesson-plans` | `routes/(crm)/dashboard/lesson-plans/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Контроль заполнения тем и домашних заданий преподавателями за день (`GET /Dashboard/today-lessons`). |
| 10 | `/dashboard/schedule` | `routes/(crm)/dashboard/schedule/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Таймлайн расписания по аудиториям (`GET /Schedule/timeline`) и баннер истекающих подгрупп (`GET /ClusterGroup/expiring-subgroups`). |

### 3.3. Студенты (`routes/(crm)/students/*` — 4 маршрута)

| № | Маршрут | Файл маршрута | Роли | Назначение, компоненты, фильтры и действия |
|---:|---|---|---|---|
| 11 | `/students` | `routes/(crm)/students/route.tsx` | `SuperAdmin`, `Admin`, `Manager` (`Mentor`/`Student` → редирект на `/groups`) | Таблица студентов (`GET /Student/filter`), поиск, быстрые фильтры (`paymentStatus`, `groupId`, `courseId`), `FilterSheet` (`gender`, `activeStatus`, `hasDebt`), экспорт (`POST /Export/students`), `AuditHistorySheet`. Действия: Просмотр, Редактирование, Удаление, Пополнение кошелька (`StudentAccountTopUpModal`), Возврат средств (`StudentAccountWithdrawModal`). |
| 12 | `/students/create` | `routes/(crm)/students/create/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Создание студента (`createStudentSchema`, `POST /Student` `FormData`): фото, документ, ФИО, email, телефон, дата рождения, пол, адрес, массив опекунов (`guardians[]`). Защита `useLeaveGuard`. |
| 13 | `/students/:id` | `routes/(crm)/students/id/route.tsx` | `SuperAdmin`, `Admin`, `Manager`, `Mentor`, `Student` | Детальная карточка студента (`StudentHeader` + `StudentOverview`). Левая колонка: `StudentKpiRow` (`GET /Student/:id/summary`), `StudentUpcomingLessons` (`GET /Student/:id/upcoming-lessons`), `StudentGroups` (`GET /Student/:id/groups-overview`), `StudentComments` (`GET /Journal/student/:id/comments`). Правая колонка (скрыта для `Mentor`): `StudentWalletCard` (`GET /StudentAccounts/student/:id`), вкладки `AsideTabs`: 1) Оплаты по месяцам (`GET /Student/:id/payment-summary`), 2) Транзакции кошелька (`GET /StudentAccounts/student/:id/logs` с печатью чека и сторно `POST /StudentAccounts/antigravity`), 3) Личные данные и опекуны, 4) История SMS (`GET /sms/logs`), 5) История изменений (`GET /Audit/Student/:id`). |
| 14 | `/students/:id/edit` | `routes/(crm)/students/id/edit/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Редактирование студента (`updateStudentSchema`, `PUT /Student/:id` `FormData`). |

### 3.4. Персонал: Менторы, Сотрудники, Табель (`mentors`, `employees`, `timesheet` — 9 маршрутов)

| № | Маршрут | Файл маршрута | Роли | Назначение, компоненты, фильтры и действия |
|---:|---|---|---|---|
| 15 | `/mentors` | `routes/(crm)/mentors/route.tsx` | `SuperAdmin`, `Manager` (`Mentor` → редирект на `/mentors/:userId`) | Таблица преподавателей (`GET /Mentor/paginated`), поиск, `FilterSheet`, экспорт (`POST /Export/mentors`), `AuditHistorySheet`, действия: Просмотр, Редактирование, Удаление (`DELETE /Mentor?id=`). |
| 16 | `/mentors/create` | `routes/(crm)/mentors/create/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Создание преподавателя (`createMentorSchema`, `POST /Mentor` `FormData`). |
| 17 | `/mentors/:id` | `routes/(crm)/mentors/id/route.tsx` | `SuperAdmin`, `Admin`, `Manager`, `Mentor` (свой `:id`) | Профиль преподавателя (`MentorHeader` + `MentorDashboard` через `GET /Mentor/dashboard`): действия с договором (`ContractModals`, `ContractVersionsModal`), `MentorStats`, `MentorDetailsPanel`, `ContractCard`, `MentorWeeklySchedule`, `MentorGroups`, `MentorRecentLessons`, `MentorSalaryHistory`, `MentorRecentActivities`, `AuditHistorySheet`. |
| 18 | `/mentors/:id/edit` | `routes/(crm)/mentors/id/edit/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Редактирование преподавателя (`updateMentorSchema`, `PUT /Mentor?id=` `FormData`). |
| 19 | `/employees` | `routes/(crm)/employees/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Таблица сотрудников (`GET /employees`), поиск, `FilterSheet`, экспорт (`POST /Export/employees`), `AuditHistorySheet`. Действия ограничены `getEmployeeRowAccess`. |
| 20 | `/employees/create` | `routes/(crm)/employees/create/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Создание сотрудника (`createEmployeeSchema`, `POST /employees` `FormData`). Список ролей фильтруется через `canManageRole`. |
| 21 | `/employees/:id` | `routes/(crm)/employees/id/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Карточка сотрудника (`GET /employees/:id`): шапка с кнопками графика работы (`EmployeeScheduleModal`), договора (`ContractModals`), редактирования/удаления и аудита; личные данные; `ContractCard`; панель последних входов `RecentLoginsPanel` (`GET /Audit/logins`). |
| 22 | `/employees/:id/edit` | `routes/(crm)/employees/id/edit/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Редактирование сотрудника (`updateEmployeeSchema`, `PUT /employees` `FormData`). |
| 23 | `/timesheet` | `routes/(crm)/timesheet/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Месячный табель учёта рабочего времени (`GET /Timesheet`). Фильтр месяца (`MonthPicker`), поиск, мультивыбор дней (`PUT /Timesheet/days`: явка `0`, неявка `1`, сброс `null`), управление праздниками (`POST/DELETE /Timesheet/holidays`), подтверждение/снятие подтверждения табеля (`POST/DELETE /Timesheet/confirm`), настройка индивидуального графика (`PUT /Timesheet/schedule/:employeeUserId`). |

### 3.5. Группы, Кластеры, Курсы, Аудитории, Кандидаты (18 маршрутов)

| № | Маршрут | Файл маршрута | Роли | Назначение, компоненты, фильтры и действия |
|---:|---|---|---|---|
| 24 | `/groups` | `routes/(crm)/groups/route.tsx` | `SuperAdmin`, `Admin`, `Manager`, `Mentor`, `Student` | Сетка карточек групп (`GET /Group/paginated`, по 12 на страницу), поиск, inline-фильтры (`status`, `courseId`, `MentorId`). Действия: Создать группу, Открыть журнал, Продлить (`ExtendGroupModal`), Редактировать, Удалить. |
| 25 | `/groups/create` | `routes/(crm)/groups/create/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Создание группы (`createGroupSchema`, `POST /Group` `FormData`). При конфликте расписания открывает `MentorConflictDialog`. |
| 26 | `/groups/:id` | `routes/(crm)/groups/id/route.tsx` | `SuperAdmin`, `Admin`, `Manager`, `Mentor`, `Student` | Детальная страница группы (`GET /Group/:id`): шапка (Журнал, Активация `POST /GroupActivation/activate/:id`, Продление `POST /GroupActivation/extend/:id`, Завершение `complete`, Реактивация `reactivate`, Редактирование, Удаление, Аудит), 4 карточки метрик, расписание, ментор, прогресс, рейтинг (`GET /Journal/:id/monthly-student-points`), секция активных и выбывших студентов (`AddStudentsModal`, `RemoveStudentModal`, `TransferStudentsModal`, `SetDiscountModal`). |
| 27 | `/groups/:id/edit` | `routes/(crm)/groups/id/edit/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Редактирование группы (`updateGroupSchema`, `PUT /Group/:id` `FormData`). |
| 28 | `/groups/:id/journal` | `routes/(crm)/groups/id/journal/route.tsx` | `SuperAdmin`, `Admin`, `Manager`, `Mentor`, `Student` | Журнал группы: переключатель `ViewSwitcher` (`DailyJournal` через `GET /Journal/:id/lesson` и `MonthlyJournal` через `GET /Journal/:id/month`), навигация по месяцам (`GET /Journal/:id/months`) и урокам (`GET /Journal/:id/lessons`), карточка темы и ДЗ (`PATCH /Journal/lesson/:lessonId`), пакетное сохранение (`PATCH /Journal/lesson/:lessonId/batch`), редактирование ячейки (`PATCH /Journal/entry/:entryId`), статус проведения (`PUT /Journal/lesson/:lessonId/held`, `PUT /Journal/lessons/held`), замена ментора (`LessonMentorField`), добавление внепланового урока (`POST /Journal/:id/lesson`), отмена урока (`DELETE /Journal/lesson/:lessonId`). |
| 29 | `/cluster-groups` | `routes/(crm)/cluster-groups/route.tsx` | `SuperAdmin`, `Admin`, `Manager`, `Mentor`, `Student` | Сетка карточек кластерных потоков (`GET /ClusterGroup/filter`), поиск, inline-фильтры (`status`, `clusterId`), создание (`/cluster-groups/create`). |
| 30 | `/cluster-groups/create` | `routes/(crm)/cluster-groups/create/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Создание кластерного потока и начальных подгрупп (`createClusterGroupCohortSchema`, `POST /ClusterGroup` `FormData`). |
| 31 | `/cluster-groups/:id` | `routes/(crm)/cluster-groups/id/route.tsx` | `SuperAdmin`, `Admin`, `Manager`, `Mentor`, `Student` | Детальная страница кластерного потока (`GET /ClusterGroup/:id`): пакетная активация (`POST /ClusterGroup/:id/activate`), управление подгруппами (`AddSubgroupModal`, `EditSubgroupModal`, продление окна `reschedule`, календарь дат и менторов по дням `SetLessonDatesModal`, история проведенных уроков `getSubgroupLessonHistory`, переход в журнал подгруппы), управление студентами потока (`AddStudentsModal`, `LeaveStudentModal`, `TransferStudentsModal`, персональные скидки `ClusterDiscountModal` с предпросмотром `GET /Discounts/cluster/preview`). |
| 32 | `/cluster-groups/:id/edit` | `routes/(crm)/cluster-groups/id/edit/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Редактирование кластерного потока (`updateClusterGroupSchema`, `PUT /ClusterGroup` `FormData`). |
| 33 | `/cluster-groups/:id/subgroups/:subgroupId/journal` | `routes/(crm)/cluster-groups/id/subgroups/journal/route.tsx` | `SuperAdmin`, `Admin`, `Manager`, `Mentor`, `Student` | Журнал подгруппы кластера (использует `journalApi` с `subgroupId` в качестве `groupId`). |
| 34 | `/clusters` | `routes/(crm)/clusters/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Таблица кластеров (`GET /Cluster/filter`), поиск, фильтр активности, создание/редактирование/удаление. |
| 35 | `/clusters/create` | `routes/(crm)/clusters/create/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Создание кластера (`createClusterSchema`, `POST /Cluster` `FormData`). |
| 36 | `/clusters/:id` | `routes/(crm)/clusters/id/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Детали кластера (`GET /Cluster/:id`) и управление меню предметов (`GET/POST/DELETE /Cluster/:id/subjects`). |
| 37 | `/clusters/:id/edit` | `routes/(crm)/clusters/id/edit/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Редактирование кластера (`updateClusterSchema`, `PUT /Cluster` `FormData`). |
| 38 | `/courses` | `routes/(crm)/courses/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Таблица курсов (`GET /Course/filter`), поиск, `FilterSheet`, модалки `CreateCourseModal` (`POST /Course`), `UpdateCourseModal` (`PUT /Course?id=`), удаление (`DELETE /Course/:id`), `AuditHistorySheet`. |
| 39 | `/auditoriums` | `routes/(crm)/classrooms/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Таблица аудиторий (`GET /ClassRoom`), поиск, модалки `CreateClassRoomModal` (`POST /ClassRoom`), `UpdateClassRoomModal` (`PUT /ClassRoom`), удаление (`DELETE /ClassRoom/:id`), `AuditHistorySheet`. |
| 40 | `/candidates` | `routes/(crm)/candidates/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Таблица кандидатов (`GET /candidates`), поиск, `FilterSheet`, копирование публичной ссылки `/create/candidate/:centerId`, экспорт (`POST /Export/candidates`), смена статуса (`PATCH /candidates/:id/status`), `AuditHistorySheet`. |
| 41 | `/candidates/create` | `routes/(crm)/candidates/(create)/create/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Внутренняя форма добавления кандидата сотрудником (`createCandidateSchema`, `POST /candidates/public`). |

### 3.6. Финансы, Зарплата и Контроль кассы (7 маршрутов)

| № | Маршрут | Файл маршрута | Роли | Назначение, компоненты, фильтры и действия |
|---:|---|---|---|---|
| 42 | `/finance/income` | `routes/(crm)/finance/income/route.tsx` | `SuperAdmin`, `Manager`, `Admin` | Отчёт и таблица приходов (`GET /Transaction/report?type=1`), фильтр периода, сводные карточки по категориям, создание прихода (`CreateTransactionModal` → `POST /Transaction` с `Idempotency-Key`), экспорт (`POST /Export/cash-flow`), `AuditHistorySheet`. |
| 43 | `/finance/expenses` | `routes/(crm)/finance/expenses/route.tsx` | `SuperAdmin`, `Manager`, `Admin` | Отчёт и таблица расходов (`GET /Transaction/report?type=2`), фильтр периода, создание расхода (`CreateTransactionModal` с выбором получателя и `Idempotency-Key`), экспорт (`POST /Export/cash-flow`), `AuditHistorySheet`. |
| 44 | `/finance/salary` | `routes/(crm)/finance/salary/route.tsx` | `SuperAdmin`, `Manager` | Ведомость расчёта зарплаты за месяц (`GET /Payroll/records/paginated`), сводные карточки, поиск, `FilterSheet`, расчёт (`POST /Payroll/calculate`, `POST /Payroll/calculate-all` → `CalculationErrorsModal`), переход к закрытию месяца (`/finance/salary/month-close`), экспорт (`POST /Export/payroll`). Действия: Детальный расчётный лист (`SalaryDetailModal` → `GET /Payroll/records/:id`), Утвердить (`approve`), Снять утверждение (`unapprove`), Выплатить (`POST /Payroll/:id/pay` с `Idempotency-Key`), Перенести долг (`carry-debt`), Надбавки/штрафы/ручные строки (`adjustments`, `line-corrections`, `manual-lines`). |
| 45 | `/finance/salary/month-close` | `routes/(crm)/finance/salary/month-close/route.tsx` | `SuperAdmin`, `Manager` | Мастер закрытия зарплатного месяца (`GET /Payroll/month-close`): сводка готовности (`🟢/🟡/🔴`), предупреждение о менторах без договора, фильтр уровня проблем, массовый расчёт, массовое утверждение (`POST /Payroll/approve-bulk`) и массовая выплата (`POST /Payroll/pay-bulk`), просмотр `SalaryDetailModal`. |
| 46 | `/my-salary` | `routes/(crm)/my-salary/route.tsx` | `Mentor` | Личный список утверждённых и выплаченных зарплатных ведомостей преподавателя с фильтром по году (`GET /MyPayroll/records`). |
| 47 | `/my-salary/:id` | `routes/(crm)/my-salary/id/route.tsx` | `Mentor` | Детальный расчётный листок преподавателя (`GET /MyPayroll/records/:id`). |
| 48 | `/cash-control` | `routes/(crm)/cash-control/route.tsx` | `SuperAdmin`, `Manager` | Панель антифрода и контроля кассиров (`PeriodFilter`, `CashierFilterChip`, `CashControlExportButton`). Содержит **9 вкладок**: 1) `summary`, 2) `without-receipt` (`GET /CashControl/operations?withoutReceipt=true`), 3) `corrections`, 4) `expenses`, 5) `attending-not-paying`, 6) `charge-anomalies`, 7) `suspicious-phones`, 8) `sms-problems`, 9) `complaints` (`GET /ReceiptComplaints`, `POST /ReceiptComplaints/:id/resolve`). |

### 3.7. Профиль, Уведомления и Настройки (10 маршрутов)

| № | Маршрут | Файл маршрута | Роли | Назначение, компоненты, фильтры и действия |
|---:|---|---|---|---|
| 49 | `/profile` | `routes/(crm)/profile/route.tsx` | Все авторизованные | Адаптивный профиль пользователя. Кнопки смены пароля (`PUT /Account/change-password`), email (`PUT /User/change-email`) и фото (`PUT /User/profile-picture`). Для `Student` рендерит `StudentSelfProfile` (`StudentOverview`), для `Mentor` — `MentorDashboard` + `MentorSalaryAside`, для остальных ролей — `ProfileUserHeader` + `ProfilePersonalInfo`. |
| 50 | `/notifications` | `routes/(crm)/notifications/route.tsx` | `SuperAdmin`, `Manager`, `Mentor` | Страница всех уведомлений: для `SuperAdmin`/`Manager` — `GET /CashControlNotifications`, для `Mentor` — `GET /MyNotifications`. Фильтр «Все / Непрочитанные», «Прочитать все», глубокие ссылки (`getNotificationLink`). |
| 51 | `/settings` | `routes/(crm)/settings/route.tsx` | Все авторизованные | Layout/индекс настроек с боковой/вкладочной навигацией по подразделам настроек. |
| 52 | `/settings/subjects` | `routes/(crm)/settings/subjects/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Справочник предметов (`GET/POST/PUT/DELETE /Subject`). |
| 53 | `/settings/printers` | `routes/(crm)/settings/printers/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Настройка чековых принтеров и шаблона чека: `GET/PUT /Center/receipt-settings`, живой PNG-предпросмотр (`POST /Center/receipt-settings/preview`), управление агентами печати (`GET /Center/receipt-agents`, код привязки `POST /Center/receipt-agents/pairing-code`, переименование, удаление, тестовая печать `test-print`), скачивание инсталлятора (`GET /ReceiptAgent/installer/info` + `RECEIPT_INSTALLER_URL`). |
| 54 | `/settings/sms-templates` | `routes/(crm)/settings/sms-templates/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Управление шаблонами авто-SMS (`GET /sms-templates/events`, `GET /sms-templates`): включение/выключение (`PATCH /sms-templates/:eventType/toggle` с защитой кассовых шаблонов через `SMS_CASH_DESK_DISABLE`), редактирование (`PUT /sms-templates/:eventType`), сброс (`DELETE /sms-templates/:eventType`), тестовая отправка (`POST /sms-templates/:eventType/test`). |
| 55 | `/settings/sms-logs` | `routes/(crm)/settings/sms-logs/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Мониторинг SMS филиала (`SmsMonitoring`, `scope="center"`): 4 вкладки (`SmsSummaryTab`, `SmsLogTab`, `SmsCampaignsTab`, `SmsBalanceTab`) + настройки лимитов рассылок (`GET/PUT /sms/campaign-settings`). |
| 56 | `/settings/sms-logs/new` | `routes/(crm)/settings/sms-logs/new/route.tsx` | `SuperAdmin`, `Admin`, `Manager` | Конструктор массовой SMS-рассылки филиала (`SmsCampaignComposer`): выбор аудитории, подсчёт сегментов, планирование, предпросмотр (`POST /sms/campaigns/preview`), отправка (`POST /sms/campaigns`). |
| 57 | `/settings/audit` | `routes/(crm)/settings/audit/route.tsx` | `SuperAdmin`, `Manager` | Журнал аудита изменений (`GET /Audit`, группировка по действиям `GET /Audit/actions` и `GET /Audit/actions/:id`), панель деталей изменения (`AuditEntrySheet`). |
| 58 | `/settings/export-logs` | `routes/(crm)/settings/export-logs/route.tsx` | `SuperAdmin`, `Manager` | Журнал выгрузок Excel-отчётов (`GET /Export/logs` по 19 типам `ExportLogType`). |
| 59 | `/settings/login-log` | `routes/(crm)/settings/login-log/route.tsx` | `SuperAdmin`, `Manager` | Журнал входов пользователей в систему (`GET /Audit/logins`, парсинг браузера и ОС через `shortUserAgent`). |

### 3.8. Платформенные разделы `SuperAdmin` (9 маршрутов)

| № | Маршрут | Файл маршрута | Роли | Назначение, компоненты, фильтры и действия |
|---:|---|---|---|---|
| 60 | `/centers` | `routes/(crm)/centers/route.tsx` | `SuperAdmin` | Таблица всех учебных центров (`GET /Center/paginated`), поиск, переход к созданию (`/centers/create`) и демо-филиалу (`/centers/demo`), удаление (`DELETE /Center/:id`). |
| 61 | `/centers/create` | `routes/(crm)/centers/create/route.tsx` | `SuperAdmin` | Создание нового учебного центра (`createCenterSchema`, `POST /Center` `FormData`). |
| 62 | `/centers/demo` | `routes/(crm)/centers/demo/route.tsx` | `SuperAdmin` | Генератор демо-филиала (`GET /DemoData/status`, `POST /DemoData/generate`): прогресс, сводка созданных сущностей, таблица тестовых логинов/паролей для всех ролей, автопроверки. |
| 63 | `/centers/:id` | `routes/(crm)/centers/id/route.tsx` | `SuperAdmin` | Карточка учебного центра (`GET /Center/by-id`, `GET /Center/:id/billing-overview`): управление подпиской и тарифом (`PATCH /Center/:id/tariff`, `POST /Center/:id/subscription/suspend`, `POST /Center/:id/subscription/resume`, `POST /Center/:id/sms/adjust`), вкладки истории (`tariff-history`, `subscription-history`, `sms/transactions`). |
| 64 | `/centers/:id/edit` | `routes/(crm)/centers/id/edit/route.tsx` | `SuperAdmin` | Редактирование учебного центра (`updateCenterSchema`, `PUT /Center?id=` `FormData` + `extractTariffPayload`). |
| 65 | `/billing` | `routes/(crm)/billing/route.tsx` | `SuperAdmin` | SaaS-биллинг всех филиалов (`GET /Center/billing-overview`), быстрые модалки смены тарифа, приостановки, возобновления и корректировки SMS-баланса. |
| 66 | `/sms-logs` | `routes/(crm)/sms-logs/route.tsx` | `SuperAdmin` | Платформенный мониторинг SMS по всем центрам (`SmsMonitoring`, `scope="platform"`): включает сводную таблицу по филиалам (`GET /sms/summary/centers`), баланс провайдера OsonSMS (`GET /sms/provider-balance`) и принудительное обновление статуса доставки (`POST /sms/logs/:id/refresh-delivery`). |
| 67 | `/sms-logs/new` | `routes/(crm)/sms-logs/new/route.tsx` | `SuperAdmin` | Конструктор SMS-кампании на уровне платформы (`SmsCampaignComposer`, `scope="platform"`). |
| 68 | `/background-jobs` | `routes/(crm)/background-jobs/route.tsx` | `SuperAdmin` | Мониторинг фоновых задач Hangfire (`GET /BackgroundTask/status`, ручной запуск `POST /BackgroundTask/trigger/:jobId`). |

*(Примечание: В таблицах 3.1–3.8 подробно расписаны все **53** маршрута из `app/routes.ts`: 1 `index` + 52 `route(...)`, сгруппированные по модулям).*

---

## 4. Каталог UI-компонентов и модальных окон Web-версии (341 файл)

### 4.1. Layout-компоненты (`app/components/layout/` — 13 файлов)
1. `CenterSwitcher.tsx` — выпадающий список выбора филиала для `SuperAdmin` (`GET /Center/simple-paginated`, сохраняет `centerId` в `useSelectedCenterStore`).
2. `Header.tsx` — верхняя панель CRM с триггером сайдбара, глобальным поиском (`CommandPalette`), `SubscriptionStatusPill` и колокольчиком (`NotificationBell`).
3. `LanguageSwitcher.tsx` — переключатель языка (`ru`, `en`, `tg`).
4. `ModeToggle.tsx` — переключатель темы (`light`, `dark`, `system`).
5. `NavigationProgress.tsx` — индикатор загрузки при переходах между страницами (`nprogress`).
6. `NavMain.tsx` — меню сайдбара с фильтрацией по ролям/правам (`getVisibleNavigation`).
7. `NotificationBell.tsx` — поповер колокольчика уведомлений с бейджем непрочитанных (`refetchInterval: 60_000`), списком последних уведомлений и переходом на `/notifications`.
8. `Panel.tsx` — базовый карточный контейнер для секций и панелей фильтров.
9. `Sidebar.tsx` — главный сайдбар приложения.
10. `Splash.tsx` — полноэкранный сплэш-экран при инициализации.
11. `SubscriptionStatusPill.tsx` — индикатор статуса подписки центра (`Active` / `Grace` / `ReadOnly`).
12. `ToasterProvider.tsx` — провайдер уведомлений `sonner`.
13. `UserNav.tsx` — меню текущего пользователя в сайдбаре (переход в `/profile`, выход из аккаунта).

### 4.2. Глобальные и переиспользуемые модальные окна (`app/components/modals/` — 55 файлов)
1. `CalculationErrorsModal.tsx` — список ошибок массового расчёта зарплаты (`POST /Payroll/calculate-all`).
2. `ChangeMailModal.tsx` — смена email текущего пользователя (`PUT /User/change-email`).
3. `ChangePasswordModal.tsx` — смена пароля текущего пользователя (`PUT /Account/change-password`).
4. `ContractModals.tsx` + `ContractFormModal/*` (4 файла) — создание, редактирование и удаление зарплатных договоров (`POST/PUT/DELETE /PayrollContract`).
5. `ContractVersionsModal.tsx` — просмотр истории версий договора (`GET /PayrollContract/:role/:id/history`).
6. `CreateClassRoomModal.tsx` / `UpdateClassRoomModal.tsx` — создание и редактирование аудитории.
7. `CreateCourseModal.tsx` / `UpdateCourseModal.tsx` — создание и редактирование курса с обложкой.
8. `CreateTransactionModal.tsx` — создание ручной приходной/расходной операции кассы (`POST /Transaction` с `Idempotency-Key`).
9. `EmployeeScheduleModal.tsx` — настройка версионированного рабочего графика сотрудника (`PUT /Timesheet/schedule/:employeeUserId`).
10. `MentorConflictDialog.tsx` — модальное окно подтверждения конфликта времени преподавателя (`409 MENTOR_TIME_CONFLICT`).
11. `ReasonModal.tsx` — универсальное модальное окно ввода обязательной причины действия (`reasonSchema`).
12. `ReverseTransactionModal.tsx` — сторно (отмена) транзакции кошелька (`POST /StudentAccounts/antigravity` с `Idempotency-Key`).
13. `SalaryDetailModal/*` (29 файлов) — интерактивный расчётный листок (`GET /Payroll/records/:id`): начисления, группы, ученики, опоздавшие оплаты, корректировки строк (`POST /Payroll/line-corrections`), ручные строки (`POST /Payroll/manual-lines`), бонусы/штрафы/авансы (`POST/PUT/DELETE /Payroll/adjustments`), таймлайн событий и предупреждения (`StaleRecordAlert`, `NegativeNetAlert`, `UnconfirmedLessonsWarning`).
14. `SalaryPaymentModal.tsx` — выплата зарплаты по ведомости (`POST /Payroll/:id/pay` с `Idempotency-Key`).
15. `StudentAccountTopUpModal.tsx` — пополнение кошелька студента (`POST /StudentAccounts/topup` с `Idempotency-Key` и автопечатью чека `useReceiptPrint`).
16. `StudentAccountWithdrawModal.tsx` — возврат средств с кошелька студента (`POST /StudentAccounts/withdraw` с `Idempotency-Key`).
17. `UpdateCandidateStatusModal.tsx` — изменение статуса кандидата (`PATCH /candidates/:id/status`).
18. `UpdateProfilePictureModal.tsx` — загрузка и обновление аватара профиля (`PUT /User/profile-picture`).
19. `UpsertAdjustmentModal/*` (3 файла) — добавление и редактирование премии/штрафа/аванса/ручной строки к зарплатной ведомости.

### 4.3. Общие доменные и инфраструктурные компоненты (`app/components/shared/` — 119 файлов)
- **Таблицы, списки и фильтрация:** `DataTable.tsx`, `ColumnToggle.tsx`, `SelectionColumn.tsx`, `ListPagination.tsx`, `SimplePager.tsx`, `FilterSheet.tsx`, `FilterField.tsx`, `FilterChip.tsx`, `PeriodFilter.tsx`, `ShowMoreToggle.tsx`, `ExportButton.tsx`, `EmptyState.tsx`.
- **Поля выбора и ввода:** `CustomInput.tsx`, `CustomSelect.tsx`, `DateInputField.tsx`, `DateRangePicker.tsx`, `MonthPicker.tsx`, `MultiDatePicker.tsx`, `WeekdayPicker.tsx`, `FileInputField.tsx`, `PastEditReasonField.tsx`, `TariffFormFields.tsx`.
- **Навигация и защита форм:** `CommandPalette.tsx`, `ConfirmDialog.tsx`, `LeaveGuardDialog.tsx`, `UnsavedChangesBar.tsx`, `Modal.tsx`, `AsideTabs.tsx`.
- **Отображение данных и карточек:** `StatCard.tsx`, `InfoItem.tsx`, `DetailRow.tsx`, `SectionHeading.tsx`, `FormSection.tsx`, `ByIdSkeleton.tsx`, `UserAvatar.tsx`, `UniversalImage.tsx`, `PhoneLink.tsx`, `ReceiptLink.tsx`, `PaymentStatusBadge.tsx`, `ContractCard.tsx`, `ContractRow.tsx`, `GroupCard.tsx`, `GroupCardSkeleton.tsx`, `ClusterGroupCard.tsx`, `ClusterGroupCardSkeleton.tsx`, `NotificationItem.tsx`, `ProfileHeader.tsx`, `ProfilePersonalInfo.tsx`.
- **Модуль карточки студента (`Student*`, 20 файлов):** `StudentHeader.tsx`, `StudentOverview.tsx`, `StudentKpiRow.tsx`, `StudentWalletCard.tsx`, `StudentToPayCard.tsx`, `StudentPaymentSummaryPanel.tsx`, `StudentPaymentRow.tsx`, `StudentPaymentBadge.tsx`, `StudentTransactions.tsx`, `StudentTransactionItem.tsx`, `StudentGroups.tsx`, `StudentGroupOverviewCard.tsx`, `StudentGroupMetrics.tsx`, `StudentClusterOverviewCard.tsx`, `StudentUpcomingLessons.tsx`, `StudentComments.tsx`, `StudentJournalCommentItem.tsx`, `StudentDetailsPanel.tsx`, `StudentSmsHistory.tsx`, `StudentPickerColumns.tsx`.
- **Модуль дашборда ментора (`Mentor*`, 14 файлов):** `MentorHeader.tsx`, `MentorDashboard.tsx`, `MentorDashboardSkeleton.tsx`, `MentorStats.tsx`, `MentorDetailsPanel.tsx`, `MentorWeeklySchedule.tsx`, `MentorScheduleRows.tsx`, `MentorGroups.tsx`, `MentorGroupRow.tsx`, `MentorRecentLessons.tsx`, `MentorSalaryHistory.tsx`, `MentorSalaryRows.tsx`, `MentorRecentActivities.tsx`, `MentorActivityRows.tsx`.
- **Модуль аудита (`shared/audit/*`, 15 файлов):** `AuditActionBadge.tsx`, `AuditChangeLine.tsx`, `AuditChangesSummary.tsx`, `auditColumn.tsx`, `AuditEntityInfo.tsx`, `AuditEntryCompactItem.tsx`, `AuditEntryDetails.tsx`, `AuditEntrySheet.tsx`, `AuditHistoryButton.tsx`, `AuditHistoryPanel.tsx`, `AuditHistorySheet.tsx`, `AuditStampCell.tsx`, `AuditStampInfo.tsx`, `EntityAuditHistory.tsx`, `LoginResultBadge.tsx`.
- **Модуль SMS и рассылок (`shared/sms/*`, 47 файлов):** `SmsMonitoring.tsx`, `SmsSummaryTab.tsx`, `SmsLogTab.tsx`, `SmsCampaignsTab.tsx`, `SmsBalanceTab.tsx`, `SmsCampaignComposer.tsx` и все дочерние компоненты аналитики, таблиц, предпросмотра и выбора аудитории.

---

## 5. Ключевая бизнес-логика и правила валидации (27 файлов в `app/validations/*.ts`)

1. **Идемпотентность денежных операций и защита от гонок (`app/lib/idempotency.ts`, `app/hooks/useIdempotencyKey.ts`):**
   - Заголовок `Idempotency-Key: <UUIDv4>` передаётся в 5 финансовых мутациях:
     1. `POST /StudentAccounts/topup`
     2. `POST /StudentAccounts/withdraw`
     3. `POST /StudentAccounts/antigravity`
     4. `POST /Payroll/:id/pay`
     5. `POST /Transaction`
     *(а в `POST /sms/campaigns` поле `idempotencyKey` передаётся в JSON-теле).*
   - При изменении скидок (`POST /Discounts`, `POST/PUT/DELETE /Discounts/cluster`) используется `withConcurrentUpdateRetry()` (`retryOnConcurrentUpdate: true`).
   - При ошибке `422 IDEMPOTENCY_KEY_REUSED` хук `resetOnReuse(error)` сбрасывает ключ для следующей отправки.

2. **Точность денежных сумм (`app/validations/money.ts`):**
   - Лимит кассовых операций: `MAX_CASHIER_AMOUNT = 1_000_000` сомони.
   - Лимит зарплатных операций: `MAX_PAYROLL_AMOUNT = 10_000_000` сомони.
   - Не более 2 знаков после запятой (`Math.round(value * 100) / 100 === value`).

3. **Часовой пояс Душанбе (`UTC+5`) и форматы дат (`app/lib/date.ts`):**
   - Вся логика «сегодня», «в прошлом», «возраст студента» (`ageFromBirthday`) работает по часовому поясу `Asia/Dushanbe` (`UTC+5` без переходов на летнее время) через `dushanbeToday()`, `isBeforeDushanbeToday()`, `isAfterDushanbeToday()`.

4. **Правило редактирования расписания в прошлом (`app/hooks/usePastEditRules.ts`, `app/validations/pastEdit.ts`):**
   - Любое изменение расписания или урока за дату раньше `dushanbeToday()` разрешено только при наличии `Action.SCHEDULE_EDIT_PAST` (`SuperAdmin`, `Manager`) и требует указания `reason` (от 5 до 500 символов).
   - Если сервер вернул `400 PAST_EDIT_REASON_REQUIRED`, `isPastEditReasonRequired(error)` принудительно включает поле причины (`forceReason: true`).

5. **Инвалидация связанных финансовых кешей (`app/lib/payment-invalidation.ts`):**
   - Любое движение по кошельку или зачисление в активную группу синхронно меняет долги, поэтому `invalidatePaymentState` инвалидирует 12 семейств ключей: `student-account`, `student-account-logs`, `student-groups-overview`, `student`, `students`, `group-students`, `cluster-group`, `cluster-group-students`, `cluster-group-left-students`, `student-payment-summary`, `dashboard-debts`, `payment-debt-status`.

6. **Подсчёт сегментов SMS и защита кассовых шаблонов (`app/lib/smsSegment.ts`, `app/lib/sms.ts`, `app/types/smsTemplate.ts`):**
   - Кодировка GSM-7: 1 сегмент = до 160 символов, составное = по 153 символа.
   - Кодировка UCS-2 (кириллица, таджикские символы, эмодзи): 1 сегмент = до 70 символов, составное = по 67 символов.
   - Шаблоны кассовых событий (`WalletTopUp`, `WalletWithdraw`, `WalletReversal`) могут отключаться только ролями с `Action.SMS_CASH_DESK_DISABLE` (`SuperAdmin`, `Manager`) и обязаны сохранять плейсхолдер `{receipt_link}`.

7. **Печать чеков и пуллинг статуса (`app/hooks/useReceiptPrint.ts`):**
   - Вызывает `POST /StudentAccounts/logs/:logId/print` (или `POST /Center/receipt-agents/:agentId/test-print`), затем опрашивает `GET /StudentAccounts/logs/:logId/print-status` каждые `1500` мс (до `8000` мс в статусе `Queued` и до `30000` мс в статусе `Processing`).

8. **Клиентский и серверный контроль выгрузок Excel (`ExportButton.tsx`, `app/lib/exportLog.ts`):**
   - Клиент блокирует выгрузку, если `totalRecords > 50_000` (`MAX_EXPORT_ROWS`).
   - Сервер логирует каждую выгрузку по 19 типам `ExportLogType`, доступным в `/settings/export-logs`.

---

## 6. Полный реестр API-запросов Web-версии (37 модулей, 248 функций + 1 URL-константа)

> Все пути ниже указаны относительно базового префикса `/api` (`baseURL = VITE_API_URL + '/api'`). Если не указано `[publicApiClient]`, запрос выполняется через авторизованный `apiClient` с заголовком `Authorization: Bearer <token>`.

### 6.1. `app/api/audit.ts` (`auditApi` — 5 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 1 | `getList` | `GET` | `/Audit` | Query: `AuditQuery` (`from?`, `to?`, `userId?`, `centerId?`, `entityType?`, `entityId?`, `action?`, `pageNumber?`, `pageSize?`) | `AuditResponse` | Плоский список записей аудита изменений (`/settings/audit`) |
| 2 | `getActions` | `GET` | `/Audit/actions` | Query: `AuditQuery` | `AuditActionsResponse` | Сгруппированная лента аудита по действиям сотрудников (`correlationId`, до 50 записей в группе) |
| 3 | `getAction` | `GET` | `/Audit/actions/:id` | Path: `id` | `AuditActionGroup` | Полный список записей одного группового действия (если `recordsTruncated: true`) |
| 4 | `getEntityHistory` | `GET` | `/Audit/:entityType/:entityId` | Path: `entityType`, `entityId`; Query: `{ pageNumber, pageSize }` | `AuditResponse` | Полная история изменений конкретной записи (`AuditHistorySheet`, `EntityAuditHistory`) |
| 5 | `getLogins` | `GET` | `/Audit/logins` | Query: `LoginLogQuery` (`from?`, `to?`, `userId?`, `centerId?`, `result?`, `failedOnly?`, `ipAddress?`, `pageNumber?`, `pageSize?`) | `LoginLogResponse` | Журнал попыток входа в систему (`/settings/login-log`, `RecentLoginsPanel`) |

### 6.2. `app/api/auth.ts` (`authApi` — 9 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 6 | `login` | `POST` | `/Account/login` | `[publicApiClient]` JSON: `{ username, password }` | `LoginResponse` (`ApiResponse<string>`) | Авторизация и получение JWT (`/login`) |
| 7 | `sendOtp` | `POST` | `/Account/send-otp` | `[publicApiClient]` JSON: `{ username }` | `ApiResponse<null>` | Отправка SMS с OTP-кодом восстановления пароля (`/forgot-password`, шаг 1) |
| 8 | `verifyOtp` | `POST` | `/Account/verify-otp` | `[publicApiClient]` JSON: `{ username, otpCode }` | `VerifyOtpResponse` | Проверка 6-значного OTP и получение `resetToken` (`/forgot-password`, шаг 2) |
| 9 | `resetPassword` | `POST` | `/Account/reset-password` | `[publicApiClient]` JSON: `{ resetToken, newPassword, confirmPassword }` | `ApiResponse<null>` | Сброс пароля по `resetToken` (`/forgot-password`, шаг 3) |
| 10 | `me` | `GET` | `/User/me` | — | `ApiResponse<User>` | Профиль текущего авторизованного пользователя (`useUser`, `/profile`) |
| 11 | `roles` | `GET` | `Account/roles` | — | `Roles` (`{ data: string[] }`) | Получение списка ролей системы |
| 12 | `changePassword` | `PUT` | `/Account/change-password` | JSON: `{ oldPassword, password, confirmPassword }` | `ApiResponse<null>` | Смена пароля текущего пользователя (`ChangePasswordModal`) |
| 13 | `changeMail` | `PUT` | `/User/change-email` | JSON: `{ newEmail }` | `ApiResponse<null>` | Смена email текущего пользователя (`ChangeMailModal`) |
| 14 | `updateProfilePicture` | `PUT` | `/User/profile-picture` | `FormData` (`profilePicture`, `multipart/form-data`) | `ApiResponse<null>` | Обновление аватара текущего пользователя (`UpdateProfilePictureModal`) |

### 6.3. `app/api/backgroundJobs.ts` (`backgroundJobsApi` — 2 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 15 | `getStatus` | `GET` | `/BackgroundTask/status` | — | `BackgroundJob[]` | Статус фоновых задач Hangfire (`/background-jobs`, только `SuperAdmin`) |
| 16 | `trigger` | `POST` | `/BackgroundTask/trigger/:jobId` | Path: `jobId` | `TriggerBackgroundJobResponse` | Ручной запуск фоновой задачи (`TriggerJobDialog`) |

### 6.4. `app/api/candidate.ts` (`candidateApi` — 3 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 17 | `getAll` | `GET` | `/candidates` | Query: `{ pageNumber, pageSize, ...filtersToParams(filters) }` | `CandidatesResponse` | Пагинированный список кандидатов (`/candidates`) |
| 18 | `create` | `POST` | `/candidates/public` | JSON: `CreateCandidateInput` | `CandidateDetailResponse` | Создание кандидата (`/candidates/create` и публичная анкета `/create/candidate/:centerId`) |
| 19 | `update` | `PATCH` | `/candidates/:id/status` | Path: `id`; JSON: `{ id, status }` | `CandidateDetailResponse` | Обновление статуса кандидата (`UpdateCandidateStatusModal`) |

### 6.5. `app/api/cashControl.ts` (`cashControlApi` — 8 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 20 | `getSummary` | `GET` | `/CashControl/summary` | Query: `CashControlQuery` (`centerId?`, `from?`, `to?`, `cashierId?`) | `CashControlSummaryResponse` | Сводка по кассирам и счётчики бейджей вкладок (`/cash-control`) |
| 21 | `getOperations` | `GET` | `/CashControl/operations` | Query: `CashControlQuery & { withoutReceipt?, method?, unknownMethod? }` | `CashOperationsResponse` | Список операций кошелька, в т.ч. без чека (`WithoutReceiptTab`) |
| 22 | `getCorrections` | `GET` | `/CashControl/corrections` | Query: `CashControlQuery & { kind? }` | `CashCorrectionsResponse` | Отмены, возвраты, корректировки и скидки (`CorrectionsTab`) |
| 23 | `getSmsProblems` | `GET` | `/CashControl/sms-problems` | Query: `CashControlQuery` | `CashSmsProblemsResponse` | Проблемы с доставкой/отправкой кассовых SMS (`SmsProblemsTab`) |
| 24 | `getSuspiciousPhones` | `GET` | `/CashControl/suspicious-phones` | Query: `CashControlQuery` | `SuspiciousPhonesResponse` | Совпадения телефонов студентов с сотрудниками/другими студентами (`SuspiciousPhonesTab`) |
| 25 | `getExpenses` | `GET` | `/CashControl/expenses` | Query: `CashControlQuery` | `CashExpensesResponse` | Расходы кассы (`ExpensesTab`) |
| 26 | `getChargeAnomalies` | `GET` | `/CashControl/charge-anomalies` | Query: `CashControlQuery` | `ChargeAnomaliesResponse` | Аномалии биллинга и списаний (`ChargeAnomaliesTab`) |
| 27 | `getAttendingNotPaying` | `GET` | `/CashControl/attending-not-paying` | Query: `CashControlQuery` | `AttendingNotPayingResponse` | Ученики, посещающие уроки без оплаты (`AttendingNotPayingTab`) |

### 6.6. `app/api/cashControlNotifications.ts` (`cashControlNotificationsApi` — 4 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 28 | `getAll` | `GET` | `/CashControlNotifications` | Query: `{ unreadOnly?, pageNumber, pageSize }` | `CashControlNotificationsResponse` | Уведомления контроля кассы для `SuperAdmin`/`Manager` (`/notifications`, `NotificationBell`) |
| 29 | `getUnreadCount` | `GET` | `/CashControlNotifications/unread-count` | — | `UnreadCountResponse` | Количество непрочитанных уведомлений контроля кассы |
| 30 | `markRead` | `POST` | `/CashControlNotifications/:id/read` | Path: `id` | `void` | Отметить одно уведомление прочитанным |
| 31 | `markAllRead` | `POST` | `/CashControlNotifications/read-all` | — | `void` | Отметить все уведомления прочитанными |

### 6.7. `app/api/centers.ts` (`centersApi` — 16 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 32 | `getAll` | `GET` | `/Center` | — | `CentersResponse` | Список всех центров без пагинации |
| 33 | `getPaginated` | `GET` | `/Center/paginated` | Query: `{ pageNumber, pageSize, ...filtersToParams(filters) }` | `CentersPaginatedResponse` | Пагинированный список центров (`/centers`) |
| 34 | `delete` | `DELETE` | `/Center/:id` | Path: `id` | `void` | Удаление учебного центра |
| 35 | `create` | `POST` | `/Center` | `FormData` (`multipart/form-data`) | `CenterDetailResponse` | Создание учебного центра (`/centers/create`) |
| 36 | `update` | `PUT` | `/Center` | Query: `{ id }`; `FormData` (`multipart/form-data`) | `CenterDetailResponse` | Обновление учебного центра (`/centers/:id/edit`) |
| 37 | `getSimple` | `GET` | `/Center/simple-paginated` | — | `CenterOption[]` | Компактный список `{ id, name }[]` для `CenterSwitcher` и селектов |
| 38 | `getById` | `GET` | `/Center/by-id` | Query: `{ id }` | `CenterResponse` | Детали центра по ID (`/centers/:id`) |
| 39 | `setTariff` | `PATCH` | `/Center/:id/tariff` | Path: `id`; JSON: `SetTariffRequest` | `void` | Изменение лимита студентов, сроков подписки и начисление SMS (`TariffEditModal`) |
| 40 | `suspendSubscription` | `POST` | `/Center/:id/subscription/suspend` | Path: `id`; JSON: `{ reason? }` | `void` | Приостановка подписки центра в режим `ReadOnly` (`SuspendCenterModal`) |
| 41 | `resumeSubscription` | `POST` | `/Center/:id/subscription/resume` | Path: `id`; JSON: `{ reason? }` | `void` | Возобновление подписки центра (`ResumeCenterModal`) |
| 42 | `adjustSmsBalance` | `POST` | `/Center/:id/sms/adjust` | Path: `id`; JSON: `{ delta, comment }` | `void` | Ручная корректировка баланса SMS центра (`SmsAdjustModal`) |
| 43 | `getBillingOverview` | `GET` | `/Center/billing-overview` | Query: `{ pageNumber?, pageSize? }` | `BillingOverviewResponse` | Сводная таблица биллинга всех центров (`/billing`) |
| 44 | `getCenterBillingOverview` | `GET` | `/Center/:id/billing-overview` | Path: `id` | `BillingOverviewItem` | Сводка биллинга одного центра (`/centers/:id`) |
| 45 | `getTariffHistory` | `GET` | `/Center/:id/tariff-history` | Path: `id`; Query: `{ pageNumber?, pageSize? }` | `TariffHistoryResponse` | История изменений тарифа центра |
| 46 | `getSmsTransactions` | `GET` | `/Center/:id/sms/transactions` | Path: `id`; Query: `{ pageNumber?, pageSize? }` | `SmsLedgerResponse` | История движений баланса SMS центра |
| 47 | `getSubscriptionHistory` | `GET` | `/Center/:id/subscription-history` | Path: `id`; Query: `{ pageNumber?, pageSize? }` | `SubscriptionHistoryResponse` | История переходов статуса подписки центра |

### 6.8. `app/api/classroom.ts` (`classroomApi` — 4 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 48 | `getAll` | `GET` | `/ClassRoom` | Query: `{ pageNumber, pageSize, ...filtersToParams(filters) }` | `ClassRoomsResponse` | Пагинированный список аудиторий (`/auditoriums`, селекты) |
| 49 | `create` | `POST` | `/ClassRoom` | JSON: `{ name, description, capacity }` | `ClassRoomsResponse` | Создание аудитории (`CreateClassRoomModal`) |
| 50 | `update` | `PUT` | `/ClassRoom` | JSON: `{ id, name, description, capacity, isActive }` | `ClassRoomsResponse` | Обновление аудитории (`UpdateClassRoomModal`) |
| 51 | `delete` | `DELETE` | `/ClassRoom/:id` | Path: `id` | `void` | Удаление аудитории |

### 6.9. `app/api/clusterDiscounts.ts` (`clusterDiscountsApi` — 4 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 52 | `create` | `POST` | `/Discounts/cluster` | JSON: `{ studentId, clusterGroupId, discountAmount }` (`retryOnConcurrentUpdate: true`) | `void` | Назначение скидки студенту в кластерном потоке (`ClusterDiscountModal`) |
| 53 | `update` | `PUT` | `/Discounts/cluster` | JSON: `{ id, discountAmount }` (`retryOnConcurrentUpdate: true`) | `void` | Изменение скидки в кластерном потоке |
| 54 | `remove` | `DELETE` | `/Discounts/cluster/:id` | Path: `id` (`retryOnConcurrentUpdate: true`) | `void` | Удаление скидки в кластерном потоке |
| 55 | `preview` | `GET` | `/Discounts/cluster/preview` | Query: `{ studentId, clusterGroupId, month?, year? }` | `{ data: ClusterDiscountPreview }` | Предпросмотр суммы к оплате с учётом скидки |

### 6.10. `app/api/clusterGroup.ts` (`clusterGroupApi` — 22 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 56 | `getAll` | `GET` | `/ClusterGroup/filter` | Query: `{ pageNumber, pageSize, expand, ...filtersToParams(filters) }` | `ClusterGroupsResponse` | Список кластерных потоков (`/cluster-groups`) |
| 57 | `getById` | `GET` | `/ClusterGroup/:id` | Path: `id` | `{ data: ClusterGroup }` | Детали кластерного потока и его подгрупп (`/cluster-groups/:id`) |
| 58 | `getSimple` | `GET` | `/ClusterGroup/simple` | — | `ClusterGroupSimpleResponse` | Компактный список `{ id, name }[]` для пикеров |
| 59 | `create` | `POST` | `/ClusterGroup` | `FormData` (`multipart/form-data`) | `{ message: string }` | Создание кластерного потока вместе с подгруппами (`/cluster-groups/create`) |
| 60 | `update` | `PUT` | `/ClusterGroup` | `FormData` (`multipart/form-data`) | `{ message: string }` | Обновление кластерного потока (`/cluster-groups/:id/edit`) |
| 61 | `delete` | `DELETE` | `/ClusterGroup/:id` | Path: `id` | `void` | Удаление кластерного потока |
| 62 | `activate` | `POST` | `/ClusterGroup/:id/activate` | Path: `id` | `{ message: string }` | Пакетная активация потока и списание абонентской платы |
| 63 | `checkSubgroupSchedule` | `POST` | `/ClusterGroup/check-subgroup-schedule` | JSON: `ScheduleConflictCheck` | `void` | Предварительная проверка расписания подгруппы на конфликты |
| 64 | `getSubgroup` | `GET` | `/ClusterGroup/:clusterGroupId/subgroups/:subgroupId` | Path: `clusterGroupId`, `subgroupId` | `{ data: ClusterSubgroupDetail }` | Детали подгруппы, явных дат занятий и назначенных менторов |
| 65 | `getSubgroupLessonHistory` | `GET` | `/ClusterGroup/:clusterGroupId/subgroups/:subgroupId/lesson-history` | Path: `clusterGroupId`, `subgroupId`; Query: `{ pageNumber, pageSize }` | `ClusterPaginatedResponse<SubgroupLessonHistoryItem>` | История проведённых уроков подгруппы с указанием преподавателя |
| 66 | `addSubgroup` | `POST` | `/ClusterGroup/:clusterGroupId/subgroups` | Path: `clusterGroupId`; `FormData` | `{ message: string }` | Добавление предметной подгруппы в поток (`AddSubgroupModal`) |
| 67 | `updateSubgroup` | `PUT` | `/ClusterGroup/:clusterGroupId/subgroups/:subgroupId` | Path: `clusterGroupId`, `subgroupId`; `FormData` | `{ message: string }` | Редактирование подгруппы (`EditSubgroupModal`, с `reason` при правке прошлого) |
| 68 | `rescheduleSubgroup` | `PUT` | `/ClusterGroup/:clusterGroupId/subgroups/:subgroupId/reschedule` | Path: `clusterGroupId`, `subgroupId`; JSON: `{ lessonDays, lessonStartTime, lessonEndTime, startDate, endDate }` | `{ message: string }` | Продление/перенос окна расписания подгруппы |
| 69 | `deleteSubgroup` | `DELETE` | `/ClusterGroup/:clusterGroupId/subgroups/:subgroupId` | Path: `clusterGroupId`, `subgroupId` | `void` | Удаление подгруппы из потока |
| 70 | `setSubgroupLessonDates` | `PUT` | `/ClusterGroup/:clusterGroupId/subgroups/:subgroupId/lesson-dates` | Path: `clusterGroupId`, `subgroupId`; JSON: `SetSubgroupLessonDatesRequest` | `{ data: SetSubgroupLessonDatesResult }` | Установка явных дат занятий и менторов по дням (`SetLessonDatesModal`) |
| 71 | `setSubgroupMentors` | `PUT` | `/ClusterGroup/:clusterGroupId/subgroups/:subgroupId/mentors` | Path: `clusterGroupId`, `subgroupId`; JSON: `{ mentorIds, confirmMentorConflicts? }` | `void` | Назначение состава преподавателей подгруппы |
| 72 | `getStudents` | `GET` | `/ClusterGroup/:clusterGroupId/students` | Path: `clusterGroupId`; Query: `{ includeInactive, pageNumber?, pageSize? }` | `ClusterPaginatedResponse<ClusterGroupStudent>` | Список активных студентов кластерного потока |
| 73 | `getLeftStudents` | `GET` | `/ClusterGroup/:clusterGroupId/left-students` | Path: `clusterGroupId`; Query: `{ pageNumber, pageSize }?` | `ClusterPaginatedResponse<ClusterGroupStudent>` | Список выбывших студентов кластерного потока |
| 74 | `addStudents` | `POST` | `/ClusterGroup/:clusterGroupId/students` | Path: `clusterGroupId`; JSON: `{ studentIds }` | `{ data: AddClusterGroupStudentsResult; message }` | Зачисление студентов в кластерный поток (`AddStudentsModal`) |
| 75 | `leaveStudent` | `POST` | `/ClusterGroup/:clusterGroupId/students/:studentId/leave` | Path: `clusterGroupId`, `studentId`; JSON: `{ reason? }` | `void` | Отчисление студента из кластерного потока (`LeaveStudentModal`) |
| 76 | `transferStudents` | `POST` | `/ClusterGroup/transfer` | JSON: `{ sourceClusterGroupId, targetClusterGroupId, studentIds }` | `{ message: string }` | Массовый перевод студентов между кластерными потоками (`TransferStudentsModal`) |
| 77 | `getExpiringSubgroups` | `GET` | `/ClusterGroup/expiring-subgroups` | Query: `{ daysAhead = 7, pageNumber?, pageSize?, centerId? }` | `ClusterPaginatedResponse<ExpiringSubgroup>` | Список подгрупп с истекающим расписанием (`/dashboard/schedule`) |

### 6.11. `app/api/clusters.ts` (`clustersApi` — 9 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 78 | `getAll` | `GET` | `/Cluster/filter` | Query: `{ pageNumber, pageSize, ...filtersToParams(filters) }` | `ClustersResponse` | Список кластеров (`/clusters`) |
| 79 | `getById` | `GET` | `/Cluster/:id` | Path: `id` | `{ data: Cluster }` | Детали кластера (`/clusters/:id`, `/clusters/:id/edit`) |
| 80 | `getSimple` | `GET` | `/Cluster/simple` | Query: `{ pageNumber: 1, pageSize: 100 }` | `ClusterSimpleResponse` | Компактный список `{ id, name }[]` для селектов |
| 81 | `create` | `POST` | `/Cluster` | `FormData` (`multipart/form-data`) | `{ data: string }` | Создание кластера (`/clusters/create`) |
| 82 | `update` | `PUT` | `/Cluster` | `FormData` (`multipart/form-data`) | `{ message: string }` | Обновление кластера (`/clusters/:id/edit`) |
| 83 | `delete` | `DELETE` | `/Cluster/:id` | Path: `id` | `void` | Удаление кластера |
| 84 | `getSubjects` | `GET` | `/Cluster/:clusterId/subjects` | Path: `clusterId` | `{ data: ClusterSubjectMenuItem[] }` | Список предметов в меню кластера |
| 85 | `addSubject` | `POST` | `/Cluster/:clusterId/subjects` | Path: `clusterId`; JSON: `{ subjectId } \| { subjectName }` | `void` | Добавление предмета в кластер (`AddSubjectModal`) |
| 86 | `removeSubject` | `DELETE` | `/Cluster/:clusterId/subjects/:subjectId` | Path: `clusterId`, `subjectId` | `void` | Удаление предмета из кластера |

### 6.12. `app/api/contract.ts` (`contractApi` — 6 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 87 | `getByMentorId` | `GET` | `/PayrollContract/mentor/:mentorId` | Path: `mentorId`; Query: `{ onDate }?` | `PayrollContractResponse` | Активный зарплатный договор ментора (`/mentors/:id`) |
| 88 | `getByEmployeeId` | `GET` | `/PayrollContract/employee/:employeeId` | Path: `employeeId`; Query: `{ onDate }?` | `PayrollContractResponse` | Активный зарплатный договор сотрудника (`/employees/:id`) |
| 89 | `getHistory` | `GET` | `/PayrollContract/:role/:id/history` | Path: `role` (`'mentor' \| 'employee'`), `id` | `PayrollContractListResponse` | История всех версий договора (`ContractVersionsModal`) |
| 90 | `create` | `POST` | `/PayrollContract` | JSON: `CreateContractRequest` | `PayrollContractResponse` | Создание новой версии договора (`ContractFormModal`) |
| 91 | `update` | `PUT` | `/PayrollContract/:id` | Path: `id`; JSON: `SaveContractRequest` | `PayrollContractResponse` | Редактирование версии договора (`ContractFormModal`) |
| 92 | `remove` | `DELETE` | `/PayrollContract/:id` | Path: `id` | `void` | Удаление незаблокированной версии договора |

### 6.13. `app/api/courses.ts` (`coursesApi` — 6 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 93 | `getAll` | `GET` | `/Course/filter` | Query: `{ PageNumber, PageSize, ...filtersToParams(filters) }` | `CoursesResponse` | Пагинированный список курсов (`/courses`) |
| 94 | `getById` | `GET` | `/Course/:id` | Path: `id` | `CourseDetailResponse` | Детали курса по ID (`UpdateCourseModal`) |
| 95 | `create` | `POST` | `/Course` | `FormData` (`multipart/form-data`) | `CourseDetailResponse` | Создание курса (`CreateCourseModal`) |
| 96 | `update` | `PUT` | `/Course` | Query: `{ id }`; `FormData` (`multipart/form-data`) | `CourseDetailResponse` | Обновление курса (`UpdateCourseModal`) |
| 97 | `getSimple` | `GET` | `/Course/simple` | Query: `{ pageSize: 200, centerId? }` | `CourseSimpleResponse` | Компактный список до 200 курсов `{ id, courseName }[]` |
| 98 | `delete` | `DELETE` | `/Course/:id` | Path: `id` | `void` | Удаление курса |

### 6.14. `app/api/dashboard.ts` (`dashboardApi` — 7 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 99 | `getChartData` | `GET` | `/Transaction/chart-data` | Query: `{ startDate?, endDate?, centerId? }` | `ChartDataResponse` | Точки графика доходов и расходов по дням (`/dashboard/finance`) |
| 100 | `getCourseIncomeStats` | `GET` | `/Course/income-stats` | Query: `{ year?, month?, centerId? }` | `CourseIncomeStatsResponse` | Ожидаемый/фактический доход, ФОТ менторов и чистая прибыль по курсам/кластерам (`/dashboard/finance`) |
| 101 | `getPaymentDebtStatus` | `GET` | `/Dashboard/payment-debt-status` | Query: `{ year, month, centerId? }` | `PaymentDebtStatusResponse` | Сводка оплативших и должников за месяц (`/dashboard/payments`) |
| 102 | `getDailyGroupAttendance` | `GET` | `/Dashboard/daily-group-attendance` | Query: `{ date, courseId?, pageNumber, pageSize, centerId? }` | `DailyGroupAttendanceResponse` | Сводка посещаемости и список отсутствующих по группам за день (`/dashboard/journal`) |
| 103 | `getDailyLessonPlans` | `GET` | `/Dashboard/today-lessons` | Query: `{ Date, PageNumber, PageSize, centerId? }` | `LessonPlanResponse` | Контроль заполнения тем и ДЗ за день (`/dashboard/lesson-plans`) |
| 104 | `getScheduleTimeline` | `GET` | `/Schedule/timeline` | Query: `{ day, month, year, centerId? }` | `ScheduleTimelineResponse` | Таймлайн расписания по аудиториям, свободные окна и конфликты (`/dashboard/schedule`) |
| 105 | `getDebts` | `GET` | `/Dashboard/debts` | Query: `{ year, month, pageNumber, pageSize, centerId? }` | `DebtsResponse` | Пагинированный список должников за месяц (`/dashboard/payments`) |

### 6.15. `app/api/demoData.ts` (`demoDataApi` — 2 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 106 | `getStatus` | `GET` | `/DemoData/status` | — (`SILENT_URLS`) | `DemoGenerationStatus` | Статус генератора демо-филиала (`/centers/demo`) |
| 107 | `generate` | `POST` | `/DemoData/generate` | — (`SILENT_URLS`) | `DemoGenerationStatus` | Запуск генерации 4-месячного демо-филиала (`/centers/demo`) |

### 6.16. `app/api/employee.ts` (`employeeApi` — 5 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 108 | `getAll` | `GET` | `/employees` | Query: `{ pageNumber, pageSize, ...filtersToParams(filters) }` | `EmployeesResponse` | Пагинированный список сотрудников (`/employees`) |
| 109 | `getById` | `GET` | `/employees/:id` | Path: `id` | `EmployeeDetailResponse` | Детали сотрудника по ID (`/employees/:id`, `/employees/:id/edit`) |
| 110 | `create` | `POST` | `/employees` | `FormData` (`multipart/form-data`) | `EmployeeDetailResponse` | Создание сотрудника (`/employees/create`) |
| 111 | `update` | `PUT` | `/employees` | `FormData` (`multipart/form-data`) | `EmployeeDetailResponse` | Обновление сотрудника (`/employees/:id/edit`) |
| 112 | `delete` | `DELETE` | `/employees/:id` | Path: `id` | `void` | Удаление сотрудника |

### 6.17. `app/api/export.ts` (`exportApi` — 12 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 113 | `students` | `POST` | `/Export/students` | JSON: `{ filter, columns }`, `responseType: 'blob'` | `ExportFile` (`.xlsx`) | Выгрузка таблицы студентов |
| 114 | `employees` | `POST` | `/Export/employees` | JSON: `{ filter, columns }`, `responseType: 'blob'` | `ExportFile` (`.xlsx`) | Выгрузка таблицы сотрудников |
| 115 | `mentors` | `POST` | `/Export/mentors` | JSON: `{ filter, columns }`, `responseType: 'blob'` | `ExportFile` (`.xlsx`) | Выгрузка таблицы менторов |
| 116 | `candidates` | `POST` | `/Export/candidates` | JSON: `{ filter, columns }`, `responseType: 'blob'` | `ExportFile` (`.xlsx`) | Выгрузка таблицы кандидатов |
| 117 | `payroll` | `POST` | `/Export/payroll` | JSON: `{ filter, columns }`, `responseType: 'blob'` | `ExportFile` (`.xlsx`) | Выгрузка зарплатной ведомости |
| 118 | `debts` | `POST` | `/Export/debts` | JSON: `{ filter, columns }`, `responseType: 'blob'` | `ExportFile` (`.xlsx`) | Выгрузка должников дашборда |
| 119 | `cashFlow` | `POST` | `/Export/cash-flow` | JSON: `{ filter, columns }`, `responseType: 'blob'` | `ExportFile` (`.xlsx`) | Выгрузка приходов/расходов |
| 120 | `financeDynamics` | `POST` | `/Export/finance-dynamics` | JSON: `{ filter, columns }`, `responseType: 'blob'` | `ExportFile` (`.xlsx`) | Выгрузка финансовой динамики |
| 121 | `paymentStatus` | `POST` | `/Export/payment-status` | JSON: `{ filter, columns }`, `responseType: 'blob'` | `ExportFile` (`.xlsx`) | Выгрузка статусов оплат |
| 122 | `attendance` | `POST` | `/Export/attendance` | JSON: `{ filter, columns }`, `responseType: 'blob'` | `ExportFile` (`.xlsx`) | Выгрузка посещаемости |
| 123 | `cashControl` | `POST` | `/Export/cash-control/:tab` | Path: `tab`; JSON: `{ filter, columns }`, `responseType: 'blob'` | `ExportFile` (`.xlsx`) | Выгрузка вкладок контроля кассы (`operations`, `corrections`, `sms-problems`, `expenses`, `charge-anomalies`, `attending-not-paying`, `complaints`) |
| 124 | `getLogs` | `GET` | `/Export/logs` | Query: `ExportLogQuery` | `PaginatedListResponse<ExportLog>` | Журнал выгрузок Excel (`/settings/export-logs`) |

### 6.18. `app/api/groupActivation.ts` (`groupActivationApi` — 4 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 125 | `activate` | `POST` | `/GroupActivation/activate/:groupId` | Path: `groupId` | `ApiResponse<string>` | Точечная активация группы или подгруппы |
| 126 | `extend` | `POST` | `/GroupActivation/extend/:groupId?months=:months` | Path: `groupId`; Query: `months` | `ApiResponse<string>` | Продление активной группы на `months` месяцев (`ExtendGroupModal`) |
| 127 | `complete` | `POST` | `/GroupActivation/complete/:groupId` | Path: `groupId` | `ApiResponse<string>` | Завершение группы |
| 128 | `reactivate` | `POST` | `/GroupActivation/reactivate/:groupId` | Path: `groupId` | `ApiResponse<string>` | Реактивация завершённой/неактивной группы |

### 6.19. `app/api/groups.ts` (`groupsApi` — 6 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 129 | `getAll` | `GET` | `/Group/paginated` | Query: `{ pageNumber, pageSize, ...filtersToParams(filters) }` | `GroupsResponse` | Пагинированный список групп (`/groups`) |
| 130 | `getById` | `GET` | `/Group/:id` | Path: `id` | `{ data: Group }` | Детали группы по ID (`/groups/:id`, `/groups/:id/edit`, `/groups/:id/journal`) |
| 131 | `create` | `POST` | `/Group` | `FormData` (`multipart/form-data`) | `{ data: Group }` | Создание группы (`/groups/create`) |
| 132 | `update` | `PUT` | `/Group/:id` | Path: `id`; `FormData` (`multipart/form-data`) | `{ data: Group }` | Обновление группы (`/groups/:id/edit`) |
| 133 | `activate` | `POST` | `/GroupActivation/activate/:id` | Path: `id` | `void` | Активация группы |
| 134 | `delete` | `DELETE` | `/Group/:id` | Path: `id` | `void` | Удаление группы |

### 6.20. `app/api/journal.ts` (`journalApi` — 12 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 135 | `getByGroupId` | `GET` | `/Journal/:groupId/month` | Path: `groupId`; Query: `{ year, month }` | `{ data: Journal }` | Месячная сетка журнала (`MonthlyJournal`) |
| 136 | `getMonths` | `GET` | `/Journal/:groupId/months` | Path: `groupId` | `{ data: MonthInfo[] }` | Список доступных месяцев журнала группы |
| 137 | `getLesson` | `GET` | `/Journal/:groupId/lesson` | Path: `groupId`; Query: `{ lessonId }?` | `DailyLessonJournal` | Дневной журнал одного урока (`DailyJournal`) |
| 138 | `getLessons` | `GET` | `/Journal/:groupId/lessons` | Path: `groupId`; Query: `{ year, month }` | `JournalLesson[]` | Список уроков за месяц для навигации |
| 139 | `patchLessonBatch` | `PATCH` | `/Journal/lesson/:lessonId/batch` | Path: `lessonId`; JSON: `BatchPatchLessonDto` | `void` | Пакетное сохранение темы/ДЗ и всех ячеек урока |
| 140 | `patchEntry` | `PATCH` | `/Journal/entry/:entryId` | Path: `entryId`; JSON: `PatchEntryDto` (`grade?`, `bonusPoints?`, `attendanceStatus?`, `comment?`, `commentCategory?`) | `void` | Обновление одной ячейки студента |
| 141 | `patchLesson` | `PATCH` | `/Journal/lesson/:lessonId` | Path: `lessonId`; JSON: `PatchLessonDto` (`topic?`, `homework?`, `lessonType?`, `mentorId?`, `confirmMentorConflict?`) | `void` | Обновление темы/ДЗ или замена преподавателя урока |
| 142 | `createLesson` | `POST` | `/Journal/:groupId/lesson` | Path: `groupId`; JSON: `CreateLessonDto` (`date`, `startTime?`, `endTime?`, `topic?`, `mentorId?`, `confirmMentorConflict?`, `reason?`) | `void` | Добавление внепланового урока (`AddLessonModal`) |
| 143 | `cancelLesson` | `DELETE` | `/Journal/lesson/:lessonId` | Path: `lessonId`; Query: `{ reason }?` | `void` | Отмена/удаление урока (`CancelLessonButton`) |
| 144 | `setLessonHeld` | `PUT` | `/Journal/lesson/:lessonId/held` | Path: `lessonId`; JSON: `{ isHeld: boolean }` | `void` | Подтверждение/снятие отметки «урок проведён» (`LessonHeldButton`) |
| 145 | `setLessonsHeld` | `PUT` | `/Journal/lessons/held` | JSON: `{ lessonIds: number[], isHeld: boolean }` | `void` | Массовая отметка до 200 уроков проведёнными (`BulkHeldPopover`) |
| 146 | `getMonthlyStudentPoints` | `GET` | `/Journal/:groupId/monthly-student-points` | Path: `groupId`; Query: `{ year, month }` | `StudentMonthlyPoints[]` | Рейтинг баллов студентов за месяц (`Leaderboard` в `/groups/:id`) |

### 6.21. `app/api/mentorNotifications.ts` (`mentorNotificationsApi` — 4 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 147 | `getAll` | `GET` | `/MyNotifications` | Query: `{ unreadOnly?, pageNumber, pageSize }` | `NotificationsResponse<MentorNotification>` | Уведомления ментора о переводах учеников (`/notifications`, `NotificationBell`) |
| 148 | `getUnreadCount` | `GET` | `/MyNotifications/unread-count` | — | `UnreadCountResponse` | Количество непрочитанных уведомлений ментора |
| 149 | `markRead` | `POST` | `/MyNotifications/:id/read` | Path: `id` | `void` | Отметить уведомление ментора прочитанным |
| 150 | `markAllRead` | `POST` | `/MyNotifications/read-all` | — | `void` | Отметить все уведомления ментора прочитанными |

### 6.22. `app/api/mentors.ts` (`mentorsApi` — 6 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 151 | `getAll` | `GET` | `/Mentor/paginated` | Query: `{ pageNumber, pageSize, ...filtersToParams(filters) }` | `MentorsResponse` | Пагинированный список менторов (`/mentors`, селекты) |
| 152 | `getDashboard` | `GET` | `/Mentor/dashboard` | Query: `{ mentorId }?` | `ApiResponse<MentorDashboard>` | Полный дашборд ментора: статистика, группы, уроки, зарплата, расписание, активности (`/mentors/:id` и `/profile`) |
| 153 | `getById` | `GET` | `/Mentor/:id` | Path: `id` | `MentorDetailResponse` | Детали ментора по ID (`/mentors/:id`, `/mentors/:id/edit`) |
| 154 | `create` | `POST` | `/Mentor` | `FormData` (`multipart/form-data`) | `MentorDetailResponse` | Создание ментора (`/mentors/create`) |
| 155 | `update` | `PUT` | `/Mentor` | Query: `{ id }`; `FormData` (`multipart/form-data`) | `MentorDetailResponse` | Обновление ментора (`/mentors/:id/edit`) |
| 156 | `delete` | `DELETE` | `/Mentor` | Query: `{ id }` | `void` | Удаление ментора |

### 6.23. `app/api/myPayroll.ts` (`myPayrollApi` — 2 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 157 | `getRecords` | `GET` | `/MyPayroll/records` | Query: `{ year? }` | `MyPayrollRecord[]` | Список утверждённых и выплаченных ведомостей ментора (`/my-salary`, `/profile`) |
| 158 | `getRecord` | `GET` | `/MyPayroll/records/:id` | Path: `id` | `MyPayrollRecord` | Детальный расчётный листок ментора (`/my-salary/:id`) |

### 6.24. `app/api/onlineReceipt.ts` (`onlineReceiptApi` — 2 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 159 | `get` | `GET` | `/OnlineReceipt/:code` | `[publicApiClient]` Path: `code` | `OnlineReceiptResponse` | Публичный просмотр электронного чека (`/r/:code`) |
| 160 | `complain` | `POST` | `/OnlineReceipt/:code/complaints` | `[publicApiClient]` Path: `code`; JSON: `{ text, contactPhone? }` | `void` | Отправка жалобы клиента по электронному чеку (`/r/:code`) |

### 6.25. `app/api/receipt.ts` (`receiptApi` — 9 функций + `RECEIPT_INSTALLER_URL`)
- **Константа:** `RECEIPT_INSTALLER_URL = "${import.meta.env.VITE_API_URL ?? ''}/api/ReceiptAgent/installer"` (прямая ссылка на скачивание Windows-агента печати).

| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 161 | `getSetting` | `GET` | `/Center/receipt-settings` | Query: `{ centerId? }` | `ReceiptSettingResponse` | Получение настроек шаблона термочека (`/settings/printers`) |
| 162 | `updateSetting` | `PUT` | `/Center/receipt-settings` | Query: `{ centerId? }`; JSON: `UpdateReceiptSettingRequest` | `ReceiptSettingResponse` | Сохранение настроек шаблона термочека (58/80 мм, реквизиты, поля) |
| 163 | `getPreview` | `POST` | `/Center/receipt-settings/preview` | Query: `{ centerId? }`; JSON: `UpdateReceiptSettingRequest`, `responseType: 'blob'` | `Blob` (PNG) | Рендер живого PNG-превью чека с несохранёнными настройками |
| 164 | `getAgents` | `GET` | `/Center/receipt-agents` | Query: `{ centerId? }` | `ReceiptAgentsResponse` | Список привязанных агентов печати «Nizom Печать» |
| 165 | `createPairingCode` | `POST` | `/Center/receipt-agents/pairing-code` | Query: `{ centerId? }`; Body: `null` | `PairingCodeResponse` | Генерация кода привязки нового агента печати (`AddPrinterModal`) |
| 166 | `renameAgent` | `PUT` | `/Center/receipt-agents/:agentId` | Path: `agentId`; Query: `{ centerId? }`; JSON: `{ name }` | `ReceiptAgent` | Переименование агента печати (`RenameAgentModal`) |
| 167 | `deleteAgent` | `DELETE` | `/Center/receipt-agents/:agentId` | Path: `agentId`; Query: `{ centerId? }` | `void` | Отвязка/удаление агента печати |
| 168 | `testPrint` | `POST` | `/Center/receipt-agents/:agentId/test-print` | Path: `agentId`; Query: `{ centerId? }`; Body: `null` | `PrintedReceiptResponse` | Отправка тестового чека на агент печати |
| 169 | `getInstallerInfo` | `GET` | `/ReceiptAgent/installer/info` | — (`SILENT_URLS`) | `ReceiptInstallerInfoResponse` | Информация о версии и размере инсталлятора агента печати |

### 6.26. `app/api/receiptComplaints.ts` (`receiptComplaintsApi` — 2 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 170 | `getAll` | `GET` | `/ReceiptComplaints` | Query: `{ centerId?, status?, pageNumber, pageSize }` | `ReceiptComplaintsResponse` | Список жалоб по онлайн-чекам (`/cash-control`, вкладка `complaints`) |
| 171 | `resolve` | `POST` | `/ReceiptComplaints/:id/resolve` | Path: `id`; JSON: `{ note }` | `ReceiptComplaintResponse` | Разрешение жалобы клиента с комментарием (`ResolveComplaintModal`) |

### 6.27. `app/api/salary.ts` (`salaryApi` — 17 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 172 | `getPayrollRecord` | `GET` | `/Payroll/records/paginated` | Query: `SalaryParams` (`mentorId?`, `employeeUserId?`, `search?`, `status?`, `month?`, `year?`, `pageNumber`, `pageSize`) | `SalaryResponse` | Пагинированная ведомость зарплаты со сводной статистикой (`/finance/salary`) |
| 173 | `calculate` | `POST` | `/Payroll/calculate` | JSON: `{ mentorId?, employeeUserId?, month, year, centerId? }` | `SalaryRecord` | Расчёт/пересчёт зарплаты одного ментора или сотрудника |
| 174 | `calculateAll` | `POST` | `/Payroll/calculate-all` | Query: `{ month, year, centerId? }`; Body: `null` | `SalaryRecord[]` | Массовый расчёт зарплаты по всему филиалу за месяц |
| 175 | `upsertAdjustment` | `POST` | `/Payroll/adjustments` | JSON: `UpsertPayrollAdjustmentRequest` (`type`, `amount`, `reason`, + цель) | `SalaryRecord` | Добавление премии (`0`), штрафа (`1`) или аванса (`2`) |
| 176 | `updateAdjustment` | `PUT` | `/Payroll/adjustments/:id` | Path: `id`; JSON: `{ amount, reason, title? }` | `SalaryRecord` | Редактирование корректировки или ручной строки |
| 177 | `correctLine` | `POST` | `/Payroll/line-corrections` | JSON: `{ payrollRecordId, lineKey, amount, reason }` | `SalaryRecord` | Переопределение расчётной строки договора (`LineCorrectionModal`) |
| 178 | `addManualLine` | `POST` | `/Payroll/manual-lines` | JSON: `ManualLineRequest` (`title`, `amount`, `reason`, + цель) | `SalaryRecord` | Добавление произвольной ручной строки начисления/удержания |
| 179 | `getManualLineTitles` | `GET` | `/Payroll/manual-line-titles` | Query: `{ search? }` | `string[]` | Автодополнение топ-10 частых названий ручных строк |
| 180 | `deleteAdjustment` | `DELETE` | `/Payroll/adjustments/:id` | Path: `id`; JSON в `config.data`: `{ reason }` | `SalaryRecord` | Удаление корректировки/ручной строки с обязательной причиной |
| 181 | `carryDebt` | `POST` | `/Payroll/:id/carry-debt` | Path: `id`; JSON: `{ reason }` | `SalaryRecord` | Перенос отрицательного остатка (`DebtCarriedOut`) на следующий месяц |
| 182 | `unapprove` | `POST` | `/Payroll/:id/unapprove` | Path: `id`; JSON: `{ reason }` | `SalaryRecord` | Снятие утверждения с ведомости с указанием причины |
| 183 | `approve` | `POST` | `/Payroll/:id/approve` | Path: `id` | `SalaryRecord` | Утверждение ведомости (блокирует журнал, табель и договор за этот месяц) |
| 184 | `payment` | `POST` | `/Payroll/:id/pay` | Path: `id`; JSON: `{ id, paymentMethod, notes }`; **Header: `Idempotency-Key`** | `SalaryRecord` | Выплата утверждённой зарплаты (`SalaryPaymentModal`) |
| 185 | `getMonthClose` | `GET` | `/Payroll/month-close` | Query: `{ month, year, centerId? }` | `PayrollMonthClose` | Чек-лист готовности закрытия месяца (`/finance/salary/month-close`) |
| 186 | `approveBulk` | `POST` | `/Payroll/approve-bulk` | JSON: `{ recordIds: number[] }` | `PayrollBulkResult` | Массовое утверждение выбранных ведомостей |
| 187 | `payBulk` | `POST` | `/Payroll/pay-bulk` | JSON: `{ recordIds, paymentMethod, notes? }` | `PayrollBulkResult` | Массовая выплата выбранных ведомостей |
| 188 | `getPayrollRecordById` | `GET` | `/Payroll/records/:id` | Path: `id` | `SalaryByIdResponse` | Детальная ведомость с расчётными строками, группами и таймлайном (`SalaryDetailModal`) |

### 6.28. `app/api/sms.ts` (`smsApi` — 14 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 189 | `getLogs` | `GET` | `/sms/logs` | Query: `SmsLogsParams` | `SmsLogListResponse` | Пагинированный лог SMS (`SmsLogTab`, `StudentSmsHistory`) |
| 190 | `getLog` | `GET` | `/sms/logs/:id` | Path: `id` | `SmsLogDetailsResponse` | Детали одного SMS, таймлайн и списания баланса (`SmsLogDetailsSheet`) |
| 191 | `refreshDelivery` | `POST` | `/sms/logs/:id/refresh-delivery` | Path: `id` | `SmsLogDetailsResponse` | Принудительный опрос SMS-провайдера о статусе доставки (`SuperAdmin`) |
| 192 | `getSummary` | `GET` | `/sms/summary` | Query: `{ from?, to?, centerId? }` | `SmsSummaryResponse` | Сводная статистика SMS по дням, событиям и прогноз на 30 дней (`SmsSummaryTab`) |
| 193 | `getCentersSummary` | `GET` | `/sms/summary/centers` | Query: `{ from?, to?, pageNumber?, pageSize? }` | `SmsCentersSummaryResponse` | Сводка расхода и баланса SMS в разрезе центров (`/sms-logs`, `SuperAdmin`) |
| 194 | `getCampaigns` | `GET` | `/sms/campaigns` | Query: `SmsCampaignsParams` | `SmsCampaignsResponse` | Список массовых SMS-кампаний (`SmsCampaignsTab`) |
| 195 | `getCampaign` | `GET` | `/sms/campaigns/:id` | Path: `id` | `SmsCampaignResponse` | Детали одной SMS-кампании |
| 196 | `previewCampaign` | `POST` | `/sms/campaigns/preview` | JSON: `SmsCampaignPreviewRequest` | `SmsCampaignPreviewResponse` | Предпросмотр рассылки: охват, сегменты, стоимость, ошибки, 20 примеров (`SmsCampaignComposer`) |
| 197 | `createCampaign` | `POST` | `/sms/campaigns` | JSON: `SmsCampaignCreateRequest` (включая `idempotencyKey`) | `SmsCampaignResponse` | Создание и постановка в очередь/расписание массовой SMS-кампании |
| 198 | `cancelCampaign` | `POST` | `/sms/campaigns/:id/cancel` | Path: `id` | `SmsCampaignResponse` | Отмена запланированной/отправляемой кампании с возвратом баланса |
| 199 | `getCampaignSettings` | `GET` | `/sms/campaign-settings` | Query: `{ centerId? }` | `SmsCampaignSettingsResponse` | Лимиты SMS-рассылок центра (дневной лимит, макс. частей, тихие часы) |
| 200 | `updateCampaignSettings` | `PUT` | `/sms/campaign-settings` | JSON: `{ dailySmsLimit, maxPartsPerMessage, quietHoursStart, quietHoursEnd }` | `SmsCampaignSettingsResponse` | Обновление лимитов SMS-рассылок центра |
| 201 | `getBalanceTransactions` | `GET` | `/sms/balance/transactions` | Query: `SmsBalanceTransactionsParams` | `SmsBalanceTransactionsResponse` | История движений баланса SMS (`SmsBalanceTab`) |
| 202 | `getProviderBalance` | `GET` | `/sms/provider-balance` | — | `SmsProviderBalanceResponse` | Баланс провайдера OsonSMS и суммарный баланс центров (`/sms-logs`, `SuperAdmin`) |

### 6.29. `app/api/smsTemplates.ts` (`smsTemplatesApi` — 6 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 203 | `getEvents` | `GET` | `/sms-templates/events` | — | `ApiResponse<SmsEventCatalogItem[]>` | Каталог событий авто-SMS и доступных плейсхолдеров (`/settings/sms-templates`) |
| 204 | `getAll` | `GET` | `/sms-templates` | Query: `{ centerId? }` | `ApiResponse<SmsTemplate[]>` | Список всех шаблонов авто-SMS и их статусов |
| 205 | `update` | `PUT` | `/sms-templates/:eventType` | Path: `eventType`; Query: `{ centerId? }`; JSON: `{ body }` | `ApiResponse<null>` | Сохранение текста шаблона авто-SMS |
| 206 | `reset` | `DELETE` | `/sms-templates/:eventType` | Path: `eventType`; Query: `{ centerId? }` | `ApiResponse<null>` | Сброс шаблона авто-SMS к тексту по умолчанию |
| 207 | `toggle` | `PATCH` | `/sms-templates/:eventType/toggle` | Path: `eventType`; Query: `{ centerId?, enabled }`; Body: `null` | `ApiResponse<null>` | Включение/выключение шаблона авто-SMS |
| 208 | `test` | `POST` | `/sms-templates/:eventType/test` | Path: `eventType`; Query: `{ centerId?, phoneNumber }`; Body: `null` | `ApiResponse<null>` | Отправка тестового SMS по шаблону (`SmsTestModal`) |

### 6.30. `app/api/studentAccounts.ts` (`studentAccountsApi` — 7 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 209 | `getLogs` | `GET` | `/StudentAccounts/student/:studentId/logs` | Path: `studentId`; Query: `{ studentId, pageNumber, pageSize }` | `StudentAccountLogsResponse` | История транзакций кошелька студента (`StudentTransactions`) |
| 210 | `getAccount` | `GET` | `/StudentAccounts/student/:studentId` | Path: `studentId` | `StudentAccountResponse` | Код счёта, баланс и статус кошелька студента (`StudentWalletCard`) |
| 211 | `print` | `POST` | `/StudentAccounts/logs/:logId/print` | Path: `logId` | `PrintedReceiptResponse` | Постановка чека операции кошелька в очередь печати (`useReceiptPrint`) |
| 212 | `getPrintStatus` | `GET` | `/StudentAccounts/logs/:logId/print-status` | Path: `logId` | `PrintedReceiptResponse` | Опрос статуса печати чека (`Queued`, `Processing`, `Printed`, `Failed`) |
| 213 | `topUp` | `POST` | `/StudentAccounts/topup` | JSON: `{ accountCode, amount, method, notes? }`; **Header: `Idempotency-Key`** | `StudentAccountResponse` | Пополнение кошелька студента (`StudentAccountTopUpModal`) |
| 214 | `withdraw` | `POST` | `/StudentAccounts/withdraw` | JSON: `{ accountCode, amount, method, reason }`; **Header: `Idempotency-Key`** | `StudentAccountResponse` | Возврат средств с кошелька студента (`StudentAccountWithdrawModal`) |
| 215 | `reverse` | `POST` | `/StudentAccounts/antigravity` | JSON: `{ originalTransactionId, managerReason }`; **Header: `Idempotency-Key`** | `void` | Сторно (отмена) операции кошелька (`ReverseTransactionModal`) |

### 6.31. `app/api/studentGroup.ts` (`studentGroupApi` — 9 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 216 | `getByGroupId` | `GET` | `/StudentGroup/group/:groupId` | Path: `groupId`; Query: `{ pageNumber, pageSize }?` | `StudentGroupResponse` | Список активных студентов группы (`/groups/:id`) |
| 217 | `getByStudentId` | `GET` | `/StudentGroup/student/:studentId` | Path: `studentId` | `StudentGroupResponse` | Список групп, в которых состоит студент |
| 218 | `addStudents` | `POST` | `/StudentGroup/group/:groupId/students` | Path: `groupId`; JSON: `number[]` (`studentIds`) | `void` | Зачисление студентов в группу (`AddStudentsModal`) |
| 219 | `removeStudent` | `DELETE` | `/StudentGroup/student/:studentId/group/:groupId` | Path: `studentId`, `groupId` | `void` | Полное удаление студента из группы |
| 220 | `leftStudentFromGroup` | `PUT` | `StudentGroup/left-student-from-group/:studentId/:groupId?leftReason=:leftReason` | Path: `studentId`, `groupId`; Query: `leftReason` | `void` | Перевод студента в список выбывших с причиной (`RemoveStudentModal`) |
| 221 | `getLeftedStudents` | `GET` | `/StudentGroup/group/:groupId/left-students` | Path: `groupId`; Query: `{ pageNumber, pageSize }?` | `LeftStudentsResponse` | Список выбывших студентов группы (`/groups/:id`) |
| 222 | `reverseLeftedStudentFromGroup` | `PUT` | `StudentGroup/reverse-left-student-from-group/:studentId/:groupId` | Path: `studentId`, `groupId` | `void` | Восстановление выбывшего студента обратно в группу |
| 223 | `setDiscount` | `POST` | `/Discounts` | JSON: `{ studentId, groupId, discountAmount }` (`retryOnConcurrentUpdate: true`) | `void` | Назначение/изменение скидки студенту в группе (`SetDiscountModal`) |
| 224 | `transferStudent` | `PUT` | `/StudentGroup/transfer-student-group/bulk/:sourceGroupId/:targetGroupId` | Path: `sourceGroupId`, `targetGroupId`; JSON: `number[]` (`studentIds`) | `TransferStudentResponse` | Массовый перевод студентов между группами (`TransferStudentsModal`) |

### 6.32. `app/api/studentJournal.ts` (`studentJournalApi` — 1 функция)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 225 | `getStudentComments` | `GET` | `/Journal/student/:studentId/comments` | Path: `studentId`; Query: `{ groupId?, category?, pageNumber?, pageSize? }` | `StudentJournalCommentsResponse` | Пагинированный список комментариев преподавателей по студенту (`StudentComments`) |

### 6.33. `app/api/students.ts` (`studentsApi` — 9 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 226 | `getAll` | `GET` | `/Student/filter` | Query: `{ pageNumber, pageSize, ...filtersToParams(filters) }` | `StudentsResponse` | Пагинированный список студентов с фильтрами и балансами (`/students`) |
| 227 | `getById` | `GET` | `/Student/:id` | Path: `id` | `StudentDetailResponse` | Профиль студента по ID (`/students/:id`, `/students/:id/edit`) |
| 228 | `create` | `POST` | `/Student` | `FormData` (`multipart/form-data`) | `StudentDetailResponse` | Создание студента (`/students/create`) |
| 229 | `update` | `PUT` | `/Student/:id` | Path: `id`; `FormData` (`multipart/form-data`) | `StudentDetailResponse` | Обновление студента (`/students/:id/edit`) |
| 230 | `delete` | `DELETE` | `/Student/:id` | Path: `id` | `void` | Удаление студента |
| 231 | `getGroupsOverview` | `GET` | `/Student/:studentId/groups-overview` | Path: `studentId`; Query: `{ status?: 'current' \| 'past', pageNumber?, pageSize? }` | `StudentGroupsOverviewResponse` | Обзор групп и кластерных потоков студента (`StudentGroups`) |
| 232 | `getPaymentSummary` | `GET` | `/Student/:studentId/payment-summary` | Path: `studentId`; Query: `{ year?, month? }` | `StudentPaymentSummaryResponse` | Помесячная сводка оплат и долгов студента (`StudentPaymentSummaryPanel`) |
| 233 | `getUpcomingLessons` | `GET` | `/Student/:studentId/upcoming-lessons` | Path: `studentId`; Query: `{ limit = 5 }` | `StudentUpcomingLessonsResponse` | Ближайшие запланированные уроки студента (`StudentUpcomingLessons`) |
| 234 | `getStudySummary` | `GET` | `/Student/:studentId/summary` | Path: `studentId` | `StudentStudySummaryResponse` | Сводные KPI учёбы студента: % посещаемости, средний балл, кол-во групп (`StudentKpiRow`) |

### 6.34. `app/api/subjects.ts` (`subjectsApi` — 4 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 235 | `getAll` | `GET` | `/Subject` | — | `{ data: Subject[] }` | Список всех предметов филиала (`/settings/subjects`, селекты) |
| 236 | `create` | `POST` | `/Subject` | JSON: `{ name }` | `{ data: Subject }` | Создание предмета (`SubjectFormModal`) |
| 237 | `update` | `PUT` | `/Subject/:id` | Path: `id`; JSON: `{ name }` | `{ data: Subject }` | Переименование предмета (`SubjectFormModal`) |
| 238 | `delete` | `DELETE` | `/Subject/:id` | Path: `id` | `void` | Удаление предмета |

### 6.35. `app/api/subscription.ts` (`subscriptionApi` — 1 функция)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 239 | `getStatus` | `GET` | `/subscription/status` | — | `SubscriptionStatus` | Статус подписки текущего филиала (`Active`/`Grace`/`ReadOnly`), ёмкость и баланс SMS (`useSubscriptionStatus` для `Admin`/`Manager`) |

### 6.36. `app/api/timesheet.ts` (`timesheetApi` — 7 функций)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 240 | `getMonth` | `GET` | `/Timesheet` | Query: `{ year, month, centerId? }` | `Timesheet` | Месячная сетка табеля сотрудников и менторов (`/timesheet`) |
| 241 | `markDays` | `PUT` | `/Timesheet/days` | JSON: `{ employeeUserId, dates, status, reason?, hours?, comment? }` | `void` | Отметка 1–62 дней сотрудника (`Worked = 0`, `Absent = 1`, `null` — по графику) |
| 242 | `setSchedule` | `PUT` | `/Timesheet/schedule/:employeeUserId` | Path: `employeeUserId`; JSON: `{ workDays, hoursPerDay, effectiveFrom }` | `void` | Установка версионированного рабочего графика сотрудника (`EmployeeScheduleModal`) |
| 243 | `addHoliday` | `POST` | `/Timesheet/holidays` | JSON: `{ date, name, centerId? }` | `TimesheetHoliday` | Добавление праздничного нерабочего дня филиала |
| 244 | `deleteHoliday` | `DELETE` | `/Timesheet/holidays/:id` | Path: `id` | `void` | Удаление праздничного дня филиала |
| 245 | `confirm` | `POST` | `/Timesheet/confirm` | Query: `{ year, month, centerId? }`; Body: `null` | `void` | Подтверждение/фиксация табеля за месяц |
| 246 | `unconfirm` | `DELETE` | `/Timesheet/confirm` | Query: `{ year, month, centerId? }` | `void` | Снятие отметки подтверждения табеля за месяц |

### 6.37. `app/api/transaction.ts` (`transactionApi` — 2 функции)
| № | Функция | Метод | Endpoint | Параметры / Тело запроса | Тип ответа | Назначение |
|---:|---|---|---|---|---|---|
| 247 | `getReport` | `GET` | `/Transaction/report` | Query: `{ from?, to?, type: 1 \| 2, centerId?, pageNumber, pageSize }` | `CashFlowReportResponse` | Отчёт и список приходов (`type: 1`, `/finance/income`) или расходов (`type: 2`, `/finance/expenses`) |
| 248 | `create` | `POST` | `/Transaction` | JSON: `TransactionRequest`; **Header: `Idempotency-Key`** | `TransactionResponse` | Создание ручной приходной или расходной операции кассы (`CreateTransactionModal`) |

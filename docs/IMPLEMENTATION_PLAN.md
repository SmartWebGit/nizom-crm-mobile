# Пошаговый план разработки Nizom CRM Mobile (`IMPLEMENTATION_PLAN.md`)

> **Цель плана:** Привести `nizom-crm-mobile` (Flutter 3.11+ / Riverpod / GoRouter / Dio) к **100% функциональной совместимости** с Production Web-версией `nizom-crm` по всем **6 пользовательским ролям**, **53 маршрутам**, **98 разрешениям `Action`**, **27 схемам валидации** и **248 API-запросам**.
>
> **Как читать «100%» (решение 2026-11-15):** везде в плане и в `docs/audit/FEATURE_PARITY.md` «100% соответствие вебу» означает покрытие функций, прав и API, а не копию внешнего вида. Подача на телефоне должна быть лучше веба: `DESIGN.md`, правило 7 раздела «Как работаем с референсами». Пример готового разбора: `docs/design/profile-review.md`.
>
> **Принцип построения зависимостей:**
> `Этап 1 (Инфраструктура и сеть)` → `Этап 2 (Авторизация, сессии, подписка, филиалы)` → `Этап 3 (Роутер, права, хаб навигации)` → `Этап 4 (Общие UI-компоненты и утилиты)` → `Этапы 5–9 (CRM-модули, API, бизнес-логика, формы, состояния)` → `Этапы 10–12 (Мобильная адаптация, проверка ролей, тестирование)`.

---

## Сводная структура этапов

| Этап | Название этапа | Задачи | Приоритет |
|---:|---|---|---|
| **Этап 1** | Подготовка архитектуры и инфраструктуры | `TASK-01` .. `TASK-04` | `CRITICAL` |
| **Этап 2** | Авторизация, сессии и управление ролями | `TASK-05` .. `TASK-06` | `CRITICAL` |
| **Этап 3** | Настройка навигации, матрицы прав и структуры экранов | `TASK-07` .. `TASK-08` | `CRITICAL` |
| **Этап 4** | Реализация общих UI-компонентов и доменных виджетов | `TASK-09` .. `TASK-10` | `CRITICAL` / `HIGH` |
| **Этап 5** | Реализация каждого CRM-модуля (все 53 маршрута) | `TASK-11` .. `TASK-32` | `CRITICAL` / `HIGH` / `MEDIUM` |
| **Этап 6** | Подключение всех необходимых API-запросов (248 функций) | `TASK-33` .. `TASK-35` | `CRITICAL` |
| **Этап 7** | Реализация сквозной бизнес-логики | `TASK-36` .. `TASK-39` | `CRITICAL` / `HIGH` |
| **Этап 8** | Реализация форм, валидаций (27 схем), фильтров, поиска и CRUD | `TASK-40` .. `TASK-42` | `HIGH` |
| **Этап 9** | Обработка ошибок, загрузки и пустых состояний | `TASK-43` .. `TASK-44` | `HIGH` |
| **Этап 10** | Адаптация интерфейса под мобильные устройства | `TASK-45` .. `TASK-46` | `HIGH` |
| **Этап 11** | Проверка прав доступа для всех 6 ролей | `TASK-47` .. `TASK-48` | `CRITICAL` |
| **Этап 12** | Тестирование и верификация 100% соответствия Web-версии | `TASK-49` .. `TASK-50` | `HIGH` |

---

## Этап 1. Подготовка архитектуры и инфраструктуры

### `TASK-01`: Модернизация HTTP-клиента `Dio`, `publicDio`, `Idempotency-Key` и конвейера ошибок
- **Название:** Приведение сетевого слоя `dio_client.dart` и обработки ошибок к полному соответствию `app/lib/client.ts` и `app/lib/http.ts`.
- **Подробное описание:**
  1. Добавить публичный клиент `publicDioProvider` (без `Authorization`, без `401`-редиректа и без глобальных тостов) для `/Account/login`, `/Account/send-otp`, `/Account/verify-otp`, `/Account/reset-password`, `/OnlineReceipt/:code`.
  2. Реализовать генератор `Idempotency-Key` (`UUIDv4`) и перехватчик автоматических повторов `retryIdempotentRequest` (до `MAX_ATTEMPTS = 3`) при сетевом обрыве, `409 IDEMPOTENCY_IN_PROGRESS` (задержка 1000 мс) и `409 CONCURRENT_UPDATE` (задержка 500 мс, также для запросов с `extra['retryOnConcurrentUpdate'] = true`).
  3. Реализовать `unwrapBlobError` для запросов с `ResponseType.bytes` (экспорт `.xlsx`, превью чека), чтобы JSON-ошибки внутри байтового ответа парсились в `ApiException`.
  4. Добавить обработку `402 Payment Required` (`code == 'SUBSCRIPTION_SUSPENDED'`) с переводом глобального `subscriptionProvider` в режим `isReadOnly = true`.
  5. Добавить пропуск глобальных тостов для `SILENT_URLS` (`/ReceiptAgent/installer/info`, `/DemoData/`) и `CONFIRMABLE_ERROR_CODES` (`MENTOR_TIME_CONFLICT`).
  6. Исправить баг в `api_exception_l10n.dart`: проверять локализованный словарь `ERROR_CODE_MESSAGES` (`PAYROLL_LOCKED`, `MENTOR_NO_CONTRACT`, `PAST_EDIT_FORBIDDEN`, `PAST_EDIT_REASON_REQUIRED` и др.) **до** возврата сырого `serverMessage` (или выводить локализованный заголовок + `serverMessage` в подзаголовке тоста).
  7. Реализовать хелпер `mapFieldErrors(ApiException)` для привязки `400` DTO-ошибок (`errors: Map<String, List<String>>`) к полям форм.
- **Конкретные страницы, компоненты и функции:** `dioProvider`, `publicDioProvider`, `IdempotencyInterceptor`, `ApiException`, `localizeApiException`, `isPastEditReasonRequired`.
- **Какие API нужны:** Сетевой фундамент для всех 248 API-запросов.
- **Затрагиваемые файлы Mobile:**
  - `lib/core/network/dio_client.dart`
  - `lib/core/network/api_exception.dart`
  - `lib/core/network/api_exception_l10n.dart`
  - `lib/core/network/idempotency.dart` (новый)
  - `lib/core/network/http_error_helpers.dart` (новый)
- **Зависимости:** Нет (базовая задача).
- **Критерии завершения:** Unit-тесты подтверждают ретраи `409`, перехват `402 SUBSCRIPTION_SUSPENDED`, проброс `MENTOR_TIME_CONFLICT` и приоритет локализации `ERROR_CODE_MESSAGES`.
- **Приоритет:** `CRITICAL`.

---

### `TASK-02`: Таймзона Душанбе (`UTC+5`), правила редактирования прошлого и утилиты дат/телефонов
- **Название:** Синхронизация работы с датами (`Asia/Dushanbe`, `UTC+5`), возрастом, правилами прошлых дат (`PastEditRules`) и маскированием телефонов.
- **Подробное описание:**
  1. В `lib/core/utils/date.dart` реализовать конвертацию любого UTC-времени в `UTC+5` (`toDushanbe(DateTime)`), функции `dushanbeToday()` (`YYYY-MM-DD`), `isBeforeDushanbeToday(value)`, `isAfterDushanbeToday(value)`, `ageFromBirthday(birthday)` и парсеры форматов `YYYY-MM-DD`, `DD-MM-YYYY`, `DD.MM.YYYY`, ISO-8601.
  2. Создать провайдер/хелпер `usePastEditRules(WidgetRef)` (`lib/core/permissions/past_edit_rules.dart`), проверяющий `AppAction.scheduleEditPast` (`SuperAdmin`, `Manager`), вычисляющий `minDateFor(currentDate)` и валидирующий обязательную причину (5–500 символов) при изменении прошлой даты.
  3. В `lib/core/utils/phone.dart` добавить `normalizePhone(String)` (очистка пробелов/скобок/дефисов + проверка `/^\+?\d{9,13}$/`) и `hidePhoneNumber(String phone, int? studentId, User currentUser)` (маскирование `+99********04` для роли `Student` при просмотре чужих номеров).
- **Конкретные страницы, компоненты и функции:** `dushanbeToday`, `isBeforeDushanbeToday`, `ageFromBirthday`, `PastEditRules`, `normalizePhone`, `hidePhoneNumber`.
- **Какие API нужны:** Используется во всех запросах с датами, фильтрами периода, журналом, подгруппами и анкетами.
- **Затрагиваемые файлы Mobile:**
  - `lib/core/utils/date.dart`
  - `lib/core/utils/phone.dart`
  - `lib/core/permissions/past_edit_rules.dart` (новый)
- **Зависимости:** Нет.
- **Критерии завершения:** Все расчёты «сегодня / в прошлом» в тестах дают одинаковый результат с Web `app/lib/date.ts` независимо от часового пояса телефона.
- **Приоритет:** `CRITICAL`.

---

### `TASK-03`: Подключение шрифта `Manrope`, пакетов работы с файлами/шерингом и сериализатора `FormData`
- **Название:** Завершение инфраструктурной комплектации проекта (шрифты, multipart `FormData`, скачивание `.xlsx` и выбор файлов).
- **Подробное описание:**
  1. Добавить файлы шрифта `Manrope` (`Regular`, `Medium`, `SemiBold`, `Bold`) в `assets/fonts/` и раскомментировать секцию `fonts:` в `pubspec.yaml`.
  2. Подключить необходимые кроссплатформенные пакеты в `pubspec.yaml`: `image_picker`, `file_picker`, `path_provider`, `share_plus`, `url_launcher`, `uuid`.
  3. Реализовать утилиту `buildMultipartFormData(Map<String, dynamic>)` в `lib/core/network/form_data_builder.dart` по образцу `app/lib/form-data.ts` (включая вложенные массивы объектов в синтаксисе ASP.NET Core `guardians[0].phoneNumber`, `subgroups[0].subjectId` и файлы `MultipartFile`).
  4. Реализовать сервис экспорта `ExportService` (`lib/core/export/export_service.dart`), который проверяет лимит `MAX_EXPORT_ROWS = 50000`, вызывает `POST /Export/*`, извлекает имя файла из заголовка `content-disposition`, сохраняет `.xlsx` во временную директорию и открывает системное диалоговое окно сохранения/отправки (`Share.shareXFiles`).
- **Конкретные страницы, компоненты и функции:** `AppTypography`, `buildMultipartFormData`, `ExportService`, `ExportRepository`.
- **Какие API нужны:** Все 11 `POST /Export/*` эндпоинтов и все `multipart/form-data` мутации (`Student`, `Mentor`, `Employee`, `Group`, `Cluster`, `ClusterGroup`, `Course`, `Center`, `User/profile-picture`).
- **Затрагиваемые файлы Mobile:**
  - `pubspec.yaml`
  - `assets/fonts/*`
  - `lib/core/network/form_data_builder.dart` (новый)
  - `lib/core/export/export_repository.dart` (новый)
  - `lib/core/export/export_service.dart` (новый)
- **Зависимости:** `TASK-01`.
- **Критерии завершения:** Приложение собирается с шрифтом `Manrope`, сериализует сложные `FormData` и выгружает `.xlsx` файлы через системный Share Sheet.
- **Приоритет:** `CRITICAL`.

---

### `TASK-04`: Расширение системы локализации (`ru`, `tg`, `en`) до полного словаря Web
- **Название:** Перенос и структурирование ключей локализации из `nizom-crm/app/locales/{ru,tg,en}/*.json` в `lib/l10n/app_{ru,tg,en}.arb`.
- **Подробное описание:**
  1. Сейчас в `.arb`-файлах Mobile всего 75 ключей (против 34 JSON-неймспейсов в Web).
  2. Перенести все ключи переводов для всех модулей, статусов, ролей, ошибок `ERROR_CODE_MESSAGES`, валидаций, названий колонок, модальных окон и пустых состояний в `app_ru.arb`, `app_tg.arb`, `app_en.arb` и сгенерировать `AppLocalizations` (`flutter gen-l10n`).
- **Конкретные страницы, компоненты и функции:** `AppLocalizations` (`lib/l10n/*`).
- **Какие API нужны:** Не требуется.
- **Затрагиваемые файлы Mobile:** `lib/l10n/app_ru.arb`, `lib/l10n/app_tg.arb`, `lib/l10n/app_en.arb`.
- **Зависимости:** Нет.
- **Критерии завершения:** `flutter gen-l10n` проходит без ошибок; все 3 языка (`ru`, `tg`, `en`) имеют 100% покрытие строк всех модулей.
- **Приоритет:** `HIGH`.

---

## Этап 2. Авторизация, сессии и управление ролями

### `TASK-05`: Полный цикл авторизации и 3-шагового восстановления пароля (`/login`, `/forgot-password`)
- **Название:** Доработка `/login` и реализация экрана `/forgot-password` (`sendOtp`, `verifyOtp`, `resetPassword`).
- **Подробное описание:**
  1. Расширить `AuthRepository` методами `sendOtp({username})`, `verifyOtp({username, otpCode})`, `resetPassword({resetToken, newPassword, confirmPassword})`, `getRoles()`, `changePassword(...)` через `publicDio` / `dio`.
  2. Расширить `UserRepository` методами `changeEmail({newEmail})` (`PUT /User/change-email`) и `updateProfilePicture(FormData)` (`PUT /User/profile-picture`).
  3. Создать экран `ForgotPasswordScreen` (`lib/features/auth/presentation/forgot_password_screen.dart`) из 3 шагов:
     - Шаг 1 (`UsernameStep`): ввод логина/телефона (`1..100` символов) → `POST /Account/send-otp`.
     - Шаг 2 (`OtpStep`): ввод 6-значного цифрового кода (`OTP_LENGTH = 6`) + таймер повторной отправки 60 секунд → `POST /Account/verify-otp` (получение `resetToken`).
     - Шаг 3 (`NewPasswordStep`): ввод нового пароля (`6..128` символов) и подтверждения → `POST /Account/reset-password` → переход на `/login`.
  4. На экране `LoginScreen` добавить кнопку «Забыли пароль?» для перехода на `/forgot-password`.
  5. При `AuthController.logout()` гарантированно сбрасывать `selectedCenterIdProvider`, `subscriptionProvider` и инвалидировать все кешированные провайдеры справочников (`courseOptionsProvider` и др.).
- **Конкретные страницы, компоненты и функции:** `/login`, `/forgot-password`, `ForgotPasswordScreen`, `AuthRepository`, `UserRepository`, `AuthController`.
- **Какие API нужны:**
  - `POST /Account/login`
  - `POST /Account/send-otp`
  - `POST /Account/verify-otp`
  - `POST /Account/reset-password`
  - `GET /User/me`
  - `GET Account/roles`
  - `PUT /Account/change-password`
  - `PUT /User/change-email`
  - `PUT /User/profile-picture`
- **Затрагиваемые файлы Mobile:**
  - `lib/features/auth/data/auth_repository.dart`
  - `lib/features/auth/data/user_repository.dart`
  - `lib/features/auth/application/auth_controller.dart`
  - `lib/features/auth/presentation/login_screen.dart`
  - `lib/features/auth/presentation/forgot_password_screen.dart` (новый)
- **Зависимости:** `TASK-01`, `TASK-04`.
- **Критерии завершения:** Пользователь может войти, восстановить пароль по SMS OTP за 3 шага, а при выходе из аккаунта все кеши предыдущего пользователя и выбранного центра очищаются.
- **Приоритет:** `CRITICAL`.

---

### `TASK-06`: Управление сессией филиала (`CenterSwitcher` для `SuperAdmin`) и статус подписки (`isReadOnly`)
- **Название:** Реализация глобального контекста филиала `effectiveCenterId` и режима «Только чтение» при приостановке подписки.
- **Подробное описание:**
  1. Создать `SubscriptionRepository` (`GET /subscription/status`) и `subscriptionControllerProvider` (`lib/core/subscription/subscription_controller.dart`), который:
     - Для `Admin` и `Manager` опрашивает `GET /subscription/status` при старте сессии и каждые 60 секунд.
     - Объединяет ответ с `forcedSuspension` (при перехвате `402 SUBSCRIPTION_SUSPENDED` в `dio_client.dart`).
     - Предоставляет флаг `isReadOnlyProvider` и данные для бейджа/баннера `SubscriptionStatusPill`.
  2. Доработать `selectedCenterIdProvider` (`lib/core/storage/selected_center_provider.dart`):
     - Добавить вычисляемый `effectiveCenterIdProvider` (для `SuperAdmin` — выбранный `centerId`, для остальных — `null`, так как их `CenterId` в JWT).
     - При смене `selectedCenterId` автоматически инвалидировать все доменные провайдеры данных.
  3. Создать виджет `CenterSwitcher` (загружает `GET /Center/simple-paginated` для `SuperAdmin`) и виджет `SubscriptionStatusBanner` / `SubscriptionStatusPill`.
- **Конкретные страницы, компоненты и функции:** `CenterSwitcher`, `SubscriptionStatusPill`, `effectiveCenterIdProvider`, `isReadOnlyProvider`.
- **Какие API нужны:** `GET /subscription/status`, `GET /Center/simple-paginated`.
- **Затрагиваемые файлы Mobile:**
  - `lib/core/subscription/subscription_repository.dart` (новый)
  - `lib/core/subscription/subscription_controller.dart` (новый)
  - `lib/core/storage/selected_center_provider.dart`
  - `lib/shared/widgets/center_switcher.dart` (новый)
  - `lib/shared/widgets/subscription_status_pill.dart` (новый)
- **Зависимости:** `TASK-01`, `TASK-05`.
- **Критерии завершения:** `SuperAdmin` может переключать активный филиал с автоматическим обновлением всех списков; при `isReadOnly == true` отображается предупреждающий баннер и блокируются мутации.
- **Приоритет:** `CRITICAL`.

---

## Этап 3. Настройка навигации, матрицы прав и структуры экранов

### `TASK-07`: Полная синхронизация `AppAction` (98 прав), `ROLE_RANK` и `ROUTE_PERMISSIONS` (59 шаблонов)
- **Название:** Приведение `app_action.dart` и `permissions.dart` в 100% соответствие `app/config/actions.ts` и `app/config/permissions.ts`.
- **Подробное описание:**
  1. В `lib/core/permissions/app_action.dart`:
     - Добавить недостающий `AppAction.scheduleEditPast` (`{Role.superAdmin, Role.manager}`).
     - Включить `Role.admin` в `employeesCreate`, `employeesEdit`, `employeesDelete` (как в Web `ACTION_PERMISSIONS`).
     - Добавить константу `roleRank = {Role.superAdmin: 3, Role.manager: 2, Role.admin: 1}`, функцию `canManageRole(Role? actorRole, Role targetRole)` и функцию `getEmployeeRowAccess({required Role? actorRole, required Role employeeRole, required String? actorId, required String employeeId})`.
  2. В `lib/core/permissions/permissions.dart`:
     - Заменить неполный `routeRoles` (из 2 строк) на полную карту из **59 шаблонов маршрутов** из `app/config/permissions.ts`.
     - Заменить наивную проверку `startsWith` в `canAccessPath()` на покомпонентное сопоставление сегментов URL с поддержкой динамических параметров `:id`, `:subgroupId`, `:centerId`, `:code` (идентично `matchRoutePattern` в Web).
- **Конкретные страницы, компоненты и функции:** `AppAction`, `actionRoles`, `canManageRole`, `getEmployeeRowAccess`, `routeRoles`, `canAccessPath`.
- **Какие API нужны:** Не требуется.
- **Затрагиваемые файлы Mobile:**
  - `lib/core/permissions/app_action.dart`
  - `lib/core/permissions/permissions.dart`
- **Зависимости:** Нет.
- **Критерии завершения:** Unit-тесты проверяют все 98 действий `AppAction`, все 59 шаблонов `routeRoles` и правила `canManageRole` / `getEmployeeRowAccess` для всех 6 ролей.
- **Приоритет:** `CRITICAL`.

---

### `TASK-08`: Конфигурация `app_router.dart` (все 53 маршрута), `HomeScreen` (каталог модулей), `GlobalSearchSheet` и `NotificationBell`
- **Название:** Построение полной навигационной архитектуры приложения для всех 6 ролей.
- **Подробное описание:**
  1. В `lib/core/router/app_router.dart` зарегистрировать все **53 маршрута** Web-версии (плюс `/splash`), настроить публичные маршруты без редиректа на `/login` (`/login`, `/forgot-password`, `/r/:code`, `/create/candidate/:centerId`), ролевой редирект корневого маршрута и защиту `canAccessPath` в `redirect`.
  2. Создать конфигурацию навигации `lib/core/router/navigation_config.dart` (аналог `app/config/navigation.ts` и `getVisibleNavigation`), группирующую разделы по категориям («Аналитика», «Обучение», «Люди», «Финансы и касса», «Настройки филиала», «Платформа SaaS») с фильтрацией по роли и `AppAction`.
  3. Обновить `AppShell` (`lib/shared/widgets/app_shell.dart`) и `HomeScreen` (`lib/features/home/presentation/home_screen.dart`):
     - В верхней панели (`AppBar`) разместить `CenterSwitcher` (для `SuperAdmin`), `SubscriptionStatusPill`, кнопку глобального поиска (`GlobalSearchSheet`) и колокольчик уведомлений (`NotificationBell` с бейджем непрочитанных для `SuperAdmin`, `Manager`, `Mentor`).
     - На `HomeScreen` отображать категоризированную сетку/список всех доступных текущей роли разделов CRM, чтобы каждый из 53 маршрутов открывался максимум в 1–2 нажатия.
     - Адаптировать вкладки нижней панели навигации (`BottomNavigationBar`) под роль пользователя (например, скрывать вкладку `/students` для `Mentor` и `Student`, заменяя её на актуальные разделы: `/my-salary` для `Mentor` или `/cluster-groups` для `Student`).
  4. Реализовать `GlobalSearchSheet` (`lib/shared/widgets/global_search_sheet.dart`) — мобильный аналог `CommandPalette.tsx` с быстрым поиском по страницам, студентам (`GET /Student/filter`), группам (`GET /Group/paginated`) и менторам (`GET /Mentor/paginated`).
- **Конкретные страницы, компоненты и функции:** `appRouterProvider`, `AppShell`, `HomeScreen`, `GlobalSearchSheet`, `NotificationBell`, `getVisibleNavigation`.
- **Какие API нужны:** `GET /CashControlNotifications/unread-count`, `GET /MyNotifications/unread-count`, `GET /Student/filter`, `GET /Group/paginated`, `GET /Mentor/paginated`.
- **Затрагиваемые файлы Mobile:**
  - `lib/core/router/app_router.dart`
  - `lib/core/router/navigation_config.dart` (новый)
  - `lib/shared/widgets/app_shell.dart`
  - `lib/features/home/presentation/home_screen.dart`
  - `lib/shared/widgets/global_search_sheet.dart` (новый)
  - `lib/shared/widgets/notification_bell.dart` (новый)
- **Зависимости:** `TASK-05`, `TASK-06`, `TASK-07`.
- **Критерии завершения:** Любая из 6 ролей видит в навигации ровно те разделы, которые разрешены ей в Web, а попытка прямого перехода по запрещённому пути перенаправляется.
- **Приоритет:** `CRITICAL`.

---

## Этап 4. Реализация общих UI-компонентов и доменных виджетов

### `TASK-09`: Создание недостающих общих UI-компонентов (пикеры дат/времени/дней, файлы, аудит, модалки причин и конфликтов)
- **Название:** Разработка библиотеки переиспользуемых мобильных UI-компонентов, соответствующих `app/components/shared/` и `app/components/modals/`.
- **Подробное описание:**
  1. **Пикеры дат и расписания (`lib/shared/ui/`):**
     - `AppDatePickerField` (`date_picker_field.dart`) — выбор одной даты с поддержкой `minDate`/`maxDate` и формата Душанбе.
     - `AppDateRangePicker` / `PeriodFilterBar` (`period_filter_bar.dart`) — выбор периода (`from`..`to`) с быстрыми пресетами (Сегодня, Неделя, Месяц, Произвольный).
     - `AppMonthPicker` (`month_picker.dart`) — выбор месяца и года (`month`, `year`) со стрелками `‹ / ›`.
     - `AppMultiDatePicker` (`multi_date_picker.dart`) — календарь множественного выбора дат занятий (для подгрупп кластера и табеля).
     - `AppWeekdayPicker` (`weekday_picker.dart`) — мультивыбор дней недели (Пн–Вс).
     - `AppTimePickerField` (`time_picker_field.dart`) — выбор времени `HH:mm`.
  2. **Файлы и изображения:**
     - `AppFilePickerField` / `AppAvatarPicker` (`file_picker_field.dart`) — выбор фото из камеры/галереи или документа PDF/DOCX с предпросмотром.
  3. **Интерактивные ссылки и бейджи:**
     - `PhoneLink` (`phone_link.dart`) — кликабельный телефон (`tel:` через `url_launcher`) с автоматическим применением `hidePhoneNumber` для роли `Student` и кнопкой копирования.
     - `PaymentStatusBadge` (`payment_status_badge.dart`) — стандартизированный бейдж статуса оплаты/долга.
  4. **Защита форм и сервисные модалки:**
     - `AppFormLeaveGuard` (`form_leave_guard.dart`) — перехват закрытия экрана (`PopScope`) при `isDirty == true` с диалогом подтверждения.
     - `ReasonModalSheet` (`reason_modal_sheet.dart`) — универсальный bottom-sheet ввода обязательной причины (`minLength`..`500` символов).
     - `PastEditReasonField` (`past_edit_reason_field.dart`) — условное поле причины при редактировании прошлых дат.
     - `MentorConflictDialog` (`mentor_conflict_dialog.dart`) — диалог отображения деталей конфликта расписания ментора при `409 MENTOR_TIME_CONFLICT` с кнопкой «Подтвердить и сохранить».
     - `ExportButton` (`export_button.dart`) — кнопка выгрузки `.xlsx` с индикатором загрузки и проверкой `MAX_EXPORT_ROWS`.
  5. **Компоненты истории аудита (`lib/shared/widgets/audit/`):**
     - `AuditHistorySheet` — bottom-sheet истории изменений конкретной записи (`GET /Audit/:entityType/:entityId`) или раздела.
     - `AuditEntrySheet` — детальный просмотр одного события аудита со списком изменённых полей (`было → стало`), фильтрацией 15 технических полей (`TECHNICAL_FIELDS`) и переводом enum-значений (`AUDIT_FIELD_ENUMS`).
- **Конкретные страницы, компоненты и функции:** Все перечисленные выше 16 компонентов.
- **Какие API нужны:** `GET /Audit/:entityType/:entityId`, `GET /Audit`, `POST /Export/*`.
- **Затрагиваемые файлы Mobile:** `lib/shared/ui/*`, `lib/shared/widgets/*`, `lib/shared/widgets/audit/*`.
- **Зависимости:** `TASK-01`, `TASK-02`, `TASK-03`, `TASK-04`.
- **Критерии завершения:** Все 16 компонентов протестированы виджет-тестами, поддерживают светлую и тёмную тему и локализацию на 3 языка.
- **Приоритет:** `CRITICAL`.

---

### `TASK-10`: Доработка экрана `/profile` — модалки безопасности и ролевые кабинеты (`StudentSelfProfile` и `MentorDashboard`)
- **Название:** Полная реализация адаптивного профиля `/profile` для всех 6 ролей.
- **Подробное описание:**
  1. Добавить на экран `/profile` три модальных окна управления аккаунтом (доступны всем ролям):
     - `ChangePasswordSheet` (`PUT /Account/change-password`: старый пароль, новый пароль 8–128 символов, подтверждение).
     - `ChangeEmailSheet` (`PUT /User/change-email`: ввод нового email).
     - `UpdateProfilePictureSheet` (`PUT /User/profile-picture`: выбор фото из камеры/галереи, отправка `FormData`, обновление `/User/me`).
  2. Добавить ролевой контент на `/profile` (как в `routes/(crm)/profile/route.tsx`):
     - Если роль `Student`: рендерить `StudentSelfProfileView` (обзор `StudentOverview` для текущего `user.id`: KPI посещаемости/среднего балла, ближайшие уроки, карточки своих групп и кластеров, баланс кошелька, помесячная сводка оплат, история транзакций, комментарии преподавателей).
     - Если роль `Mentor`: рендерить `MentorDashboardView` (`GET /Mentor/dashboard`: статистика, недельное расписание, свои группы, последние уроки, активности) + блок `MentorSalarySummaryCard` (`GET /MyPayroll/records`) с быстрым переходом в `/my-salary`.
     - Если роль `SuperAdmin`, `Manager`, `Admin`, `User`: рендерить карточку личных данных + настройки приложения и переключатель филиала (`SuperAdmin`).
- **Конкретные страницы, компоненты и функции:** `/profile`, `ProfileScreen`, `ChangePasswordSheet`, `ChangeEmailSheet`, `UpdateProfilePictureSheet`, `StudentSelfProfileView`, `MentorDashboardView`.
- **Какие API нужны:** `PUT /Account/change-password`, `PUT /User/change-email`, `PUT /User/profile-picture`, `GET /Mentor/dashboard`, `GET /MyPayroll/records`, `GET /Student/:id/{summary,upcoming-lessons,groups-overview,payment-summary}`, `GET /StudentAccounts/student/:id`, `GET /StudentAccounts/student/:id/logs`, `GET /Journal/student/:id/comments`.
- **Затрагиваемые файлы Mobile:** `lib/features/profile/presentation/*`.
- **Зависимости:** `TASK-05`, `TASK-09` (и общие виджеты `StudentOverview` / `MentorDashboard` из `TASK-15`, `TASK-17`).
- **Критерии завершения:** Профиль отображает полный кабинет ученика для `Student`, полный дашборд преподавателя для `Mentor` и позволяет менять пароль, почту и аватар любой роли.
- **Приоритет:** `HIGH`.

---

## Этап 5. Реализация каждого CRM-модуля (все 53 маршрута)

### `TASK-11`: Модуль «Группы» — завершение `/groups`, `/groups/:id` и создание `/groups/create`, `/groups/:id/edit`
- **Название:** Доведение модуля обычных учебных групп до 100% соответствия Web.
- **Подробное описание:**
  1. **Список групп (`/groups`):**
     - Передавать `centerId` в `courseOptionsProvider`.
     - Добавить фильтр по ментору (`MentorId` из `GET /Mentor/paginated`).
     - Добавить кнопку создания группы (`/groups/create`, право `GROUPS_CREATE`) и меню быстрых действий на карточке (Журнал, Продлить, Редактировать, Удалить).
  2. **Создание и редактирование группы (`/groups/create`, `/groups/:id/edit`):**
     - Реализовать `GroupFormScreen` по схеме `createGroupSchema` / `updateGroupSchema` (`name`, `description`, `courseId`, `mentorId`, `classroomId`, `lessonDays` через `AppWeekdayPicker`, `lessonStartTime`, `lessonEndTime`, `status`, `image` через `AppFilePickerField`).
     - Подключить обработку `409 MENTOR_TIME_CONFLICT` через `MentorConflictDialog`.
  3. **Детальная страница группы (`/groups/:id`):**
     - Добавить в шапку кнопки: «Журнал» (`/groups/:id/journal`), «Активировать» (`POST /GroupActivation/activate/:id`), «Продлить» (`ExtendGroupSheet` → `POST /GroupActivation/extend/:id?months=`), «Завершить» (`complete`), «Реактивировать» (`reactivate`), «Редактировать», «Удалить», «История изменений» (`AuditHistorySheet`).
     - Добавить секцию рейтинга баллов студентов за месяц (`Leaderboard` → `GET /Journal/:groupId/monthly-student-points`).
     - Реализовать полную секцию студентов группы `GroupStudentsSection` с двумя вкладками:
       - «Активные студенты» (`GET /StudentGroup/group/:groupId`) со статусами оплат/скидок (только при `GROUPS_VIEW_STUDENT_DETAILS`) и маскированием телефонов для `Student`.
       - «Выбывшие студенты» (`GET /StudentGroup/group/:groupId/left-students`) с причиной ухода (при `GROUPS_VIEW_LEFT_REASON`) и кнопкой восстановления (`PUT StudentGroup/reverse-left-student-from-group/:studentId/:groupId`).
     - Реализовать 4 модальных окна управления студентами группы:
       1. `AddGroupStudentsSheet` (`POST /StudentGroup/group/:groupId/students`).
       2. `LeaveGroupStudentSheet` (`PUT StudentGroup/left-student-from-group/:studentId/:groupId?leftReason=` и полное удаление `DELETE /StudentGroup/student/:studentId/group/:groupId`).
       3. `TransferGroupStudentsSheet` (`PUT /StudentGroup/transfer-student-group/bulk/:sourceGroupId/:targetGroupId`).
       4. `SetGroupDiscountSheet` (`POST /Discounts` с `retryOnConcurrentUpdate: true`).
- **Конкретные страницы, компоненты и функции:** `/groups`, `/groups/create`, `/groups/:id`, `/groups/:id/edit`, `GroupFormScreen`, `ExtendGroupSheet`, `GroupStudentsSection`, `AddGroupStudentsSheet`, `LeaveGroupStudentSheet`, `TransferGroupStudentsSheet`, `SetGroupDiscountSheet`.
- **Какие API нужны:** Все 6 методов `groupsApi`, все 4 метода `groupActivationApi`, все 9 методов `studentGroupApi`, `GET /Journal/:groupId/monthly-student-points`.
- **Затрагиваемые файлы Mobile:** `lib/features/groups/data/*`, `lib/features/groups/domain/*`, `lib/features/groups/presentation/*`.
- **Зависимости:** `TASK-01`, `TASK-03`, `TASK-09`.
- **Критерии завершения:** Полный жизненный цикл группы (создание, активация, продление, зачисление/перевод/отчисление/скидки студентов, лидерборд) работает идентично Web.
- **Приоритет:** `CRITICAL`.

---

### `TASK-12`: Модуль «Электронный журнал» (`/groups/:id/journal` и `/cluster-groups/:id/subgroups/:subgroupId/journal`)
- **Название:** Реализация дневного и месячного электронного журнала группы и подгруппы кластера.
- **Подробное описание:**
  1. Создать `JournalRepository` со всеми 12 методами `app/api/journal.ts`.
  2. Реализовать экран `GroupJournalScreen` с переключателем режимов `Daily` (по умолчанию на смартфоне) и `Monthly`:
     - **Навигация по времени:** выбор месяца (`GET /Journal/:groupId/months`) и полоса выбора урока за месяц (`GET /Journal/:groupId/lessons`).
     - **Карточка урока (`TopicHomeworkCard`):** отображение и редактирование темы урока, домашнего задания и типа урока (`PATCH /Journal/lesson/:lessonId`), индикатор и кнопка «Урок проведён» (`PUT /Journal/lesson/:lessonId/held`), массовое подтверждение уроков (`BulkHeldSheet` → `PUT /Journal/lessons/held`), поле замены преподавателя урока (`LessonMentorField` при праве `JOURNAL_LESSON_MENTOR`, с обработкой `409 MENTOR_TIME_CONFLICT`).
     - **Управление расписанием уроков:** кнопка «Добавить внеплановый урок» (`AddLessonSheet` → `POST /Journal/:groupId/lesson`) и кнопка «Отменить урок» (`CancelLessonDialog` → `DELETE /Journal/lesson/:lessonId`) с проверкой `usePastEditRules` (запрет прошлых дат для `Admin`/`Mentor`, обязательная причина 5–500 символов для `Manager`/`SuperAdmin`).
     - **Дневной режим (`DailyJournalView`):** список студентов урока (`GET /Journal/:groupId/lesson`) с быстрыми переключателями явки (`Присутствовал`, `Отсутствовал`, `Опоздал`), выбором оценки (`grade`), бонусных баллов (`bonusPoints`), категории и текста комментария (`PATCH /Journal/entry/:entryId` или пакетное сохранение `PATCH /Journal/lesson/:lessonId/batch`).
     - **Месячный режим (`MonthlyJournalGrid`):** таблица `GET /Journal/:groupId/month` с фиксированным левым столбцом ФИО студента, горизонтальной прокруткой колонок дат, итоговыми баллами и открытием `CellEditSheet` (включая `JournalAuditInfo` — кто и когда изменил ячейку) по нажатию на ячейку.
     - **Ролевые ограничения:** для `Student` журнал открыт строго в режиме чтения (`!can(JOURNAL_EDIT)`).
- **Конкретные страницы, компоненты и функции:** `/groups/:id/journal`, `/cluster-groups/:id/subgroups/:subgroupId/journal`, `GroupJournalScreen`, `DailyJournalView`, `MonthlyJournalGrid`, `CellEditSheet`, `AddLessonSheet`.
- **Какие API нужны:** Все 12 методов `journalApi`.
- **Затрагиваемые файлы Mobile:** `lib/features/journal/data/*`, `lib/features/journal/domain/*`, `lib/features/journal/presentation/*`.
- **Зависимости:** `TASK-02`, `TASK-09`, `TASK-11`.
- **Критерии завершения:** Преподаватель и администратор могут вести дневной и месячный журнал, отмечать проведение уроков, тему/ДЗ, добавлять и отменять уроки с соблюдением правил прошлых дат.
- **Приоритет:** `CRITICAL`.

---

### `TASK-13`: Модуль «Кластерные группы (Потоки)» (`/cluster-groups`, `/cluster-groups/create`, `/cluster-groups/:id`, `/cluster-groups/:id/edit`)
- **Название:** Полная реализация кластерных потоков, предметных подгрупп и кластерных скидок.
- **Подробное описание:**
  1. Создать `ClusterGroupsRepository` (22 метода `clusterGroup.ts`) и `ClusterDiscountsRepository` (4 метода `clusterDiscounts.ts`).
  2. **Список потоков (`/cluster-groups`):** карточки `ClusterGroupCard`, поиск, фильтр по статусу и кластеру (`GET /Cluster/simple`), пагинация.
  3. **Создание потока (`/cluster-groups/create`):** форма потока (`name`, `description`, `clusterId`, `startDate`, `endDate`, `image`) + динамическое добавление начальных предметных подгрупп (`SubgroupCreateCard`: выбор предмета без дублей, ментора, аудитории, времени и явных дат через `AppMultiDatePicker` с проверкой `POST /ClusterGroup/check-subgroup-schedule`).
  4. **Детали потока (`/cluster-groups/:id`):**
     - Пакетная активация потока (`POST /ClusterGroup/:id/activate` → `ActivationResultSheet`).
     - Вкладка **«Подгруппы»**: карточки подгрупп, переход в журнал подгруппы (`/cluster-groups/:id/subgroups/:subgroupId/journal`), добавление подгруппы (`AddSubgroupSheet`), редактирование (`EditSubgroupSheet` с `PastEditRules`), перенос окна (`RescheduleSubgroupSheet`), календарь дат занятий и назначения менторов по конкретным датам (`SetLessonDatesSheet` → `PUT /ClusterGroup/:id/subgroups/:subgroupId/lesson-dates` и `mentors`), просмотр истории проведённых уроков (`SubgroupLessonHistorySheet`), точечная активация подгруппы (`POST /GroupActivation/activate/:subgroupId`), удаление подгруппы.
     - Вкладка **«Студенты» и «Выбывшие»**: список активных (`GET /ClusterGroup/:id/students`) и выбывших (`GET /ClusterGroup/:id/left-students`) студентов потока; модалки зачисления (`AddClusterStudentsSheet` → `AddStudentsResultSheet`), отчисления (`LeaveClusterStudentSheet`), перевода между потоками (`TransferClusterStudentsSheet` → `POST /ClusterGroup/transfer`), управления персональной скидкой в потоке (`ClusterDiscountSheet` с живым расчётом `GET /Discounts/cluster/preview`).
  5. **Редактирование потока (`/cluster-groups/:id/edit`):** форма `updateClusterGroupSchema`.
- **Конкретные страницы, компоненты и функции:** `/cluster-groups`, `/cluster-groups/create`, `/cluster-groups/:id`, `/cluster-groups/:id/edit`, `/cluster-groups/:id/subgroups/:subgroupId/journal`.
- **Какие API нужны:** Все 22 метода `clusterGroupApi` + 4 метода `clusterDiscountsApi` + `groupActivationApi.activate`.
- **Затрагиваемые файлы Mobile:** `lib/features/cluster_groups/data/*`, `lib/features/cluster_groups/domain/*`, `lib/features/cluster_groups/presentation/*`.
- **Зависимости:** `TASK-09`, `TASK-12`, `TASK-14`.
- **Критерии завершения:** Все операции с кластерными потоками, подгруппами, расписанием дат и скидками работают идентично Web.
- **Приоритет:** `HIGH`.

---

### `TASK-14`: Модуль «Кластеры» (`/clusters`, `/clusters/create`, `/clusters/:id`, `/clusters/:id/edit`)
- **Название:** Реализация управления программами кластеров и их меню предметов.
- **Подробное описание:**
  1. Создать `ClustersRepository` (9 методов `clusters.ts`).
  2. Реализовать список кластеров (`/clusters`) с поиском, фильтром статуса и пагинацией.
  3. Реализовать форму создания (`/clusters/create`) и редактирования (`/clusters/:id/edit`) кластера (`name`, `description`, `durationInMonth`, `price`, `status`, `imageFile`, мультивыбор `subjectIds`).
  4. Реализовать экран деталей кластера (`/clusters/:id`) с карточками статистики и секцией управления предметами кластера (`GET/POST/DELETE /Cluster/:clusterId/subjects`).
- **Конкретные страницы, компоненты и функции:** `/clusters`, `/clusters/create`, `/clusters/:id`, `/clusters/:id/edit`, `ClustersListScreen`, `ClusterDetailScreen`, `ClusterFormScreen`.
- **Какие API нужны:** Все 9 методов `clustersApi` + `GET /Subject`.
- **Затрагиваемые файлы Mobile:** `lib/features/clusters/*`.
- **Зависимости:** `TASK-09`, `TASK-29` (`SubjectsRepository`).
- **Критерии завершения:** Полный CRUD кластеров и их предметов.
- **Приоритет:** `HIGH`.

---

### `TASK-15`: Модуль «Студенты» (`/students`, `/students/create`, `/students/:id`, `/students/:id/edit`)
- **Название:** Замена заглушки `/students` на полноценный модуль управления студентами и их учебным профилем.
- **Подробное описание:**
  1. Создать `StudentsRepository` (9 методов `students.ts`) и `StudentJournalRepository` (`GET /Journal/student/:studentId/comments`).
  2. **Список студентов (`/students`):**
     - Поиск с дебаунсом, быстрые фильтры (`paymentStatus`, `groupId`, `courseId`), `FilterSheet` (`gender`, `activeStatus`, `hasDebt`), пагинация, кнопка выгрузки `ExportButton` (`POST /Export/students`), кнопка `AuditHistorySheet`.
     - Карточка студента с аватаром, ФИО, возрастом (`ageFromBirthday`), телефоном (`PhoneLink`), балансом кошелька, статусом оплаты, списком групп и быстрыми действиями: Пополнить кошелёк, Возврат средств, Редактировать, Удалить.
     - Ролевой редирект: если `Mentor` или `Student` переходит на `/students`, перенаправлять на `/groups`.
  3. **Создание и редактирование студента (`/students/create`, `/students/:id/edit`):**
     - Полноэкранная форма `StudentFormScreen` (`fullName`, `email`, `phoneNumber`, `address`, `birthday`, `gender`, `activeStatus`, `profilePhoto`, `documentFile`) + динамический список родителей/опекунов `GuardiansFieldArray` (`phoneNumber`, `relation` из `GuardianRelation`).
  4. **Детальная карточка студента (`/students/:id`):**
     - Доступна персоналу (`SuperAdmin`, `Manager`, `Admin`), преподавателю (`Mentor` — в режиме `showFinance = false`) и самому студенту (`Student` — только для своего `id`, иначе редирект на `/profile`).
     - Вкладка **«Обзор и учёба»**: `StudentKpiRow` (`GET /Student/:id/summary`), `StudentUpcomingLessons` (`GET /Student/:id/upcoming-lessons`), `StudentGroups` (`GET /Student/:id/groups-overview` с группировкой кластерных подгрупп через `toStudentOverviewEntries`), `StudentComments` (`GET /Journal/student/:id/comments` с фильтром по группе и категории).
     - Вкладка **«Анкета и родители»**: личные данные, скачивание документа, список опекунов с `PhoneLink`.
     - Вкладки **«Оплаты и кошелёк»**, **«SMS»** (`GET /sms/logs?studentId=`) и **«История изменений»** (`GET /Audit/Student/:id`) — отображаются при `showFinance == true` (реализуются совместно с `TASK-16`).
- **Конкретные страницы, компоненты и функции:** `/students`, `/students/create`, `/students/:id`, `/students/:id/edit`, `StudentsListScreen`, `StudentDetailScreen`, `StudentFormScreen`, `StudentOverview`.
- **Какие API нужны:** Все 9 методов `studentsApi`, `studentJournalApi.getStudentComments`, `POST /Export/students`, `GET /sms/logs`, `GET /Audit/Student/:id`.
- **Затрагиваемые файлы Mobile:** `lib/features/students/data/*`, `lib/features/students/domain/*`, `lib/features/students/presentation/*`.
- **Зависимости:** `TASK-02`, `TASK-03`, `TASK-09`.
- **Критерии завершения:** Все 4 маршрута студентов работают для всех ролей с соблюдением финансовых ограничений для `Mentor` и `Student`.
- **Приоритет:** `CRITICAL`.

---

### `TASK-16`: Модуль «Кошелёк студента, Оплаты, Сторно и Печать чеков» (`studentAccounts.ts`, `useReceiptPrint`)
- **Название:** Реализация кассовых операций по кошельку студента с `Idempotency-Key`, автопечатью термочека и инвалидацией 12 кешей.
- **Подробное описание:**
  1. Создать `StudentAccountsRepository` (7 методов `studentAccounts.ts`).
  2. Реализовать сервис/контроллер `ReceiptPrintController` (аналог `useReceiptPrint.ts`):
     - Вызывает `POST /StudentAccounts/logs/:logId/print`, затем опрашивает `GET /StudentAccounts/logs/:logId/print-status` каждые `1500` мс (до `8000` мс в `Queued` и до `30000` мс в `Processing`), обновляя статус в `AppToast` и предлагая кнопку «Повторить» при `Failed`.
  3. Реализовать хелпер `invalidatePaymentState(Ref/WidgetRef)` (аналог `app/lib/payment-invalidation.ts`), инвалидирующий все 12 связанных провайдеров после любого движения денег.
  4. Реализовать виджеты и модальные окна кошелька:
     - `StudentWalletCard` и `StudentToPayCard` (баланс, код счёта, сумма к оплате).
     - `StudentPaymentSummaryPanel` (`GET /Student/:id/payment-summary` — помесячная разбивка начислений, скидок, оплат и долгов).
     - `StudentTransactionsList` (`GET /StudentAccounts/student/:id/logs` — история операций с кнопками печати чека, ссылки на онлайн-чек `/r/:code` и отмены/сторно).
     - `StudentAccountTopUpSheet` (`POST /StudentAccounts/topup` с заголовком `Idempotency-Key`, суммой `0 < amount <= 1_000_000`, методом оплаты, примечанием и опцией «Напечатать чек»).
     - `StudentAccountWithdrawSheet` (`POST /StudentAccounts/withdraw` с `Idempotency-Key` и обязательной причиной 5–500 символов).
     - `ReverseTransactionSheet` (`POST /StudentAccounts/antigravity` с `Idempotency-Key` и обязательной `managerReason` 5–500 символов, право `TRANSACTIONS_REVERSE`).
- **Конкретные страницы, компоненты и функции:** `StudentWalletCard`, `StudentPaymentSummaryPanel`, `StudentTransactionsList`, `StudentAccountTopUpSheet`, `StudentAccountWithdrawSheet`, `ReverseTransactionSheet`, `ReceiptPrintController`, `invalidatePaymentState`.
- **Какие API нужны:** Все 7 методов `studentAccountsApi` + `GET /Student/:id/payment-summary`.
- **Затрагиваемые файлы Mobile:** `lib/features/students/data/student_accounts_repository.dart`, `lib/features/students/presentation/widgets/*`.
- **Зависимости:** `TASK-01`, `TASK-09`, `TASK-15`.
- **Критерии завершения:** Пополнение, возврат и сторно отправляют `Idempotency-Key`, обновляют все связанные балансы/долги и поддерживают печать чека через агент печати.
- **Приоритет:** `CRITICAL`.

---

### `TASK-17`: Модуль «Преподаватели (Менторы)» (`/mentors`, `/mentors/create`, `/mentors/:id`, `/mentors/:id/edit`)
- **Название:** Реализация реестра преподавателей, форм создания/редактирования и дашборда ментора.
- **Подробное описание:**
  1. Создать `MentorsRepository` (6 методов `mentors.ts`).
  2. **Список менторов (`/mentors`):** поиск, `FilterSheet`, экспорт (`POST /Export/mentors`), `AuditHistorySheet`, удаление (`DELETE /Mentor?id=`). Для роли `Mentor` — автоматический редирект на `/mentors/:userId`.
  3. **Создание и редактирование (`/mentors/create`, `/mentors/:id/edit`):** `MentorFormScreen` (`fullName`, `email`, `phoneNumber`, `address`, `experience`, `birthday`, `gender`, `activeStatus`, `profilePhoto`, `documentFile`).
  4. **Профиль и дашборд ментора (`/mentors/:id`):**
     - Использует `GET /Mentor/:id` и `GET /Mentor/dashboard?mentorId=`.
     - Включает `MentorStats` (кол-во групп, студентов, проведённых часов), `MentorDetailsPanel`, `ContractCard` (интеграция с `TASK-18`), `MentorWeeklySchedule` (слоты по дням недели), `MentorGroups`, `MentorRecentLessons`, `MentorSalaryHistory` (`GET /Payroll/records/paginated?mentorId=`), `MentorRecentActivities`.
- **Конкретные страницы, компоненты и функции:** `/mentors`, `/mentors/create`, `/mentors/:id`, `/mentors/:id/edit`, `MentorsListScreen`, `MentorDetailScreen`, `MentorFormScreen`, `MentorDashboardView`.
- **Какие API нужны:** Все 6 методов `mentorsApi`, `POST /Export/mentors`.
- **Затрагиваемые файлы Mobile:** `lib/features/mentors/*`.
- **Зависимости:** `TASK-03`, `TASK-09`.
- **Критерии завершения:** Полный CRUD менторов и отображение `MentorDashboardView` как в `/mentors/:id`, так и в `/profile` для роли `Mentor`.
- **Приоритет:** `HIGH`.

---

### `TASK-18`: Модуль «Сотрудники и Зарплатные договоры» (`/employees/*` и `contract.ts`)
- **Название:** Реализация управления сотрудниками филиала (с иерархией `ROLE_RANK`) и конструктора зарплатных договоров.
- **Подробное описание:**
  1. Создать `EmployeesRepository` (5 методов `employee.ts`) и `ContractsRepository` (6 методов `contract.ts`).
  2. **Список сотрудников (`/employees`):** поиск, фильтр по роли/полу/статусу, экспорт (`POST /Export/employees`), `AuditHistorySheet`. Кнопки просмотра/редактирования/удаления на каждой карточке вычисляются строго через `getEmployeeRowAccess` (`SuperAdmin` нельзя редактировать/удалять; свою строку нельзя редактировать/удалять; управлять можно только ролями младшего ранга).
  3. **Создание и редактирование (`/employees/create`, `/employees/:id/edit`):** `EmployeeFormScreen` с выбором роли, отфильтрованным через `canManageRole`.
  4. **Карточка сотрудника (`/employees/:id`):** личные данные, карточка договора `ContractCard`, кнопка настройки рабочего графика (`EmployeeScheduleSheet`), панель последних входов `RecentLoginsPanel` (`GET /Audit/logins?userId=`).
  5. **Зарплатные договоры (`ContractCard`, `ContractFormSheet`, `ContractVersionsSheet` — используются в `/mentors/:id` и `/employees/:id` при наличии `AppAction.employeesContract`):**
     - Просмотр активного договора (`GET /PayrollContract/mentor/:id` или `/employee/:id`) и истории всех версий (`GET /PayrollContract/:role/:id/history`).
     - Создание (`POST /PayrollContract`), редактирование (`PUT /PayrollContract/:id`) и удаление незаблокированной версии (`DELETE /PayrollContract/:id`) по правилам `contractSchema` (дата начала, бессрочный или до даты окончания, массив компонентов `components` без дублирования типов `PayrollComponentKind`, для `Percentage` ставка `0 < rate <= 100`, флаг `fixedByWorkedDays`).
- **Конкретные страницы, компоненты и функции:** `/employees`, `/employees/create`, `/employees/:id`, `/employees/:id/edit`, `ContractCard`, `ContractFormSheet`, `ContractVersionsSheet`.
- **Какие API нужны:** Все 5 методов `employeeApi`, все 6 методов `contractApi`, `POST /Export/employees`, `GET /Audit/logins`.
- **Затрагиваемые файлы Mobile:** `lib/features/employees/*`, `lib/features/contracts/*`.
- **Зависимости:** `TASK-07`, `TASK-09`.
- **Критерии завершения:** Полный CRUD сотрудников с соблюдением иерархии рангов и управление версионированными зарплатными договорами менторов и сотрудников.
- **Приоритет:** `HIGH`.

---

### `TASK-19`: Модуль «Табель учёта рабочего времени» (`/timesheet`)
- **Название:** Реализация месячного табеля сотрудников, индивидуальных графиков и календаря праздников.
- **Подробное описание:**
  1. Создать `TimesheetRepository` (7 методов `timesheet.ts`).
  2. Реализовать экран `TimesheetScreen` (`/timesheet`):
     - Верхняя панель: `AppMonthPicker`, поиск сотрудника, фильтр статуса, индикатор и кнопка подтверждения табеля за месяц (`POST /Timesheet/confirm` / `DELETE /Timesheet/confirm`). При `isConfirmed == true` ячейки переводятся в режим чтения.
     - Два удобных мобильных режима отображения:
       1. **Список за день / по сотруднику:** карточка сотрудника со сводкой отработанных дней/часов за месяц и быстрым календарём его дней.
       2. **Месячная сетка (`TimesheetGrid`):** фиксированная колонка сотрудника слева + горизонтальный скролл дней месяца с цветовой легендой (`TimesheetLegend`).
     - Мультивыбор дат сотрудника и панель `TimesheetMarkDaysSheet` (`PUT /Timesheet/days`: отметка `Worked = 0`, `Absent = 1` или сброс исключения `null` к графику, указание часов и комментария).
     - Модальное окно праздников филиала `TimesheetHolidaysSheet` (`POST /Timesheet/holidays`, `DELETE /Timesheet/holidays/:id`).
     - Модальное окно индивидуального рабочего графика `EmployeeScheduleSheet` (`PUT /Timesheet/schedule/:employeeUserId`: рабочие дни недели, часов в день `0.5..24`, дата вступления в силу `effectiveFrom`).
- **Конкретные страницы, компоненты и функции:** `/timesheet`, `TimesheetScreen`, `TimesheetMarkDaysSheet`, `TimesheetHolidaysSheet`, `EmployeeScheduleSheet`.
- **Какие API нужны:** Все 7 методов `timesheetApi`.
- **Затрагиваемые файлы Mobile:** `lib/features/timesheet/*`.
- **Зависимости:** `TASK-09`, `TASK-18`.
- **Критерии завершения:** Табель позволяет отмечать явки/неявки, настраивать графики, управлять праздниками и закрывать месяц.
- **Приоритет:** `HIGH`.

---

### `TASK-20`: Модуль «Курсы» (`/courses`)
- **Название:** Реализация экрана управления курсами филиала.
- **Подробное описание:**
  1. Дополнить существующий `CoursesRepository` (`lib/features/courses/data/courses_repository.dart`) методами `getAll` (`GET /Course/filter`), `getById` (`GET /Course/:id`), `create` (`POST /Course` `FormData`), `update` (`PUT /Course?id=` `FormData`), `delete` (`DELETE /Course/:id`).
  2. Реализовать `CoursesScreen` (`/courses`): список карточек курсов с обложкой, ценой, длительностью в месяцах и статусом; поиск, фильтр, `AuditHistorySheet`, удаление (`ConfirmDialog`) и bottom-sheet `CourseFormSheet` (`createCourseSchema` / `updateCourseSchema`).
- **Конкретные страницы, компоненты и функции:** `/courses`, `CoursesScreen`, `CourseFormSheet`, `CoursesRepository`.
- **Какие API нужны:** Все 6 методов `coursesApi`.
- **Затрагиваемые файлы Mobile:** `lib/features/courses/*`.
- **Зависимости:** `TASK-03`, `TASK-09`.
- **Критерии завершения:** Полный CRUD курсов с загрузкой обложки и обновлением `courseOptionsProvider`.
- **Приоритет:** `HIGH`.

---

### `TASK-21`: Модуль «Аудитории» (`/auditoriums`)
- **Название:** Реализация экрана управления учебными аудиториями.
- **Подробное описание:**
  1. Создать `ClassroomsRepository` (4 метода `classroom.ts`: `GET /ClassRoom`, `POST /ClassRoom`, `PUT /ClassRoom`, `DELETE /ClassRoom/:id`).
  2. Реализовать `ClassroomsScreen` (`/auditoriums`): список аудиторий с вместимостью (`capacity`), описанием и статусом активности, поиск, фильтр, `AuditHistorySheet`, удаление и bottom-sheet `ClassroomFormSheet` (`createClassRoomSchema` / `updateClassRoomSchema`).
- **Конкретные страницы, компоненты и функции:** `/auditoriums`, `ClassroomsScreen`, `ClassroomFormSheet`, `ClassroomsRepository`.
- **Какие API нужны:** Все 4 метода `classroomApi`.
- **Затрагиваемые файлы Mobile:** `lib/features/classrooms/*`.
- **Зависимости:** `TASK-09`.
- **Критерии завершения:** Полный CRUD аудиторий и провайдер списка аудиторий для форм групп/подгрупп.
- **Приоритет:** `MEDIUM`.

---

### `TASK-22`: Модуль «Кандидаты (Лиды)» (`/candidates`, `/candidates/create`, `/create/candidate/:centerId`)
- **Название:** Реализация воронки кандидатов, внутренней формы создания и публичной анкеты записи.
- **Подробное описание:**
  1. Создать `CandidatesRepository` (3 метода `candidate.ts`: `GET /candidates`, `POST /candidates/public`, `PATCH /candidates/:id/status`).
  2. **Список кандидатов (`/candidates`):** поиск, `FilterSheet` (`status`, `courseId`, `preferredTime`, `knowledgeLevel`, `howFoundUs`), кнопка копирования/шеринга публичной ссылки `/create/candidate/:centerId`, кнопка экспорта (`POST /Export/candidates`), `AuditHistorySheet`, быстрая смена статуса (`UpdateCandidateStatusSheet` — статусы `1..5`).
  3. **Внутренняя и публичная формы (`/candidates/create` и `/create/candidate/:centerId`):** валидация по `createCandidateSchema` (ФИО 2–100 символов, нормализованный телефон `/^\+?\d{9,13}$/`, телефон родителя, возраст 6–100, курс, предпочитаемое время, уровень знаний, откуда узнали, примечание). Публичный маршрут работает через `publicDio` без авторизации и без обращения к `subscriptionProvider`.
- **Конкретные страницы, компоненты и функции:** `/candidates`, `/candidates/create`, `/create/candidate/:centerId`, `CandidatesScreen`, `CandidateFormScreen`, `PublicCandidateScreen`, `UpdateCandidateStatusSheet`.
- **Какие API нужны:** Все 3 метода `candidateApi`, `POST /Export/candidates`, `GET /Course/simple`.
- **Затрагиваемые файлы Mobile:** `lib/features/candidates/*`.
- **Зависимости:** `TASK-01`, `TASK-02`, `TASK-09`.
- **Критерии завершения:** Сотрудники могут вести базу лидов и экспортировать её в Excel, а внешние клиенты могут отправлять публичную анкету.
- **Приоритет:** `HIGH`.

---

### `TASK-23`: Модуль «Дашборд и Аналитика» (5 вкладок `/dashboard/*`)
- **Название:** Реализация аналитического дашборда руководителя и администратора.
- **Подробное описание:**
  1. Создать `DashboardRepository` (7 методов `dashboard.ts`).
  2. Реализовать `DashboardShellScreen` с верхней сводкой и вкладками:
     - **Вкладка 1 — Финансы (`/dashboard/finance`):** фильтр периода/года/месяца, график динамики доходов и расходов (`GET /Transaction/chart-data`), таблица/карточки доходности по курсам и кластерам (`GET /Course/income-stats`: ожидаемый доход, фактический доход, расходы на менторов, чистая прибыль), экспорт `POST /Export/finance-dynamics`.
     - **Вкладка 2 — Оплаты и долги (`/dashboard/payments`):** сводка оплативших и должников (`GET /Dashboard/payment-debt-status`), полоса собираемости, экспорт `POST /Export/payment-status`; пагинированный список студентов-должников (`GET /Dashboard/debts`) с суммой долга, группами, телефоном (`PhoneLink`) и экспортом `POST /Export/debts`.
     - **Вкладка 3 — Журнал / Посещаемость (`/dashboard/journal`):** фильтр даты и курса, кольцевая диаграмма и сводка посещаемости за день (`GET /Dashboard/daily-group-attendance`), раскрывающиеся карточки групп со списком отсутствующих студентов и экспортом `POST /Export/attendance`.
     - **Вкладка 4 — Планы уроков (`/dashboard/lesson-plans`):** фильтр даты, пагинированный список сегодняшних уроков (`GET /Dashboard/today-lessons`) с индикаторами заполненности темы и ДЗ.
     - **Вкладка 5 — Расписание (`/dashboard/schedule`):** выбор даты, баннер истекающих подгрупп (`GET /ClusterGroup/expiring-subgroups`), баннер конфликтов расписания и почасовой таймлайн загрузки аудиторий (`GET /Schedule/timeline`).
- **Конкретные страницы, компоненты и функции:** `/dashboard/finance`, `/dashboard/payments`, `/dashboard/journal`, `/dashboard/lesson-plans`, `/dashboard/schedule`.
- **Какие API нужны:** Все 7 методов `dashboardApi`, `GET /ClusterGroup/expiring-subgroups`, 4 метода `exportApi` (`financeDynamics`, `paymentStatus`, `debts`, `attendance`).
- **Затрагиваемые файлы Mobile:** `lib/features/dashboard/*`.
- **Зависимости:** `TASK-03`, `TASK-08`, `TASK-09`.
- **Критерии завершения:** Все 5 аналитических вкладок дашборда отображают графики, таблицы и выгружают `.xlsx`-отчёты.
- **Приоритет:** `HIGH`.

---

### `TASK-24`: Модуль «Финансы: Приход и Расход» (`/finance/income`, `/finance/expenses`)
- **Название:** Реализация кассовых журналов приходов и расходов с категоризацией и `Idempotency-Key`.
- **Подробное описание:**
  1. Создать `TransactionRepository` (`GET /Transaction/report`, `POST /Transaction`).
  2. Реализовать экраны `FinanceIncomeScreen` (`type: 1`) и `FinanceExpensesScreen` (`type: 2`):
     - Фильтр периода (`PeriodFilterBar`), карточки итогов и разбивки по категориям из `CashFlowReportResponse`.
     - Пагинированный список транзакций с бейджами метода оплаты и категории.
     - Кнопка экспорта `POST /Export/cash-flow` и кнопка `AuditHistorySheet`.
     - Модальное окно `CreateTransactionSheet` (`createTransactionSchema`: категория, сумма `0 < amount <= 1_000_000`, метод оплаты `>= 0`, дата транзакции от `2015-01-01` до сегодня по Душанбе, выбор получателя для расхода, описание, примечание, номер документа) с отправкой заголовка `Idempotency-Key`.
- **Конкретные страницы, компоненты и функции:** `/finance/income`, `/finance/expenses`, `FinanceIncomeScreen`, `FinanceExpensesScreen`, `CreateTransactionSheet`.
- **Какие API нужны:** `GET /Transaction/report`, `POST /Transaction`, `POST /Export/cash-flow`.
- **Затрагиваемые файлы Mobile:** `lib/features/finance/*`.
- **Зависимости:** `TASK-01`, `TASK-02`, `TASK-09`.
- **Критерии завершения:** Просмотр отчётов, создание приходов/расходов с защитой от двойного списания и экспорт в Excel.
- **Приоритет:** `CRITICAL`.

---

### `TASK-25`: Модуль «Зарплата и Закрытие месяца» (`/finance/salary`, `/finance/salary/month-close`)
- **Название:** Реализация расчёта зарплаты, детального расчётного листка (`SalaryDetailModal`) и мастера закрытия месяца.
- **Подробное описание:**
  1. Создать `SalaryRepository` со всеми 17 методами `app/api/salary.ts`.
  2. **Экран ведомости зарплаты (`/finance/salary`, роли `SuperAdmin`, `Manager`):**
     - Выбор месяца (`AppMonthPicker`), карточки сводной статистики ФОТ, поиск, `FilterSheet` (`status`, тип сотрудника), экспорт `POST /Export/payroll`.
     - Кнопки «Рассчитать всех» (`POST /Payroll/calculate-all` → при ошибках показ `CalculationErrorsSheet`) и «Закрытие месяца» (`/finance/salary/month-close`).
     - Действия по записи: открыть детальный расчётный листок, пересчитать (`POST /Payroll/calculate`), утвердить (`POST /Payroll/:id/approve`), снять утверждение (`unapprove` с причиной), выплатить (`SalaryPaymentSheet` → `POST /Payroll/:id/pay` с `Idempotency-Key`), перенести отрицательный остаток (`carry-debt` с причиной), добавить премию/штраф/аванс (`UpsertAdjustmentSheet`).
  3. **Детальный расчётный листок (`SalaryDetailScreen` / полноэкранный модальный лист `GET /Payroll/records/:id`):**
     - Предупреждения: устаревший расчёт (`StaleRecordAlert`), отрицательный итог к выплате (`NegativeNetAlert`), неподтверждённые уроки (`UnconfirmedLessonsWarning`).
     - Разбивка начислений по строкам договора (с возможностью ручной корректировки строки `LineCorrectionSheet` → `POST /Payroll/line-corrections`), список групп и учеников (включая опоздавшие оплаты), добавление произвольных ручных строк (`POST /Payroll/manual-lines` с автодополнением названий `GET /Payroll/manual-line-titles`), список бонусов/штрафов/авансов (с редактированием и удалением по причине) и хронология событий (`events`).
  4. **Мастер закрытия месяца (`/finance/salary/month-close`):**
     - Загружает `GET /Payroll/month-close`: сводка готовности (`🟢 Ready`, `🟡 Warning`, `🔴 Blocker`), предупреждение о преподавателях, ведущих уроки без договора (`MentorsWithoutContract`), фильтр по уровню проблем.
     - Мультивыбор записей и нижняя панель пакетных операций: массовый расчёт, массовое утверждение (`POST /Payroll/approve-bulk`) и массовая выплата (`POST /Payroll/pay-bulk`) с показом отчёта `BulkPayrollResultSheet`.
- **Конкретные страницы, компоненты и функции:** `/finance/salary`, `/finance/salary/month-close`, `SalaryScreen`, `SalaryDetailSheet`, `SalaryMonthCloseScreen`, `SalaryPaymentSheet`, `UpsertAdjustmentSheet`, `LineCorrectionSheet`.
- **Какие API нужны:** Все 17 методов `salaryApi`, `POST /Export/payroll`.
- **Затрагиваемые файлы Mobile:** `lib/features/salary/*`.
- **Зависимости:** `TASK-01`, `TASK-09`, `TASK-18`.
- **Критерии завершения:** Полное управление зарплатой, корректировками и пакетным закрытием месяца директором и суперадмином.
- **Приоритет:** `HIGH`.

---

### `TASK-26`: Модуль «Моя зарплата» для преподавателя (`/my-salary`, `/my-salary/:id`)
- **Название:** Реализация личного зарплатного кабинета для роли `Mentor`.
- **Подробное описание:**
  1. Создать `MyPayrollRepository` (`GET /MyPayroll/records`, `GET /MyPayroll/records/:id`).
  2. Реализовать `MySalaryListScreen` (`/my-salary`) с фильтром по году и карточками утверждённых/выплаченных ведомостей.
  3. Реализовать `MySalaryDetailScreen` (`/my-salary/:id`) с полной расшифровкой начислений по группам и ученикам, премий/удержаний и таймлайном выплат.
- **Конкретные страницы, компоненты и функции:** `/my-salary`, `/my-salary/:id`, `MySalaryListScreen`, `MySalaryDetailScreen`.
- **Какие API нужны:** Все 2 метода `myPayrollApi`.
- **Затрагиваемые файлы Mobile:** `lib/features/my_salary/*`.
- **Зависимости:** `TASK-09`.
- **Критерии завершения:** Ментор видит свои расчётные листки и детальную разбивку начислений.
- **Приоритет:** `HIGH`.

---

### `TASK-27`: Модуль «Контроль кассы (Антифрод)» (`/cash-control`) и «Онлайн-чек» (`/r/:code`)
- **Название:** Реализация 9 вкладок антифрод-мониторинга кассы и публичной страницы электронного чека с подачей и разбором жалоб.
- **Подробное описание:**
  1. Создать `CashControlRepository` (8 методов `cashControl.ts`), `ReceiptComplaintsRepository` (2 метода `receiptComplaints.ts`) и `OnlineReceiptRepository` (2 метода `onlineReceipt.ts`).
  2. **Публичный экран онлайн-чека (`/r/:code`):**
     - Загружает `GET /OnlineReceipt/:code` через `publicDio`.
     - Показывает сумму, дату, филиал, кассира, остаток кошелька, баннер сторно (если чек отменён) и форму жалобы клиента (`POST /OnlineReceipt/:code/complaints`: текст 1–1000 символов, телефон до 20 символов).
  3. **Экран «Контроль кассы» (`/cash-control`, роли `SuperAdmin`, `Manager`):**
     - Верхняя панель: фильтр периода (`PeriodFilterBar`), фильтр по конкретному кассиру (`CashierFilterChip`), кнопка экспорта активной вкладки (`POST /Export/cash-control/:tab`).
     - Прокручиваемый `TabBar` из **9 вкладок** со счётчиками тревог из `getSummary`:
       1. `SummaryTab` — сводная таблица по каждому кассиру (принято наличными/безналом, возвраты, отмены, чеки, проблемные SMS).
       2. `WithoutReceiptTab` — операции приёма денег без напечатанного чека (`GET /CashControl/operations?withoutReceipt=true`).
       3. `CorrectionsTab` — отмены (сторно), возвраты средств и ручные скидки (`GET /CashControl/corrections`).
       4. `ExpensesTab` — расходные операции кассы (`GET /CashControl/expenses`).
       5. `AttendingNotPayingTab` — ученики, посещающие уроки без оплаты или без расчётного цикла (`GET /CashControl/attending-not-paying`).
       6. `ChargeAnomaliesTab` — аномалии биллинга: двойные списания, расхождения сумм, списания после ухода (`GET /CashControl/charge-anomalies`).
       7. `SuspiciousPhonesTab` — совпадения номеров телефонов студентов с телефонами кассиров/сотрудников или частая смена номера (`GET /CashControl/suspicious-phones`).
       8. `SmsProblemsTab` — неотправленные или недоставленные кассовые SMS о платежах (`GET /CashControl/sms-problems`).
       9. `ComplaintsTab` — жалобы клиентов со страницы онлайн-чека (`GET /ReceiptComplaints`) с модалкой разбора и закрытия жалобы (`ResolveComplaintSheet` → `POST /ReceiptComplaints/:id/resolve`, `note` 1–1000 символов).
- **Конкретные страницы, компоненты и функции:** `/cash-control`, `/r/:code`, `CashControlScreen` (9 вкладок), `ResolveComplaintSheet`, `OnlineReceiptScreen`.
- **Какие API нужны:** Все 8 методов `cashControlApi`, 2 метода `receiptComplaintsApi`, 2 метода `onlineReceiptApi`, `POST /Export/cash-control/:tab`.
- **Затрагиваемые файлы Mobile:** `lib/features/cash_control/*`, `lib/features/receipt/*`.
- **Зависимости:** `TASK-01`, `TASK-03`, `TASK-09`.
- **Критерии завершения:** Все 9 вкладок контроля кассы и страница `/r/:code` работают в полном соответствии с Web.
- **Приоритет:** `HIGH`.

---

### `TASK-28`: Модуль «Уведомления» (`/notifications` и `NotificationBell`)
- **Название:** Реализация центра уведомлений для `SuperAdmin`, `Manager` и `Mentor`.
- **Подробное описание:**
  1. Создать `NotificationsRepository`, объединяющий `cashControlNotificationsApi` (4 метода для `SuperAdmin`/`Manager` по праву `CASH_CONTROL_VIEW`) и `mentorNotificationsApi` (4 метода для `Mentor` по праву `MENTOR_NOTIFICATIONS_VIEW`).
  2. Реализовать пуллинг `unreadCountProvider` каждые 60 секунд для отображения бейджа на `NotificationBell` в шапке приложения.
  3. Реализовать экран `NotificationsScreen` (`/notifications`):
     - Переключатель «Все / Только непрочитанные», кнопка «Отметить все прочитанными», пагинация.
     - Нажатие на уведомление отмечает его прочитанным (`markRead`) и выполняет навигацию по правилам `getNotificationLink`:
       - `MoneyRefunded` / `PaymentReversed` → `/cash-control` (вкладка `corrections`, период даты события, `centerId`).
       - `NewComplaint` → `/cash-control` (вкладка `complaints`, `centerId`).
       - `DailyDigest` → `/cash-control` (период дайджеста, `centerId`).
       - `StudentTransferredIn` / `StudentTransferredBetweenOwnGroups` → `/groups/:targetGroupId`.
- **Конкретные страницы, компоненты и функции:** `/notifications`, `NotificationsScreen`, `NotificationBell`.
- **Какие API нужны:** Все 4 метода `cashControlNotificationsApi` и все 4 метода `mentorNotificationsApi`.
- **Затрагиваемые файлы Mobile:** `lib/features/notifications/*`.
- **Зависимости:** `TASK-08`.
- **Критерии завершения:** Уведомления приходят по роли, отмечаются прочитанными и ведут на целевые экраны с нужными фильтрами.
- **Приоритет:** `HIGH`.

---

### `TASK-29`: Модуль «Настройки: Хаб, Предметы, Принтеры и шаблоны чеков» (`/settings`, `/settings/subjects`, `/settings/printers`)
- **Название:** Реализация хаба настроек филиала, справочника предметов и управления термопринтерами / шаблоном чека.
- **Подробное описание:**
  1. **Хаб настроек (`/settings`):** экран со списком всех доступных текущей роли подразделов настроек (`subjects`, `printers`, `sms-templates`, `sms-logs`, `audit`, `export-logs`, `login-log`).
  2. **Справочник предметов (`/settings/subjects`):** `SubjectsRepository` (4 метода `subjects.ts`), список предметов, создание/переименование (`SubjectFormSheet`), удаление.
  3. **Принтеры и чеки (`/settings/printers`):** `ReceiptRepository` (9 методов `receipt.ts` + `RECEIPT_INSTALLER_URL`):
     - Форма настройки шаблона чека (`GET/PUT /Center/receipt-settings`: включение печати, ширина ленты 58 мм или 80 мм, заголовки, реквизиты, отображаемые поля).
     - Кнопка «Предпросмотр чека» (`POST /Center/receipt-settings/preview` с `ResponseType.bytes` → отображение PNG в `ReceiptPreviewSheet`).
     - Секция агентов печати «Nizom Печать» (`GET /Center/receipt-agents`): статус онлайн/офлайн, генерация кода привязки нового агента (`POST /Center/receipt-agents/pairing-code` → `AddPrinterPairingSheet`), переименование (`PUT /Center/receipt-agents/:agentId`), удаление (`DELETE`), отправка тестовой печати (`POST /Center/receipt-agents/:agentId/test-print`) и карточка информации об инсталляторе (`GET /ReceiptAgent/installer/info`).
- **Конкретные страницы, компоненты и функции:** `/settings`, `/settings/subjects`, `/settings/printers`, `SettingsHubScreen`, `SubjectsSettingsScreen`, `PrintersSettingsScreen`, `ReceiptPreviewSheet`, `AddPrinterPairingSheet`.
- **Какие API нужны:** Все 4 метода `subjectsApi`, все 9 методов `receiptApi`.
- **Затрагиваемые файлы Mobile:** `lib/features/settings/*`, `lib/features/subjects/*`, `lib/features/receipt/*`.
- **Зависимости:** `TASK-01`, `TASK-09`.
- **Критерии завершения:** Полная настройка предметов, шаблона термочека (с живым PNG-превью) и агентов печати.
- **Приоритет:** `MEDIUM`.

---

### `TASK-30`: Модуль «SMS-шаблоны, Мониторинг SMS и Конструктор рассылок» (`/settings/sms-templates`, `/settings/sms-logs`, `/settings/sms-logs/new`, `/sms-logs`, `/sms-logs/new`)
- **Название:** Полная реализация управления авто-SMS, аналитики SMS и конструктора массовых SMS-кампаний (на уровне филиала и платформы).
- **Подробное описание:**
  1. Создать `SmsTemplatesRepository` (6 методов `smsTemplates.ts`), `SmsRepository` (14 методов `sms.ts`) и утилиту расчёта сегментов `lib/core/utils/sms_segment.dart` (`calculateSmsSegments` для GSM-7 `160/153` и UCS-2 `70/67` + `estimateSmsParts`).
  2. **Шаблоны авто-SMS (`/settings/sms-templates`):**
     - Загружает каталог событий (`GET /sms-templates/events`) и шаблоны (`GET /sms-templates`).
     - Для каждого события: переключатель включения (`PATCH /sms-templates/:eventType/toggle`), редактор текста с быстрой вставкой плейсхолдеров, счётчик символов/сегментов, сброс к шаблону по умолчанию (`DELETE /sms-templates/:eventType`), тестовая отправка (`POST /sms-templates/:eventType/test`).
     - **Бизнес-правило защиты кассы:** события `WalletTopUp`, `WalletWithdraw`, `WalletReversal` нельзя отключить без права `AppAction.smsCashDeskDisable` (`SuperAdmin`, `Manager`), а при сохранении их текста проверяется наличие плейсхолдера `{receipt_link}`.
  3. **Мониторинг SMS (`/settings/sms-logs` для филиала и `/sms-logs` для `SuperAdmin`):**
     - Вкладки:
       1. `SmsSummaryTab` (`GET /sms/summary` + для `SuperAdmin` карточка баланса провайдера OsonSMS `GET /sms/provider-balance` и сводка по филиалам `GET /sms/summary/centers`).
       2. `SmsLogTab` (`GET /sms/logs`, фильтры по статусу, событию, источнику, периоду, поиск; детальный bottom-sheet `SmsLogDetailsSheet` → `GET /sms/logs/:id` и кнопка принудительного опроса доставки `POST /sms/logs/:id/refresh-delivery` для `SuperAdmin`).
       3. `SmsCampaignsTab` (`GET /sms/campaigns`, детали кампании `GET /sms/campaigns/:id`, отмена кампании `POST /sms/campaigns/:id/cancel` с возвратом неиспользованных SMS, кнопка «Создать рассылку»).
       4. `SmsBalanceTab` (`GET /sms/balance/transactions` — история начислений и списаний SMS).
     - Модальное окно настроек лимитов рассылок (`SmsCampaignSettingsSheet` → `GET/PUT /sms/campaign-settings`: дневной лимит, макс. частей `1..10`, парные тихие часы `quietHoursStart`/`quietHoursEnd`).
  4. **Конструктор SMS-кампании (`/settings/sms-logs/new` и `/sms-logs/new`):**
     - Выбор аудитории (все студенты, по группам, по кластерным потокам, выбранные студенты, ручной список номеров), фильтр `onlyActive`, текст сообщения с индикатором сегментов, опциональное время отложенной отправки `scheduledAt`.
     - Живой предпросмотр `POST /sms/campaigns/preview` (количество получателей, стоимость в SMS, список проблем/предупреждений, 20 примеров подстановки текста, флаг `canSend`).
     - Запуск рассылки `POST /sms/campaigns` с передачей `idempotencyKey` в теле запроса.
- **Конкретные страницы, компоненты и функции:** `/settings/sms-templates`, `/settings/sms-logs`, `/settings/sms-logs/new`, `/sms-logs`, `/sms-logs/new`, `SmsTemplatesScreen`, `SmsMonitoringScreen`, `SmsCampaignComposerScreen`.
- **Какие API нужны:** Все 6 методов `smsTemplatesApi` и все 14 методов `smsApi`.
- **Затрагиваемые файлы Mobile:** `lib/features/sms/*`, `lib/core/utils/sms_segment.dart`.
- **Зависимости:** `TASK-01`, `TASK-09`.
- **Критерии завершения:** Полное управление шаблонами авто-SMS, мониторинг доставки/баланса и запуск массовых рассылок с предпросмотром.
- **Приоритет:** `HIGH`.

---

### `TASK-31`: Модуль «Безопасность и Аудит в Настройках» (`/settings/audit`, `/settings/export-logs`, `/settings/login-log`)
- **Название:** Реализация журналов аудита данных, выгрузок Excel и входов в систему (для `SuperAdmin` и `Manager`).
- **Подробное описание:**
  1. Создать `AuditRepository` (5 методов `audit.ts`).
  2. **Журнал изменений (`/settings/audit`):**
     - Переключатель режима: «По действиям сотрудников» (`GET /Audit/actions` с дозагрузкой `GET /Audit/actions/:id`) и «Все записи» (`GET /Audit`).
     - Фильтры: период, сотрудник, тип сущности, тип действия (`Create`, `Update`, `Delete`).
     - По нажатию на запись открывается `AuditEntrySheet` с диффом полей (`было → стало`).
  3. **Журнал выгрузок (`/settings/export-logs`):**
     - Загружает `GET /Export/logs` с фильтрами периода, сотрудника и типа отчёта (`19` значений `ExportLogType`), отображает количество выгруженных строк и сводку применённых фильтров (`summarizeExportFilter`).
  4. **Журнал входов (`/settings/login-log`):**
     - Загружает `GET /Audit/logins` с фильтрами периода, пользователя, IP-адреса и тумблером «Только неудачные попытки» (`failedOnly`), отображает статус входа (`LoginResultBadge`) и краткий браузер/ОС (`shortUserAgent`).
- **Конкретные страницы, компоненты и функции:** `/settings/audit`, `/settings/export-logs`, `/settings/login-log`, `AuditSettingsScreen`, `ExportLogsScreen`, `LoginLogScreen`.
- **Какие API нужны:** Все 5 методов `auditApi` + `GET /Export/logs`.
- **Затрагиваемые файлы Mobile:** `lib/features/audit/*`.
- **Зависимости:** `TASK-09`.
- **Критерии завершения:** Руководитель и суперадмин могут просматривать и фильтровать все 3 журнала безопасности со смартфона.
- **Приоритет:** `MEDIUM`.

---

### `TASK-32`: Платформенные разделы `SuperAdmin` (`/centers/*`, `/billing`, `/background-jobs`)
- **Название:** Реализация SaaS-панели управления учебными центрами, биллингом, демо-стендом и фоновыми задачами.
- **Подробное описание:**
  1. Создать `CentersRepository` (16 методов `centers.ts`), `DemoDataRepository` (2 метода `demoData.ts`) и `BackgroundJobsRepository` (2 метода `backgroundJobs.ts`).
  2. **Учебные центры (`/centers`, `/centers/create`, `/centers/:id`, `/centers/:id/edit`):**
     - Список центров (`GET /Center/paginated`), поиск, удаление (`DELETE /Center/:id`).
     - Создание (`/centers/create`) и редактирование (`/centers/:id/edit`) по правилам `createCenterSchema` / `updateCenterSchema` (проверка парных дат подписки `checkPairedTariffDates` и отправка `PATCH /Center/:id/tariff` только при изменении тарифных полей через `extractTariffPayload`).
     - Детальная карточка центра (`/centers/:id`): статистика, инфо, панель подписки (`GET /Center/:id/billing-overview`) с 4 модалками (`TariffEditSheet`, `SuspendCenterSheet`, `ResumeCenterSheet`, `SmsAdjustSheet`) и 3 вкладками истории (`tariff-history`, `subscription-history`, `sms/transactions`).
  3. **Демо-филиал (`/centers/demo`):**
     - Опрос `GET /DemoData/status` и запуск `POST /DemoData/generate`, отображение прогресса, сводки созданных данных, таблицы готовых логинов/паролей для всех ролей (с быстрым копированием) и результатов автопроверок.
  4. **SaaS-биллинг (`/billing`):**
     - Пагинированный список `GET /Center/billing-overview` с фильтрами и быстрыми действиями тарифа, приостановки, возобновления и корректировки баланса SMS.
  5. **Фоновые задачи (`/background-jobs`):**
     - Список задач Hangfire (`GET /BackgroundTask/status`), баннер проблемных задач, расписание, ошибки последнего запуска и кнопка ручного запуска (`POST /BackgroundTask/trigger/:jobId`).
- **Конкретные страницы, компоненты и функции:** `/centers`, `/centers/create`, `/centers/demo`, `/centers/:id`, `/centers/:id/edit`, `/billing`, `/background-jobs`.
- **Какие API нужны:** Все 16 методов `centersApi`, 2 метода `demoDataApi`, 2 метода `backgroundJobsApi`.
- **Затрагиваемые файлы Mobile:** `lib/features/centers/*`, `lib/features/super_admin/*`.
- **Зависимости:** `TASK-03`, `TASK-06`, `TASK-09`.
- **Критерии завершения:** `SuperAdmin` может управлять всеми филиалами, подписками, тарифами, демо-филиалом и фоновыми задачами.
- **Приоритет:** `MEDIUM`.

---

## Этап 6. Подключение всех необходимых API-запросов (248 функций)

### `TASK-33`: Реализация репозиториев и DTO-моделей ядра, обучения и контингента (136 API)
- **Название:** Полная типизация моделей и подключение API модулей `auth`, `subscription`, `courses`, `classroom`, `subjects`, `candidate`, `groups`, `groupActivation`, `studentGroup`, `journal`, `clusters`, `clusterGroup`, `clusterDiscounts`, `students`, `studentAccounts`, `studentJournal`, `mentors`, `employee`, `contract`, `timesheet`.
- **Подробное описание:**
  - Создать строго типизированные Dart-модели (`fromJson`/`toJson`) в соответствии с `app/types/*.ts` и реализовать все методы репозиториев с поддержкой `filtersToParams` и пробросом `centerId` из `effectiveCenterIdProvider`.
- **Какие API нужны:** 136 API-функций из 20 модулей.
- **Затрагиваемые файлы Mobile:** `lib/features/*/data/*_repository.dart`, `lib/features/*/domain/*_models.dart`.
- **Зависимости:** `TASK-01`, `TASK-03`.
- **Критерии завершения:** Все 136 методов покрыты unit-тестами парсинга JSON-ответов.
- **Приоритет:** `CRITICAL`.

---

### `TASK-34`: Реализация репозиториев и DTO-моделей финансов, зарплаты, контроля кассы и аналитики (47 API)
- **Название:** Подключение API модулей `dashboard`, `transaction`, `salary`, `myPayroll`, `cashControl`, `receiptComplaints`, `onlineReceipt`, `receipt`.
- **Подробное описание:**
  - Реализовать все 47 API-методов с передачей `Idempotency-Key` в денежных мутациях (`topUp`, `withdraw`, `reverse`, `salary.payment`, `transaction.create`) и обработкой `ResponseType.bytes` для PNG-превью чека.
- **Какие API нужны:** 47 API-функций из 8 модулей (+ константа `RECEIPT_INSTALLER_URL`).
- **Затрагиваемые файлы Mobile:** `lib/features/{dashboard,finance,salary,my_salary,cash_control,receipt}/data/*`.
- **Зависимости:** `TASK-01`, `TASK-03`.
- **Критерии завершения:** Все 47 методов протестированы на корректность параметров, заголовков и десериализации.
- **Приоритет:** `CRITICAL`.

---

### `TASK-35`: Реализация репозиториев и DTO-моделей коммуникаций, аудита, экспорта и SaaS-платформы (65 API)
- **Название:** Подключение API модулей `cashControlNotifications`, `mentorNotifications`, `sms`, `smsTemplates`, `audit`, `export`, `centers`, `demoData`, `backgroundJobs`.
- **Подробное описание:**
  - Реализовать оставшиеся 65 API-функций, доводя покрытие API-контрактов Web-версии до **248 из 248 (100%)**.
- **Какие API нужны:** 65 API-функций из 9 модулей.
- **Затрагиваемые файлы Mobile:** `lib/features/{notifications,sms,audit,centers,super_admin}/data/*`, `lib/core/export/export_repository.dart`.
- **Зависимости:** `TASK-01`, `TASK-03`.
- **Критерии завершения:** 100% из 248 API-функций Web реализованы в мобильных репозиториях.
- **Приоритет:** `HIGH`.

---

## Этап 7. Реализация сквозной бизнес-логики

### `TASK-36`: Сквозная идемпотентность денежных операций и защита от конкурентных обновлений
- **Название:** Внедрение `useIdempotencyKey` и `withConcurrentUpdateRetry` во все финансовые и скидочные операции.
- **Подробное описание:**
  1. Создать миксин/хук состояния `IdempotencyKeyHolder` для форм и модальных окон, который генерирует один `UUIDv4` на открытие формы, переиспользует его при повторных попытках отправки, сбрасывает при успешном ответе или при ошибке `422 IDEMPOTENCY_KEY_REUSED`.
  2. Подключить его во все 5 денежных мутаций с заголовком `Idempotency-Key` и в создание SMS-кампании (поле `idempotencyKey` в теле).
  3. Подключить флаг `retryOnConcurrentUpdate: true` во все 4 метода скидок (`studentGroupApi.setDiscount`, `clusterDiscountsApi.create/update/remove`).
- **Конкретные страницы, компоненты и функции:** `StudentAccountTopUpSheet`, `StudentAccountWithdrawSheet`, `ReverseTransactionSheet`, `CreateTransactionSheet`, `SalaryPaymentSheet`, `SmsCampaignComposerScreen`, `SetGroupDiscountSheet`, `ClusterDiscountSheet`.
- **Какие API нужны:** `POST /StudentAccounts/{topup,withdraw,antigravity}`, `POST /Transaction`, `POST /Payroll/:id/pay`, `POST /sms/campaigns`, `POST /Discounts`, `POST/PUT/DELETE /Discounts/cluster`.
- **Затрагиваемые файлы Mobile:** `lib/core/network/idempotency.dart`, контроллеры форм оплат и скидок.
- **Зависимости:** `TASK-01`.
- **Критерии завершения:** Повторное нажатие или обрыв связи при оплате никогда не приводит к двойному списанию/зачислению.
- **Приоритет:** `CRITICAL`.

---

### `TASK-37`: Каскадная инвалидация финансовых кешей (`invalidatePaymentState`)
- **Название:** Синхронное обновление балансов, долгов, групп и дашборда после любой финансовой операции.
- **Подробное описание:**
  - Вызывать `invalidatePaymentState(ref)` после успешного пополнения, возврата, сторно, активации группы/кластерного потока, зачисления студента в активный поток и изменения скидки, чтобы все 12 связанных провайдеров (`studentAccount`, `studentAccountLogs`, `studentGroupsOverview`, `student`, `students`, `groupStudents`, `clusterGroup`, `clusterGroupStudents`, `clusterGroupLeftStudents`, `studentPaymentSummary`, `dashboardDebts`, `paymentDebtStatus`) мгновенно обновляли данные.
- **Конкретные страницы, компоненты и функции:** `invalidatePaymentState` (`lib/core/utils/payment_invalidation.dart`).
- **Какие API нужны:** Все чтения студентов, групп, кластеров и дашборда.
- **Затрагиваемые файлы Mobile:** `lib/core/utils/payment_invalidation.dart` (новый).
- **Зависимости:** `TASK-15`, `TASK-16`, `TASK-23`.
- **Критерии завершения:** После приёма оплаты в модалке баланс в списке студентов, карточке студента, группе и таблице долгов дашборда обновляется без перезапуска экрана.
- **Приоритет:** `CRITICAL`.

---

### `TASK-38`: Логика подтверждения конфликтов расписания ментора (`409 MENTOR_TIME_CONFLICT`)
- **Название:** Перехват и интерактивное подтверждение пересечений расписания преподавателя.
- **Подробное описание:**
  - Реализовать сервис `askMentorConflict` (аналог `useMentorConflictStore.ts`): когда создание/обновление группы, замена ментора урока, добавление внепланового урока или назначение дат/менторов подгруппы возвращает `409` с `code == 'MENTOR_TIME_CONFLICT'`, показывать `MentorConflictDialog` со списком пересекающихся групп/времени и при согласии пользователя повторять запрос с `confirmMentorConflict: true` / `confirmMentorConflicts: true`.
- **Конкретные страницы, компоненты и функции:** `MentorConflictDialog`, `askMentorConflict`.
- **Какие API нужны:** `POST/PUT /Group`, `PATCH /Journal/lesson/:id`, `POST /Journal/:groupId/lesson`, `PUT /ClusterGroup/:id/subgroups/:subgroupId/{lesson-dates,mentors}`.
- **Затрагиваемые файлы Mobile:** `lib/shared/widgets/mentor_conflict_dialog.dart`.
- **Зависимости:** `TASK-01`, `TASK-09`.
- **Критерии завершения:** Конфликт времени ментора не приводит к тупиковой ошибке, а позволяет осознанно подтвердить совмещение.
- **Приоритет:** `HIGH`.

---

### `TASK-39`: Бизнес-правила расчёта сегментов SMS, защиты кассовых SMS и локальной печати чеков
- **Название:** Точная реализация алгоритмов `smsSegment.ts`, `CASH_DESK_SMS_EVENTS` и пуллинга `useReceiptPrint.ts`.
- **Подробное описание:**
  1. Проверить посимвольное совпадение `calculateSmsSegments` (набор `GSM_7BIT_CHARS`) с Web-реализацией.
  2. Заблокировать отключение шаблонов `WalletTopUp`, `WalletWithdraw`, `WalletReversal` для роли `Admin` и запретить сохранение их текста без `{receipt_link}`.
  3. Обеспечить работу пуллинга печати чека (`1500` мс интервал, `8000` мс ожидание `Queued`, `30000` мс ожидание `Processing`).
- **Конкретные страницы, компоненты и функции:** `sms_segment.dart`, `SmsTemplatesScreen`, `ReceiptPrintController`.
- **Какие API нужны:** `smsTemplatesApi`, `studentAccountsApi.print`, `studentAccountsApi.getPrintStatus`.
- **Затрагиваемые файлы Mobile:** `lib/core/utils/sms_segment.dart`, `lib/features/receipt/application/receipt_print_controller.dart`.
- **Зависимости:** `TASK-16`, `TASK-30`.
- **Критерии завершения:** Unit-тесты подтверждают расчёт сегментов для латиницы, кириллицы и таджикских букв (`ӣ, ӯ, ҳ, қ, ғ, ҷ`).
- **Приоритет:** `HIGH`.

---

## Этап 8. Реализация форм, валидаций (27 схем), фильтров, поиска и CRUD

### `TASK-40`: Портирование всех 27 схем валидации (`app/validations/*.ts`) в `lib/core/validators/`
- **Название:** Создание единого модуля валидаторов форм, полностью идентичного 27 файлам Zod в Web.
- **Подробное описание:**
  - Реализовать чистые функции валидации в `lib/core/validators/` для всех 27 доменных схем:
    1. `auth_validators.dart` (`login`, `changePassword` 8–128, `changeMail` max 254, `forgotUsername`, `otp` 6 цифр, `resetPassword` 6–128).
    2. `money_validators.dart` (`MAX_CASHIER_AMOUNT = 1_000_000`, `MAX_PAYROLL_AMOUNT = 10_000_000`, не более 2 знаков после запятой).
    3. `past_edit_validators.dart` (`PAST_EDIT_REASON_MIN = 5`, `MAX = 500`, `checkPastEdit`).
    4. `candidate_validators.dart` (ФИО 2–100, телефон `/^\+?\d{9,13}$/`, возраст 6–100, обязательные enum `> 0`).
    5. `center_validators.dart` (парные даты тарифа `checkPairedTariffDates`, `smsAdjust` `delta != 0`).
    6. `contract_validators.dart` (проверка дат договора, уникальность `kind`, процентная ставка `<= 100`).
    7. `cluster_group_validators.dart` и `subgroup_validators.dart` (уникальность `subjectId` в подгруппах, `endDate > startDate`, `isPastTermChange`).
    8. `student_validators.dart`, `student_account_validators.dart`, `mentor_validators.dart`, `employee_validators.dart`, `group_validators.dart`, `group_activation_validators.dart`, `journal_lesson_validators.dart`, `cluster_validators.dart`, `course_validators.dart`, `classroom_validators.dart`, `subject_validators.dart`, `timesheet_validators.dart`, `transaction_validators.dart`, `salary_validators.dart`, `sms_campaign_validators.dart`, `receipt_validators.dart`, `online_receipt_validators.dart`, `receipt_complaint_validators.dart`.
- **Конкретные страницы, компоненты и функции:** Все формы и модальные окна приложения.
- **Какие API нужны:** Предварительная клиентская валидация перед отправкой любых `POST`/`PUT`/`PATCH` запросов.
- **Затрагиваемые файлы Mobile:** `lib/core/validators/*.dart` (новые).
- **Зависимости:** `TASK-02`, `TASK-04`.
- **Критерии завершения:** 100% правил из 27 файлов `app/validations/*.ts` покрыты unit-тестами в `test/core/validators/`.
- **Приоритет:** `HIGH`.

---

### `TASK-41`: Унификация табличных сторов, поиска с дебаунсом и `FilterSheet` (`filtersToParams`)
- **Название:** Стандартизация фильтрации, пагинации и сброса страницы на `1` во всех списках.
- **Подробное описание:**
  1. Проверить и расширить `PaginatedListNotifier` (`lib/core/pagination/paginated_list_notifier.dart`) и `filtersToParams` (`lib/core/utils/filters_to_params.dart`) так, чтобы любое изменение `search`, `filters`, `pageSize` или выбранного филиала `effectiveCenterId` автоматически сбрасывало `pageNumber` в `1` (как в `useTableStore.ts` и `usePagedTabQuery.ts`).
  2. Подключить счётчик активных фильтров (`activeFiltersCount`) на кнопке открытия `FilterSheet` во всех реестрах (`students`, `groups`, `cluster-groups`, `mentors`, `employees`, `candidates`, `salary`, `sms-logs`, `audit`).
- **Конкретные страницы, компоненты и функции:** `PaginatedListNotifier`, `FilterSheet`, `FilterChip`.
- **Какие API нужны:** Все пагинированные `GET`-запросы.
- **Затрагиваемые файлы Mobile:** `lib/core/pagination/paginated_list_notifier.dart`, `lib/shared/widgets/filter_sheet.dart`.
- **Зависимости:** `TASK-06`.
- **Критерии завершения:** Фильтры и поиск работают единообразно на всех списочных экранах.
- **Приоритет:** `HIGH`.

---

### `TASK-42`: Защита несохранённых данных (`AppFormLeaveGuard`) во всех формах создания и редактирования
- **Название:** Предотвращение случайной потери введённых данных при свайпе назад или смене филиала.
- **Подробное описание:**
  - Обернуть все полноэкранные формы (`/students/create`, `/students/:id/edit`, `/groups/create`, `/groups/:id/edit`, `/cluster-groups/create`, `/cluster-groups/:id/edit`, `/clusters/create`, `/clusters/:id/edit`, `/mentors/create`, `/mentors/:id/edit`, `/employees/create`, `/employees/:id/edit`, `/candidates/create`, `/centers/create`, `/centers/:id/edit`, `/settings/printers`, `/settings/sms-logs/new`) в `AppFormLeaveGuard` с отслеживанием `isDirty`.
- **Конкретные страницы, компоненты и функции:** `AppFormLeaveGuard`.
- **Какие API нужны:** Не требуется.
- **Затрагиваемые файлы Mobile:** `lib/shared/widgets/form_leave_guard.dart` и 17 экранов форм.
- **Зависимости:** `TASK-09`.
- **Критерии завершения:** При попытке закрыть изменённую форму системной кнопкой/жестом «Назад» выводится диалог подтверждения.
- **Приоритет:** `MEDIUM`.

---

## Этап 9. Обработка ошибок, загрузки и пустых состояний

### `TASK-43`: Скелетоны загрузки, пустые состояния и обработка `403/404` (`isNotFoundError`)
- **Название:** Внедрение единых состояний `Loading`, `Empty`, `NotFound` и `Error + Retry` на каждом из 53 маршрутов.
- **Подробное описание:**
  1. На всех детальных страницах (`:id`) проверять `isNotFoundError(error)` (HTTP `403` или `404`): показывать аккуратное состояние «Запись не найдена или недоступна» с кнопкой возврата к списку вместо экрана сбоя сервера.
  2. На всех списочных экранах разделять два типа пустых состояний (`AppEmptyState`): «В разделе пока нет данных» (с кнопкой создания, если есть право) и «По вашему запросу/фильтрам ничего не найдено» (с кнопкой «Сбросить фильтры»).
  3. На всех экранах с графиками, карточками и таблицами использовать `AppSkeleton` во время первичной загрузки и `RefreshIndicator` для pull-to-refresh.
- **Конкретные страницы, компоненты и функции:** `AppEmptyState`, `AppErrorView`, `AppSkeleton`, `isNotFoundError`.
- **Какие API нужны:** Все `GET`-запросы.
- **Затрагиваемые файлы Mobile:** `lib/shared/ui/app_empty_state.dart`, `lib/shared/ui/app_error_view.dart`, все экраны модулей.
- **Зависимости:** `TASK-01`.
- **Критерии завершения:** Ни один экран не показывает «голый» `CircularProgressIndicator` без структуры или необработанное исключение при `403`/`404`/отсутствии сети.
- **Приоритет:** `HIGH`.

---

### `TASK-44`: Блокировка мутаций в режиме `isReadOnly` (приостановленная подписка филиала)
- **Название:** Сквозная защита всех кнопок создания, редактирования, удаления и оплаты при `isReadOnly == true`.
- **Подробное описание:**
  - Создать хелпер/виджет-обёртку `ReadOnlyGuard` (или расширить проверку прав `ref.canPerform(action)`), которая возвращает `false` для всех мутирующих действий, если `isReadOnlyProvider == true` (кроме действий `SuperAdmin` по возобновлению подписки и публичной анкеты `/create/candidate/:centerId`).
- **Конкретные страницы, компоненты и функции:** `isReadOnlyProvider`, `SubscriptionStatusBanner`, все кнопки CRUD и оплат.
- **Какие API нужны:** `GET /subscription/status` и перехват `402 SUBSCRIPTION_SUSPENDED`.
- **Затрагиваемые файлы Mobile:** `lib/core/subscription/subscription_controller.dart`, `lib/core/permissions/permissions.dart`.
- **Зависимости:** `TASK-06`.
- **Критерии завершения:** При приостановке подписки филиала интерфейс переходит в режим чтения с информативным баннером.
- **Приоритет:** `HIGH`.

---

## Этап 10. Адаптация интерфейса под мобильные устройства

### `TASK-45`: Мобильная адаптация широких таблиц, матриц журнала, табеля и расписания
- **Название:** UX-оптимизация сложных десктопных сеток (`DataTable`, `JournalGrid`, `TimesheetGrid`, `TimelineGrid`) под экраны смартфонов.
- **Подробное описание:**
  1. **Замена широких `DataTable` на информативные мобильные карточки (`MobileEntityCard`):**
     - В реестрах студентов, менторов, сотрудников, кандидатов, транзакций, ведомостей зарплаты и контроля кассы использовать компактные карточки с ключевыми полями, статусными бейджами и контекстным меню быстрых действий (`showModalBottomSheet`).
  2. **Двухрежимные матричные экраны (Журнал и Табель):**
     - По умолчанию открывать мобильный **Дневной режим / Режим списка карточек**, где все действия выполняются крупными тап-кнопками одной рукой.
     - В **Месячном режиме** использовать синхронизированный `CustomScrollView` / двумерную таблицу с закреплённой левой колонкой ФИО (`140px`) и горизонтальным скроллом дат.
  3. **Таймлайн расписания (`/dashboard/schedule`):**
     - Добавить переключение между горизонтальным таймлайном аудиторий и вертикальным списком карточек аудиторий со свободными/занятыми слотами.
- **Конкретные страницы, компоненты и функции:** `GroupJournalScreen`, `TimesheetScreen`, `DashboardScheduleTab`, все списочные экраны.
- **Какие API нужны:** Не требуется.
- **Затрагиваемые файлы Mobile:** Презентационный слой всех модулей.
- **Зависимости:** `TASK-12`, `TASK-19`, `TASK-23`.
- **Критерии завершения:** Отсутствие ошибок `RenderFlex overflowed` на экранах шириной от `320px` (iPhone SE) до планшетов.
- **Приоритет:** `HIGH`.

---

### `TASK-46`: Оптимизация мобильных форм, клавиатуры и сложных модальных окон (`SalaryDetailModal`)
- **Название:** Адаптация многосоставных модальных окон и форм под мобильный ввод.
- **Подробное описание:**
  1. Все сложные модальные окна Web (`SalaryDetailModal` из 29 подкомпонентов, `ContractFormModal`, `SetLessonDatesModal`, `SmsCampaignComposer`) реализовать как полноэкранные модальные страницы (`fullscreenDialog: true`) или многошаговые `DraggableScrollableSheet` с учётом `MediaQuery.viewInsetsOf(context).bottom`.
  2. Настроить правильные `TextInputType` (`phone`, `numberWithOptions(decimal: true)`, `emailAddress`), `TextInputAction.next` и скрытие клавиатуры по тапу вне поля.
- **Конкретные страницы, компоненты и функции:** Все формы и модальные листы.
- **Какие API нужны:** Не требуется.
- **Затрагиваемые файлы Mobile:** Все виджеты форм и модальных окон.
- **Зависимости:** `TASK-09`.
- **Критерии завершения:** Все поля ввода доступны при открытой экранной клавиатуре без перекрытия кнопок «Сохранить».
- **Приоритет:** `HIGH`.

---

## Этап 11. Проверка прав доступа для всех 6 ролей

### `TASK-47`: Верификация ролевых сценариев и ограничений для `SuperAdmin`, `Manager` и `Admin`
- **Название:** Сквозной аудит прав персонала и кассира во всех модулях Mobile.
- **Подробное описание:**
  1. Проверить работу `SuperAdmin`: доступность SaaS-разделов (`/centers/*`, `/billing`, `/sms-logs/*`, `/background-jobs`), переключение филиала через `CenterSwitcher`, запрет редактирования/удаления строки `SuperAdmin` в `/employees`.
  2. Проверить работу `Manager`: полный доступ к `/finance/salary`, `/finance/salary/month-close`, `/cash-control`, договорам сотрудников/менторов (`EMPLOYEES_CONTRACT`), редактированию прошлого с причиной (`SCHEDULE_EDIT_PAST`), отключению кассовых SMS (`SMS_CASH_DESK_DISABLE`), журналам `/settings/audit`, `/settings/login-log`, `/settings/export-logs`.
  3. Проверить ограничения `Admin` (кассира): скрытие и блокировка `/finance/salary`, `/cash-control`, договоров, журналов аудита/входов/выгрузок, запрет выбора прошлых дат в расписании и уроках, запрет отключения кассовых SMS-шаблонов, соблюдение `ROLE_RANK` в `/employees`.
- **Конкретные страницы, компоненты и функции:** Все маршруты и действия персонала.
- **Какие API нужны:** Все API персонала.
- **Затрагиваемые файлы Mobile:** `lib/core/permissions/*`, `lib/core/router/*`, экраны модулей.
- **Зависимости:** `TASK-07`, `TASK-08`, `TASK-11`..`TASK-32`.
- **Критерии завершения:** Ни одно действие или экран, закрытые для `Admin` или `Manager` в Web, не доступны им в Mobile.
- **Приоритет:** `CRITICAL`.

---

### `TASK-48`: Верификация ролевых сценариев и ограничений для `Mentor`, `Student` и `User`
- **Название:** Сквозной аудит кабинета преподавателя, кабинета студента и базовой роли `User`.
- **Подробное описание:**
  1. Проверить работу `Mentor`:
     - В `/profile` рендерится `MentorDashboard` + сводка зарплаты; работают `/my-salary`, `/my-salary/:id` и `/notifications` (`/MyNotifications`).
     - В `/groups/:id` и `/cluster-groups/:id` скрыты статусы оплат и скидки студентов (`!can(GROUPS_VIEW_STUDENT_DETAILS)`), но видны причины ухода (`GROUPS_VIEW_LEFT_REASON`).
     - В журнале доступно редактирование оценок/явки/ДЗ, но скрыта замена ментора урока (`!can(JOURNAL_LESSON_MENTOR)`) и запрещены прошлые даты (`!can(SCHEDULE_EDIT_PAST)`).
     - В `/students/:id` скрыты кошелёк, оплаты, транзакции, SMS и аудит (`showFinance = false`).
  2. Проверить работу `Student`:
     - В `/profile` рендерится `StudentSelfProfile` (`StudentOverview` со своим кошельком, оплатами и группами).
     - В `/groups/:id`, `/cluster-groups/:id` и журналах включён строгий режим чтения, скрыты причины ухода одногруппников и замаскированы чужие номера телефонов (`hidePhoneNumber`).
     - Попытка открыть чужой `/students/:id` перенаправляет на `/profile`.
  3. Проверить работу `User`: доступ только к `/profile` и публичным маршрутам.
- **Конкретные страницы, компоненты и функции:** `/profile`, `/groups/*`, `/cluster-groups/*`, `/students/:id`, `/my-salary/*`, `/notifications`.
- **Какие API нужны:** API ментора и студента.
- **Затрагиваемые файлы Mobile:** Экраны профиля, групп, журнала и студента.
- **Зависимости:** `TASK-07`, `TASK-10`, `TASK-11`, `TASK-12`, `TASK-13`, `TASK-15`, `TASK-26`, `TASK-28`.
- **Критерии завершения:** 100% соответствие видимости данных и разрешённых действий для `Mentor`, `Student` и `User`.
- **Приоритет:** `CRITICAL`.

---

## Этап 12. Тестирование и проверка функционального соответствия Web-версии

### `TASK-49`: Написание Unit- и Widget-тестов для всех репозиториев, валидаторов, прав и ключевых экранов
- **Название:** Расширение тестового покрытия `test/` с 8 до полного набора модульных и компонентных тестов.
- **Подробное описание:**
  1. Unit-тесты всех 37 репозиториев (проверка HTTP-методов, путей, query-параметров, заголовка `Idempotency-Key` и десериализации DTO).
  2. Unit-тесты всех 27 модулей валидации (`test/core/validators/`).
  3. Unit-тесты матрицы прав `AppAction` (98 действий), `canManageRole`, `getEmployeeRowAccess` и `canAccessPath` (59 маршрутов).
  4. Unit-тесты утилит `date.dart` (таймзона Душанбе `UTC+5`), `sms_segment.dart`, `phone.dart` (`hidePhoneNumber`).
  5. Widget-тесты ключевых экранов и модальных окон (авторизация, восстановление пароля, список и карточка студента, пополнение кошелька, журнал группы, табель, контроль кассы).
- **Конкретные страницы, компоненты и функции:** Папка `test/`.
- **Какие API нужны:** Моки `Dio` / `HttpClientAdapter`.
- **Затрагиваемые файлы Mobile:** `test/**/*_test.dart`.
- **Зависимости:** `TASK-01`..`TASK-48`.
- **Критерии завершения:** `flutter analyze` — 0 предупреждений/ошибок; `flutter test` — 100% зелёные тесты.
- **Приоритет:** `HIGH`.

---

### `TASK-50`: Финальная приёмочная проверка по чек-листу `IMPLEMENTATION_CHECKLIST.md`
- **Название:** Построчная сверка готового мобильного приложения с Production Web-версией.
- **Подробное описание:**
  - Пройти все пункты `docs/IMPLEMENTATION_CHECKLIST.md` под тестовыми учётными записями всех 6 ролей (`SuperAdmin`, `Manager`, `Admin`, `Mentor`, `Student`, `User`), проверить работу на всех 3 языках (`ru`, `tg`, `en`) и обеих темах (`Light`, `Dark`).
- **Конкретные страницы, компоненты и функции:** Все приложение `nizom-crm-mobile`.
- **Какие API нужны:** Все 248 API.
- **Затрагиваемые файлы Mobile:** `docs/IMPLEMENTATION_CHECKLIST.md`.
- **Зависимости:** `TASK-49`.
- **Критерии завершения:** Все чекбоксы в `docs/IMPLEMENTATION_CHECKLIST.md` закрыты и подтверждены.
- **Приоритет:** `HIGH`.

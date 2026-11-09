# Полный технический аудит Nizom CRM Mobile (`nizom-crm-mobile`)

> **Аудируемый репозиторий:** `C:\Users\admin\Desktop\nizom\nizom-crm-mobile`
> Все выводы и метрики ниже основаны на прямой проверке исходного кода (`pubspec.yaml`, `l10n.yaml`, `analysis_options.yaml`, всех 98 файлов `.dart` в `lib/`, 8 тестовых файлов в `test/` и скриптов в `tool/`).

---

## 1. Сводная статистика Mobile-проекта

| Метрика | Значение | Детализация по коду |
|---|---|---|
| **Flutter / Dart SDK** | `^3.13.7` | `pubspec.yaml` |
| **Всего `.dart` файлов в `lib/`** | **98** | `main.dart`, `app.dart` (2), `core/` (26), `features/` (34), `shared/` (32), `l10n/` (4 generated) |
| **Файлы локализации (`.arb`)** | **3** | `app_ru.arb` (шаблон), `app_en.arb`, `app_tg.arb` — по **75 ключей** в каждом |
| **Файлы тестов в `test/`** | **8** | **23 теста** (unit + widget) |
| **Скрипты в `tool/`** | **2** | `sync_permissions.py`, `generate_brand_assets.py` |
| **Маршруты в `app_router.dart`** | **7** | `/splash`, `/login`, `/`, `/groups`, `/groups/:id`, `/students` (заглушка), `/profile` |
| **Экраны (`screens/*.dart`)** | **7** | 1 `DONE` (`SplashScreen`), 5 `PARTIAL` (`LoginScreen`, `HomeScreen`, `GroupsScreen`, `GroupDetailScreen`, `ProfileScreen`), 1 `MISSING/STUB` (`ModulePlaceholderScreen`) |
| **Общие виджеты (`lib/shared/widgets/`)** | **28** | Все 28 виджетов реализованы (`DONE`), из них 4 подготовлены под будущие экраны (`AppSelect`, `FilterSheet`, `FormSection`, `MetricCard`/`KpiRow`) |
| **Подключённые API-эндпоинты** | **5** | В 4 репозиториях (`AuthRepository`, `UserRepository`, `CoursesRepository`, `GroupsRepository`) |

---

## 2. Технологический стек и архитектура

### 2.1. Зависимости (`pubspec.yaml`)

| Категория | Пакет | Версия | Назначение в проекте |
|---|---|---|---|
| UI & L10n | `flutter`, `flutter_localizations` | SDK | Базовый фреймворк, делегаты локализации (`ru`, `en`, `tg`) |
| Управление состоянием | `flutter_riverpod` | `^2.6.1` | `Provider`, `NotifierProvider`, `AsyncNotifierProvider`, `FutureProvider.autoDispose.family` |
| Навигация | `go_router` | `^14.6.2` | Декларативный роутинг, `ShellRoute` с нижней панелью, `redirect` для проверки авторизации и ролей |
| HTTP-клиент | `dio` | `^5.7.0` | Единый клиент (`dioProvider` + `publicDioProvider`) с `AuthInterceptor` |
| Безопасное хранилище | `flutter_secure_storage` | `^9.2.2` | Хранение JWT-токена (`auth_token`) в Keystore / Keychain |
| Локальные настройки | `shared_preferences` | `^2.3.3` | Хранение выбранного языка (`locale`) и темы (`theme_mode`) |
| Кэширование изображений | `cached_network_image` | `^3.4.1` | Загрузка и дисковый кэш изображений с сервера в `AppNetworkImage` |
| Форматирование | `intl` | `any` (SDK) | Форматирование дат и сумм |
| Линтинг и тесты | `flutter_test`, `flutter_lints` | `^6.0.0` | Статический анализ и модульные/виджет-тесты |

### 2.2. Архитектура и слои приложения

Проект построен по **Feature-first Clean Architecture** без кодогенерации моделей (`build_runner` и `freezed` не используются — все модели имеют ручные фабрики `fromJson`):

```text
Screen (ConsumerWidget / ConsumerStatefulWidget)
  ↓ watch / read
Provider (Riverpod Notifier / AsyncNotifier / FutureProvider)
  ↓ вызывает
Repository (преобразует JSON ↔ Domain Models, перехватывает DioException → ApiException)
  ↓ HTTP-запрос
Dio Client (dioProvider с AuthInterceptor или publicDioProvider)
  ↓
Backend API (.NET 9)
```

### 2.3. Структура папок `lib/`

```text
lib/
├── main.dart                                # Точка входа, проверка Env.isConfigured, ProviderScope
├── app.dart                                 # NizomApp (MaterialApp.router, тема, локаль, фоллбэк tg)
├── core/
│   ├── auth/
│   │   ├── auth_controller.dart             # AsyncNotifier сессии (build, login, logout, handleUnauthorized)
│   │   ├── auth_session.dart                # AuthUser, AuthSession, парсер JWT parseJwt()
│   │   └── token_storage.dart               # Обёртка над FlutterSecureStorage с in-memory кэшем
│   ├── center/
│   │   └── selected_center_provider.dart    # Хранение выбранного филиала для SuperAdmin
│   ├── config/
│   │   └── env.dart                         # Чтение API_URL из --dart-define, сборка apiBaseUrl и fileUrl()
│   ├── enums/
│   │   ├── group_status_label.dart          # Локализованные лейблы и StatusTone для GroupStatus
│   │   ├── role_label.dart                  # Локализованные названия ролей Role
│   │   └── weekday.dart                     # Дни недели (1..7), парсинг строк/списков, короткие лейблы
│   ├── l10n/
│   │   └── app_locales.dart                 # Поддерживаемые локали (ru, en, tg) и _TajikFallbackDelegate
│   ├── navigation/
│   │   └── app_modules.dart                 # Конфигурация модулей нижней панели (Home, Groups, Students, Profile)
│   ├── network/
│   │   ├── api_exception.dart               # Единый класс ошибок ApiException + ApiErrorKind
│   │   ├── api_exception_l10n.dart          # Текстовые сообщения ошибок для UI
│   │   ├── auth_interceptor.dart            # Подстановка Bearer JWT и перехват 401
│   │   └── dio_client.dart                  # dioProvider и publicDioProvider
│   ├── permissions/
│   │   ├── app_action.dart                  # Сгенерированный enum AppAction (97 действий) + actionRoles
│   │   ├── permissions.dart                 # can(), canAccessPath(), routeRoles
│   │   └── role.dart                        # Enum Role (SuperAdmin, Admin, Manager, Mentor, Student, User)
│   ├── router/
│   │   └── app_router.dart                  # GoRouter, AppRoutes, redirect-гард
│   ├── settings/
│   │   └── settings_controller.dart         # Управление темой и языком через SharedPreferences
│   ├── theme/
│   │   ├── app_colors.dart                  # Палитра светлой/тёмной темы и ThemeExtension<AppColors>
│   │   ├── app_spacing.dart                 # 4dp сетка отступов, радиусов и минимальный тач-таргет 48dp
│   │   ├── app_theme.dart                   # Сборка ThemeData (Material 3)
│   │   ├── app_typography.dart              # Шрифтовая шкала (Manrope)
│   │   └── screen_insets.dart               # Отступ снизу под плавающую панель навигации
│   └── utils/
│       ├── date.dart                        # parseDate() и formatDate() (ДД.ММ.ГГГГ)
│       └── format.dart                      # formatTjs() (форматирование валюты "1 234 TJS")
├── l10n/
│   ├── app_ru.arb, app_en.arb, app_tg.arb   # Словари переводов (75 ключей)
│   └── app_localizations*.dart              # Сгенерированные файлы локализации
├── shared/
│   ├── models/
│   │   ├── api_response.dart                # ApiResponse<T> ({ statusCode, data, message })
│   │   └── paginated_response.dart          # PaginatedResponse<T> ({ pageNumber, pageSize, totalPages, totalRecords, data })
│   ├── pagination/
│   │   ├── paged_notifier.dart              # Базовый контроллер постраничной подгрузки PagedNotifier<T>
│   │   └── paged_state.dart                 # Состояние пагинации PagedState<T>
│   └── widgets/                             # 28 общих UI-компонентов дизайн-системы
└── features/
    ├── splash/                              # Экран загрузки при старте
    ├── auth/                                # Авторизация (LoginScreen, AuthRepository)
    ├── home/                                # Главный экран-хаб (HomeScreen, GreetingCard, ModuleLinks)
    ├── courses/                             # Справочник курсов для фильтра (CoursesRepository, CourseOption)
    ├── groups/                              # Эталонный модуль групп (список, фильтрация, карточка, детали)
    ├── profile/                             # Профиль пользователя и настройки темы/языка
    └── modules/                             # Экран-заглушка ModulePlaceholderScreen
```

---

## 3. Аудит реализованных механизмов ядра (`lib/core/` и `lib/shared/`)

### 3.1. Авторизация и хранение сессии (`DONE` с замечаниями)
- **`TokenStorage` (`lib/core/auth/token_storage.dart`):** использует `FlutterSecureStorage` (ключ `'auth_token'`) и кэширует прочитанный токен в оперативной памяти (`_cached`), чтобы `AuthInterceptor` не обращался к платформенному каналу при каждом запросе.
- **`parseJwt` (`lib/core/auth/auth_session.dart`):** декодирует payload JWT (base64Url), извлекает `role` (через `Role.fromClaim`), `exp`, `UserId`/`nameid`, `Fullname`/`name`, `email`, `CenterId`, `picture`. Корректно обрабатывает как строковые, так и списочные claims.
- **`AuthController` (`lib/core/auth/auth_controller.dart`):**
  - При старте приложения (`build()`) проверяет сохранённый токен и его срок действия (`session.isExpired`). Если токен истёк или повреждён — очищает хранилище и переводит в неавторизованное состояние.
  - `login()` отправляет запрос через `publicDioProvider`, валидирует полученный JWT, сохраняет его в `TokenStorage` и обновляет состояние.
  - `handleUnauthorized()` вызывается интерцептором при HTTP `401` и выполняет `logout()`.

### 3.2. Сетевой слой (`PARTIAL`)
- **Что работает:**
  - Два экземпляра `Dio`: `publicDioProvider` (для `/Account/login`) и `dioProvider` (с `AuthInterceptor`).
  - Конвертация `DioException` в типизированный `ApiException` с определением `ApiErrorKind` (`noConnection`, `unauthorized`, `forbidden`, `notFound`, `validation`, `tooManyRequests`, `subscriptionSuspended`, `server`, `unknown`).
- **Чего не хватает в сетевом слое:**
  1. Нет передачи заголовка `X-Center-Id` в `AuthInterceptor` при работе под `SuperAdmin` (на вебе `client.ts` автоматически добавляет `X-Center-Id: String(selectedCenterId)` во все запросы).
  2. Нет поддержки заголовка `Idempotency-Key` (обязателен для всех денежных мутаций).
  3. Нет перехвата `402 Payment Required` для глобального включения режима `isReadOnly` при приостановке подписки центра.
  4. Ошибки бэкенда возвращают `message` на таджикском языке и машинный код `code` (например `ACCOUNT_LOCKED_OUT`, `INVALID_CREDENTIALS`), но `api_exception_l10n.dart` выводит сырой `serverMessage` вместо маппинга `code` на локализованные строки `AppLocalizations`.

### 3.3. Навигация и система прав (`PARTIAL`)
- **Навигация (`app_router.dart`, `app_shell.dart`, `floating_nav_bar.dart`):**
  - Реализована плавающая нижняя панель `FloatingNavBar` с эффектом размытия (`BackdropFilter`) и поддержкой `SafeArea`.
  - Детальные экраны (например `/groups/:id`) открываются через `_rootNavigatorKey` поверх нижней панели.
- **Система прав (`app_action.dart`, `permissions.dart`):**
  - Есть скрипт синхронизации `tool/sync_permissions.py`.
  - В `app_action.dart` синхронизировано **97 из 98** действий Web-версии (отсутствует `SCHEDULE_EDIT_PAST`, а для `EMPLOYEES_CREATE`/`EDIT`/`DELETE` не добавлена роль `Admin`, появившаяся в свежей версии веба).
  - В `permissions.dart` в карте `routeRoles` прописаны только **2 маршрута** (`/students` и `/groups`) из **59 маршрутов** Web-версии.
  - Функция `canAccessPath` использует простую проверку префикса `path.startsWith('$pattern/')` без поддержки параметров `:id`, что при добавлении вложенных маршрутов с разными правами (например `/groups/:id/edit` против `/groups/:id/journal`) приведёт к некорректному сопоставлению.

### 3.4. Локализация (`ru`, `en`, `tg`) и Тема (`DONE`)
- Полная поддержка 3 языков (`ru` по умолчанию, `en`, `tg`) и 3 режимов темы (`light`, `dark`, `system`).
- Решена проблема отсутствия таджикской локали (`tg`) во встроенных делегатах Flutter: в `lib/core/l10n/app_locales.dart` реализован `_TajikFallbackDelegate`, который делегирует системные подписи Material/Cupertino (включая `showDatePicker`) русской локали `Locale('ru')`, а тексты самого приложения берёт из `AppLocalizationsTg`.

---

## 4. Состояние экранов и функциональных модулей

### 4.1. Детальный статус существующих экранов

| Экран | Маршрут | Статус | Что уже реализовано | Чего не хватает по сравнению с Web |
|---|---|---|---|---|
| `SplashScreen` | `/splash` | **DONE** | Отображает `BrandMark`, название приложения и индикатор загрузки на время проверки JWT. | Полностью готов. |
| `LoginScreen` | `/login` | **PARTIAL** | Ввод логина и пароля, переключатель видимости пароля, выбор языка (`ru`/`en`/`tg`), валидация пустых полей, вход через `POST /api/Account/login`. | Отсутствует ссылка «Забыли пароль?» и весь 3-шаговый флоу восстановления пароля по OTP (`/forgot-password`). Не локализуются коды ошибок бэкенда (`INVALID_CREDENTIALS`, `ACCOUNT_LOCKED_OUT`). |
| `HomeScreen` | `/` | **PARTIAL** | Карточка приветствия `GreetingCard` (аватар, ФИО, роль) и сетка быстрых ссылок `ModuleLinks` на доступные роли модули. | Нет переключателя филиала `CenterSwitcher` для `SuperAdmin`, нет колокольчика уведомлений `NotificationBell` с бейджем непрочитанных, нет индикатора подписки центра `SubscriptionStatusPill`, нет глобального поиска. |
| `GroupsScreen` | `/groups` | **PARTIAL** | Постраничный список карточек `GroupCard` (`GET /api/Group/paginated`), pull-to-refresh, бесконечный скролл (`PagedListView`), поиск с debounce 400 мс, фильтр по статусу группы (`GroupStatus`) и курсу (`GET /api/Course/simple`). | Нет фильтра по преподавателю (`MentorId`), нет кнопки создания группы (`/groups/create`), нет быстрых действий на карточке (редактировать, удалить, продлить, перейти в журнал). |
| `GroupDetailScreen` | `/groups/:id` | **PARTIAL** | Загрузка `GET /api/Group/{id}`, шапка с обложкой и статусом (`GroupHeader`), 4 инфо-панели (`GroupProgressPanel`, `GroupSchedulePanel`, `GroupStudentsPanel`, `GroupMentorPanel`), карточка дат и описания (`GroupPeriodCard`). | Отсутствуют: 1) Кнопка перехода в **Журнал группы** (`/groups/:id/journal`), 2) Таблица активных и отчисленных **студентов группы** со статусами оплаты и скидками, 3) Добавление, перевод, отчисление студентов и установка скидки, 4) Активация, продление, редактирование и удаление группы, 5) Лидерборд (`Leaderboard`) и история изменений (`AuditHistorySheet`). |
| `ProfileScreen` | `/profile` | **PARTIAL** | Загрузка `GET /api/User/me`, отображение `ProfileHeader`, карточки личных данных `ProfileDetailsCard`, карточка настроек языка и темы `SettingsCard`, выход из аккаунта с подтверждением (`showConfirmDialog`). | Отсутствуют: 1) Смена пароля (`ChangePasswordModal`), 2) Смена email по коду (`ChangeMailModal`), 3) Загрузка/смена фото профиля (`UpdateProfilePictureModal`), 4) **Ролевое содержимое профиля**: для `Student` — личный кабинет ученика (`StudentOverview`: кошелёк, оплаты, группы, ближайшие уроки, комментарии); для `Mentor` — дашборд преподавателя (`MentorDashboard` + `MentorSalaryAside`). |
| `ModulePlaceholderScreen` | `/students` | **MISSING (Заглушка)** | Отображает иконку стройки и текст «Скоро появится». | Полностью отсутствует функциональность модуля студентов. |

### 4.2. Полностью отсутствующие модули (`MISSING`)
В `lib/features/` на данный момент отсутствуют:
1. **Восстановление пароля** (`/forgot-password`) и **публичные маршруты** (`/create/candidate/:centerId`, `/r/:code`).
2. **Дашборд и аналитика** (`/dashboard/finance`, `/dashboard/payments`, `/dashboard/journal`, `/dashboard/lesson-plans`, `/dashboard/schedule`).
3. **Журнал посещаемости и оценок** (`/groups/:id/journal` и `/cluster-groups/:id/subgroups/:subgroupId/journal`).
4. **Студенты и Кошелёк** (`/students`, `/students/create`, `/students/:id`, `/students/:id/edit`, пополнение, возврат, сторно, печать чека, комментарии).
5. **Кластеры и Кластерные группы** (`/clusters/*`, `/cluster-groups/*`, управление подгруппами и календарём дат занятий).
6. **Преподаватели, Сотрудники, Договоры и Табель** (`/mentors/*`, `/employees/*`, `/timesheet`, зарплатные договоры `PayrollContracts` и графики работы).
7. **Курсы, Аудитории, Кандидаты** (`/courses` CRUD, `/auditoriums` CRUD, `/candidates` CRUD).
8. **Финансы, Зарплата и Контроль кассы** (`/finance/income`, `/finance/expenses`, `/finance/salary`, `/finance/salary/month-close`, `/my-salary`, `/my-salary/:id`, `/cash-control` со всеми 9 вкладками).
9. **Уведомления** (`/notifications` и колокольчик в шапке для `Mentor`, `Manager`, `SuperAdmin`).
10. **Настройки** (`/settings/subjects`, `/settings/printers`, `/settings/sms-templates`, `/settings/sms-logs`, `/settings/sms-logs/new`, `/settings/audit`, `/settings/login-log`, `/settings/export-logs`).
11. **SaaS-разделы `SuperAdmin`** (`/centers/*`, `/centers/demo`, `/billing`, `/sms-logs`, `/sms-logs/new`, `/background-jobs`, переключатель филиала `CenterSwitcher`).

---

## 5. Реализованные API-интеграции в Mobile

На текущий момент в мобильном проекте реализовано **5 API-вызовов** из **249** существующих в Web-версии (~**2.0%** покрытия API):

| № | Файл репозитория | Метод и путь в Mobile | Соответствие Web (`app/api/*.ts`) | Статус |
|---:|---|---|---|---|
| 1 | `lib/features/auth/data/auth_repository.dart` | `POST /Account/login` | `authApi.login` (`POST /Account/login`) | `DONE` |
| 2 | `lib/features/profile/data/user_repository.dart` | `GET /User/me` | `authApi.getMe` (`GET /User/me`) | `DONE` |
| 3 | `lib/features/courses/data/courses_repository.dart` | `GET /Course/simple` | `coursesApi.getSimpleList` (`GET /Course/simple`) | `PARTIAL` (не передаёт `centerId` и не сбрасывается при смене центра/сессии) |
| 4 | `lib/features/groups/data/groups_repository.dart` | `GET /Group/paginated` | `groupsApi.getAll` (`GET /Group/paginated`) | `DONE` |
| 5 | `lib/features/groups/data/groups_repository.dart` | `GET /Group/{id}` | `groupsApi.getById` (`GET /Group/{id}`) | `PARTIAL` (модель `Group` не парсит список студентов группы и поля расписания для редактирования) |

---

## 6. Обнаруженные ошибки, технический долг и архитектурные ограничения

1. **Утечка кеша между сессиями и филиалами (`courseOptionsProvider` и `selectedCenterIdProvider`):**
   - `courseOptionsProvider` (`lib/features/courses/presentation/providers/course_options_provider.dart`) объявлен как `FutureProvider` без `autoDispose` и без зависимости от `authControllerProvider` и `centerIdFilterProvider`. При выходе из аккаунта и входе под другим пользователем (или при переключении центра `SuperAdmin`) фильтр курсов продолжает показывать старые данные.
   - `AuthController.logout()` не сбрасывает `selectedCenterIdProvider`.

2. **Отсутствие заголовка `X-Center-Id` в `AuthInterceptor`:**
   - В `lib/core/network/auth_interceptor.dart` подставляется только `Authorization: Bearer <token>`. В отличие от Web (`app/lib/client.ts`), заголовок `X-Center-Id` для `SuperAdmin` не отправляется, из-за чего большинство эндпоинтов бэкенда не будут фильтроваться по выбранному центру.

3. **Отображение нелокализованных ошибок бэкенда на таджикском языке (`lib/core/network/api_exception_l10n.dart`):**
   - Метод `ApiExceptionMessage.message(l10n)` возвращает `serverMessage` напрямую, если он не пуст, игнорируя выбранный язык интерфейса (`ru`/`en`) и машинный код ошибки `code` (`ACCOUNT_LOCKED_OUT`, `PAYROLL_LOCKED`, `INSUFFICIENT_BALANCE` и др.).

4. **Отсутствие перевода времени в часовой пояс Душанбе (`UTC+5`) (`lib/core/utils/date.dart`):**
   - Функция `parseDate` вызывает `DateTime.tryParse(value)` без перевода UTC-дат к `UTC+5` (Душанбе). Для вечерних UTC-таймстампов (например `2026-06-11T20:00:00Z`) `formatDate` покажет вчерашнюю дату по UTC вместо `12.06.2026` по Душанбе.

5. **Устаревшая синхронизация прав (`lib/core/permissions/app_action.dart`, `permissions.dart`, `tool/sync_permissions.py`):**
   - Скрипт `tool/sync_permissions.py` по умолчанию ищет `../nizom-frontend` вместо `../nizom-crm`.
   - Отсутствует `AppAction.scheduleEditPast`, устарели права `Admin` на `employeesCreate`/`Edit`/`Delete`, отсутствуют функции ранга ролей `canManageRole` и `getEmployeeRowAccess`.
   - Алгоритм `canAccessPath` в `permissions.dart` не поддерживает динамические сегменты `:id` в шаблонах маршрутов.

6. **Неподключённый шрифт `Manrope` (`pubspec.yaml` и `app_typography.dart`):**
   - В `AppTypography` указан `fontFamily = 'Manrope'`, однако секция `fonts:` в `pubspec.yaml` закомментирована, а папка `assets/fonts/` отсутствует.

7. **Использование `NetworkImage` без кэша в `UserAvatar` (`lib/shared/widgets/user_avatar.dart`):**
   - В отличие от `AppNetworkImage`, виджет `UserAvatar` использует стандартный `NetworkImage` вместо `CachedNetworkImageProvider`.

8. **Ограничение нижней навигации для большого числа модулей (`app_modules.dart`):**
   - Плавающая панель `FloatingNavBar` рассчитана на 4–5 пунктов (`Home`, `Groups`, `Students`, `Profile`), а остальные разделы выводятся на `HomeScreen` через `ModuleLinks`. Для полноценной поддержки всех 20+ разделов CRM потребуется сгруппированный каталог модулей на `HomeScreen` (по аналогии с секциями сайдбара Web: Аналитика, Финансы, Персонал, Обучение, Настройки, Платформа) и глобальный поиск.

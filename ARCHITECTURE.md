# ARCHITECTURE.md — Nizom CRM Mobile

Версии пакетов не фиксируем в документе: брать актуальные с pub.dev и смотреть `pubspec.lock`.

## Стек (по умолчанию)

| Задача | Выбор | Почему |
|---|---|---|
| State | `flutter_riverpod` | проще тестировать, меньше шаблонного кода, чем Bloc |
| Навигация | `go_router` | декларативно, есть `redirect` для гейта по роли |
| HTTP | `dio` | интерцепторы (свежий access-токен, 401 → refresh и повтор), как axios на вебе |
| Модели | `freezed` + `json_serializable` во всех модулях (эталон `groups`); вручную только `JournalMonth` (значение, не ответ API), `VerifyOtpResult` (свой `toString` прячет токен) и `QueuedLesson` (очередь на телефоне) | `dart run build_runner build`; сгенерированные `*.freezed.dart` / `*.g.dart` коммитятся, CI проверяет свежесть; нестандартный разбор — читатели из `lib/core/utils/json_readers.dart` в `@JsonKey(fromJson: / readValue:)` |
| Токен | `flutter_secure_storage` | Keychain/Keystore |
| i18n | `flutter_localizations` + `gen-l10n` (ARB) | ru, en, tg |
| Даты/форматы | `intl` | |

Это рекомендация, не догма. Если выберем иначе, обновить таблицу.

## Переход на гайд команды

Решения владельца 2026-11-28 по `nizom-docs/mobile`. Строки делаются подряд от свежего `main`; связанные строки можно одним PR. Таблица стека выше и разделы ниже описывают то, что в коде сейчас; PR правит их вместе с кодом и отмечает здесь «готово».

| № | Что меняется | Статус |
|---|---|---|
| 1 | Навигация: `StatefulShellRoute`, вкладки помнят прокрутку и фильтры | готово |
| 2 | Иконки: `lucide_icons_flutter`, как на вебе; правило `tool/check_design.py` против `Icons.` вводится вместе с переходом | готово: все иконки `LucideIcons.*`, активная вкладка меню толще (`LucideIcons600`), правило `material-icon` в `check_design.py` |
| 3 | Вибро и длительности по `motion.dart` | готово (`AppMotion`, `AppHaptics`; анимаций, которых в приложении нет — плашка «Сохранить», вспышка клетки, подъём вкладки, — не добавляли) |
| 4 | PDF расчётного листка с бэка (`share_plus`, `open_filex`); `pdf` и `printing` уходят | готово (`share_plus`; `open_filex` не понадобился: файл уходит в «Поделиться», откуда его и открывают, и сохраняют) |
| 5 | Кодогенерация: `freezed`, `json_serializable`, `riverpod_generator`; эталон `groups` | частично: модели `groups` на `freezed` + `json_serializable`; `riverpod_generator` ждёт перехода на Riverpod 3 (генератор 2.6 работает на старом анализаторе, который не понимает синтаксис Dart 3.10+) |
| 6 | `freezed` в остальных модулях, по одному | готово (исключения: `JournalMonth`, `VerifyOtpResult`, `QueuedLesson`, см. «Модели» выше) |
| 7 | Списки: `infinite_scroll_pagination` и `skeletonizer` внутри общих виджетов | готово: `PagedListView` на `infinite_scroll_pagination` (страницы по-прежнему в `PagedNotifier`), первая загрузка списка с `placeholder:` рисует настоящую строку скелетоном (`AppSkeletonizer`); остальные экраны пока на `SkeletonTileList` |
| 8 | Черновик и офлайн-очередь журнала в `drift` (с переносом из SharedPreferences) | готово для очереди: `lib/core/database/app_database.dart` (таблица `queued_lessons`, ключ пользователь + урок), старая очередь из SharedPreferences переносится при первом чтении и только потом стирается. Черновик урока остаётся в памяти: по `DESIGN.md` он живёт, пока урок открыт, и сбрасывается с вопросом при уходе. `sqlite3_flutter_libs` не нужен: `sqlite3` 3.x собирает SQLite сам |
| 9 | Ошибки у пользователей: `sentry_flutter`, DSN через `--dart-define`, без личных данных | готово: `lib/core/monitoring/error_reporting.dart`; без `SENTRY_DSN` выключен; ни пользователя, ни запросов, ни скриншотов, ни нажатий, ни трассировки; ключ проекта даёт владелец |
| 10 | Шрифт Manrope, как в гайде; Onest запасным для таджикских букв | готово |

Не берём: `easy_localization` (остаётся `gen-l10n`), имена `Nz*` (остаётся `App*`), `swagger_parser` (пока ответы бэка разной формы), `toastification`, `smooth_sheets`, `flutter_animate` (свои общие виджеты), `very_good_analysis` (не выбран). `firebase_messaging` взят для push (Android; iOS позже).

## Структура

```
lib/
  main.dart
  app.dart                      # MaterialApp.router, тема, локали
  app/             app_shell.dart (нижнее меню и разделы), section_refresh.dart: сборка приложения, им можно знать фичи
  core/
    config/        env.dart                # API_URL, WEB_URL из --dart-define
    network/       dio_client.dart, auth_interceptor.dart, idempotency_interceptor.dart, api_exception.dart, file_download.dart (файл целиком, токен только своему серверу), server_file.dart (файл, который сервер собрал по запросу: Excel, PDF; имя из ответа)
    auth/          auth_controller.dart, auth_repository.dart (вход, refresh, выход), auth_session.dart (разбор JWT), auth_tokens.dart (пара токенов), auth_token_manager.dart (обновление токена), token_storage.dart
    permissions/   role.dart, permissions.dart (can), app_action.dart и route_roles.dart (генерирует tool/sync_permissions.py)
    router/        app_router.dart, splash_done.dart (заставка доиграла: до этого роутер держит её)
    theme/         app_theme.dart, app_colors.dart, app_typography.dart
    sound/         app_sound.dart (все звуки), app_sounds.dart (играет), sound_rules.dart (одно действие — один звук), sound_engine.dart (канал к SoundEngine.kt)
    enums/         статусы урока, группы, посещаемости, пол, тип урока (+ файл *_label.dart с лейблами)
    utils/         date.dart, format.dart
  l10n/            app_ru.arb, app_en.arb, app_tg.arb
  shared/
    widgets/       общие виджеты из DESIGN.md
    models/        PaginatedResponse<T>, ApiResponse<T>
  features/
    <module>/
      data/          <module>_repository.dart (dio, JSON → модели)
      domain/        модели: freezed + json_serializable (как в groups)
      presentation/
        providers/   Riverpod-провайдеры
        screens/     экраны
        widgets/     виджеты только этого модуля
```

## Слои и поток данных

`Screen → Provider (Riverpod) → Repository (dio) → backend`

Направление зависимостей: `features/` → `shared/` → `core/`. `core/` и `shared/` не импортируют `features/` (исключения: `core/router/app_router.dart` и папка `lib/app/`, которые собирают приложение из фич). Enum, который нужен лейблу из `core/enums/`, живёт в `core/enums/`, а не в фиче.

- Repository: HTTP через общий dio-клиент, конверт `{ data }` через `ApiEnvelope` (`dataObject` / `dataList` / `page`), JSON в модели, ошибки в `ApiException` (`guardApi`). Отдельного слоя `*_api.dart` нет.
- Provider: состояние экрана (`AsyncValue`: loading/data/error).
- Screen: только отображение и вызовы провайдера.

## Auth

1. Login → пара токенов (access 30 мин + refresh 30 дней, скользящий) → обе в `flutter_secure_storage` одной записью (`TokenStorage`). С 2026-12-07, `nizom-docs/api/auth.md`.
2. `AuthController` хранит пользователя и роль (из access-JWT). При запуске без сети: есть живой refresh — сразу в приложение, экран входа только когда обновить нечем.
3. Интерцептор dio подставляет access-токен, а если до конца меньше минуты — сначала обновляет пару (`AuthTokenManager`). Схема: заголовок `Authorization: Bearer <токен>` [Точно, `nizom-docs/overview/architecture.md` и `api/auth.md`]. Для денег (пополнение, возврат, отмена, ручная транзакция, выплата зарплаты) клиент добавляет ещё `Idempotency-Key`: см. `nizom-docs/api/idempotency.md`.
4. 401 → `POST /Account/refresh` (одно обновление на все параллельные запросы) → повтор запроса один раз. Ответ на refresh потерян (обрыв, таймаут) → тот же токен ещё до 2 раз в пределах 25 с (бэк в окне 30 с выдаёт новую пару); 409 → один повтор тем же токеном. На экран входа только при мёртвом refresh (401/400 на refresh, 409 после своего потерянного ответа, 409 без новой пары за ~30 с) или 401 со свежим токеном; нет сети или 429 — падает только этот запрос.
6. Резервная копия Android выключена (`allowBackup="false"` и `res/xml/data_extraction_rules.xml`): токены привязаны к ключу Keystore этого телефона, их копия на другом бесполезна и ломает хранилище. На новом телефоне человек входит заново.
5. Выход → `POST /Account/logout` в фоне, токены стираются сразу. «Выйти на всех устройствах» → `POST /Account/logout-all`. Смена пароля сохраняет новую пару из ответа.
7. Токен с истёкшим сроком проверять при старте приложения.

## Роли и навигация

- Роли: `SuperAdmin, Admin, Manager, Mentor, Student, User`.
- Источник правды: `permissions.ts` и `actions.ts` в `nizom-frontend`. Зеркало в `lib/core/permissions/` генерируется скриптом, см. «Права».
- `go_router.redirect`: не авторизован → `/login`; нет доступа к маршруту → `/`.
- Меню строится из конфига модулей с фильтром по правам, не `if (role == ...)` по экранам.

## Модули (по веб-маршрутам)

| Модуль | Содержание | Приоритет |
|---|---|---|
| auth | login, logout, смена языка | 1 |
| profile | свой профиль (Student/Mentor/…) | 1 |
| dashboard | главный экран по роли (персонал: `features/desk`, «Должники» с выбором месяца и Excel, ментор и студент: `features/home`, `features/student`) | 2 |
| schedule | расписание | 2 |
| journal | журнал посещаемости/оценок | 2 |
| groups | список, детали, журнал группы; у Admin и Manager создание и правка курсовой группы (`GroupFormSheet`) | 3 |
| students | список, карточка, кошелёк, платежи (персонал: список филиала, карточка, «Принять оплату», история кошелька — `features/students`) | 3 |
| student | приложение студента: главная (ближайший урок, кошелёк, «Что задали»), расписание, история кошелька (`features/student`) | 3 |
| payments / finance | доходы и расходы (список, ручной доход или расход), касса за день, отчёт за месяц, списания долгов, контроль кассы (`features/finance`); возврат и отмена операции кошелька — `features/students`; зарплата — позже | 4 |
| lesson-plans | планы занятий | 3 |
| mentors, employees | списки, карточки (ментор: вкладки «Работа», «Неделя», «Данные», «Зарплата», «Активность»; сотрудник: табель, последние входы), формы, фото, документ (открыть, загрузить); общие виджеты карточки человека, документ в `features/people` | 4 |
| salary | зарплата месяца (`features/salary`): закрытие месяца, карточка записи с вкладками «Расчёт», «Группы», «История», правка строки, премии, штрафы, авансы и свои строки (`SalaryCorrectionsRepository`; кому и за какой месяц — `PayrollTarget`), выплата, листок PDF, онлайн-чек | 4 |
| timesheet | табель месяца: «проверен», праздники, график и отметки сотрудника, дни учителя из журнала (`features/timesheet`) | 4 |
| reports | отчёты по каталогу сервера (`/api/Reports`): список по разделам с поиском, отчёт по ключу (период, фильтры, группировка, сортировка, столбцы, итоги, строки карточками, Excel и PDF через `share_plus`, сохранённые шаблоны), аналитика периода с прошлым, «Требует внимания»; столбцы и полосы-доли без пакета графиков (`features/reports`) | 4 |
| dashboard | вкладки дашборда веба, которых нет на главной: финансы центра (деньги по дням, оплата месяца, доход по курсам), динамика по месяцам, журнал за день, темы и задания за день, кабинеты за день (`features/dashboard`) | 4 |
| payroll_contracts | версии договора зарплаты ментора и сотрудника (список на карточке, шторка версии, составляющие) | 4 |
| candidates | заявки (анкеты кандидатов): список по статусам, звонок, смена статуса, создание; блок «Новые заявки» на главной Admin (`features/candidates`) | 4 |
| courses, auditoriums, subjects, unmarked | курсы (список с фильтрами статуса и длительности, карточка с доходом месяца и группами, форма), аудитории (список, карточка с занятостью дня, форма), предметы, не отмеченные уроки филиала с отметкой «проведён» пачкой (`features/courses`, `features/classrooms`, `features/subjects`, `features/unmarked`) | 4 |
| sms, settings | SMS-шаблоны, все SMS и рассылки, новая рассылка (`features/sms`); уведомления филиала, принтеры чеков и настройки чека (`features/settings`), язык филиала (`features/centers`) | 5 |
| audit | журналы только для чтения: история изменений по действиям (фильтр по сотруднику), журнал выгрузок, журнал входов (фильтры по сотруднику и IP), «История» одной записи из «⋯» карточки ученика, группы, ментора, сотрудника, курса, аудитории, кластера и группы кластера (`AuditHistorySheet`; Manager, SuperAdmin; `features/audit`) | 5 |
| clusters, cluster-groups | программы с подгруппами, их журнал (`features/clusters`): у ментора свои кластеры (вкладка); у Admin и Manager справочник кластеров (список, карточка, форма, меню предметов), все группы кластеров филиала (`/cohorts`), создание с подгруппами, правка группы и подгрупп (менторы, аудитория, даты), картинки кластера, группы и подгруппы (`PickedImageField`), запуск, ученики (добавить, перевести, «ушёл», вернуть) | 3 (cluster-groups), 5 (clusters) |
| activity | лента действий филиала (`GET /api/Activities/recent`, Admin, Manager, SuperAdmin; раздел «Ещё» → «Отчёты»): записи новые сверху, заголовок и описание как пришли с сервера (по-русски), тап ведёт на карточку ученика, группы или группы кластера (`features/activity`); чип «Тип события» (9 частых типов, сервер фильтрует по одному точному `type`) | 5 |
| complaints | жалобы клиентов с онлайн-чека (`GET /api/ReceiptComplaints`, Manager и SuperAdmin, Admin получает 403; раздел «Ещё» → «Деньги»): виды «Новые / Закрытые / Все», строка с текстом и статусом, карточка-шторка (текст, телефон с кнопкой звонка, операция, кто закрыл и что ответил); у открытой жалобы «Закрыть жалобу» (запись о том, что выяснили, `POST /ReceiptComplaints/{id}/resolve`); на экране контроля кассы под счётчиком «открытые жалобы» строка «Жалобы клиентов» в «Требует внимания» контроля кассы (`features/complaints`) | 5 |
| tasks | задачи сотрудникам (`/api/tasks`; на вебе экрана нет, вид по образцу других списков; проверяющие SuperAdmin, Admin, Manager из «Ещё», Mentor и User свои из профиля, «Мои задачи»): список с видами «Все / Мои / На проверке / Просрочены» и поиском, карточка (факты, описание, кнопки по очереди: исполнитель берёт в работу и сдаёт, проверяющий принимает или возвращает), комментарии, файлы (список, добавить, открыть через «Поделиться», удалить; `file_picker`), история, форма и «⋯» (изменить, отменить, удалить), переход с уведомления `Task` (`features/tasks`). Файлы при создании задачи пока не прикрепляются | 5 |
| cash-control, notifications | контроль кассы (Manager, `features/finance`: вкладки «Сводка / Операции / Отмены / SMS не дошли / Номера / Не платят / Ошибки списаний / Расходы», сводка нажимается), колокольчик (все роли) | 4–5 |
| my-salary | зарплата ментора | 4 |
| timesheet | табель | 5 |
| subscription | статус подписки своего центра (Admin, Manager): полоса на главной, когда подписка кончилась или мало SMS, шторка с датами и лимитами, режим «только чтение» до отказа сервера, лимит учеников в форме (`features/subscription`) | 5 |
| centers, billing, background-jobs | SuperAdmin | 5 |

Приоритеты предварительные и считаются по старой схеме. Актуальный порядок этапов: сначала общее ядро Student+Mentor (группы, журнал, профиль), затем роли. Подтвердить с командой, какие экраны реально нужны с телефона.

## Шаблон модуля

Новый модуль = копия структуры `features/<module>/` + строка в конфиге навигации + права + ключи l10n во всех трёх ARB + запись в ROADMAP. Один модуль: один PR.

## Ошибки

- Сетевые и серверные ошибки приводятся к `ApiException(message, statusCode)`.
- Экран всегда показывает `ErrorState` с «Повторить», а не пустоту.
- 403 показывает «нет прав», не «ошибка».

## Тестирование (минимум)

- Unit: парсинг моделей, форматтеры дат/денег, права.
- Widget: общие виджеты (кнопка, поле, статус-бейдж).
- Проверка вручную на телефоне: светлая/тёмная тема, 3 языка, loading/empty/error.

## Релиз

- Android: `applicationId` и подпись (keystore) не хранить в git. Сборка `flutter build appbundle`. Нужен аккаунт Google Play Console (разовый платёж, сумму проверить).
- **iOS: нужен Mac с Xcode и платный Apple Developer Program** [Точно, суммы проверить]. У команды Mac с Xcode есть, первая версия уже выкладывалась в App Store. Твоя машина на Windows, поэтому iOS-сборку и TestFlight делает коллега на Mac; договориться заранее, как он забирает код (git) и как передаёт сборки на проверку.
- Окружения (`dev`/`prod`) переключаются через `--dart-define=API_URL=...`.
- `WEB_URL` (`--dart-define`, необязательный, без `/` в конце): адрес веба для ссылки на анкету филиала («Заявки» → «Ссылка на анкету»). Не задан — кнопки нет, остальное работает. В сборку PR его передаёт секрет репозитория `WEB_URL`.
- Push: Firebase (`firebase_core`, `firebase_messaging`, `flutter_local_notifications`), Android готов (`lib/features/notifications/data/firebase_push_messaging.dart`, `presentation/providers/push_controller.dart`), устройство регистрируется в `POST /api/devices` (`nizom-docs/api/push.md`). `google-services.json` и `lib/firebase_options.dart` не секрет, лежат в git; серверного ключа в приложении нет. iOS (APNs) не сделан.
- Оффлайн и биометрия: пока не решено. Уточнить у команды, если нужны.

## Проверки риска (сделать рано)

- [x] Material/Cupertino локали для `tg` в `flutter_localizations` нет: сделано через запасной делегат `_TajikFallbackDelegate` в `lib/core/l10n/app_locales.dart` (системные тексты берутся из русской локали, свои тексты из `app_tg.arb`).
- [x] Схема авторизации API для мобилки: Bearer JWT (проверено 2026-11-08 по `nizom-docs`); пара access + refresh с 2026-12-07.
- [x] Mac/Xcode для iOS-сборки у команды есть.
- [x] Первая версия (со слов команды): сделана с нуля, получилась слабой, была только для роли Student. Исходники не нужны, пишем заново. Детальных причин провала нет, ориентир один: «главное, чтобы было удобно».
- [ ] Какие экраны из веба нужны с телефона по каждой роли.
- [x] Репозиторий мобилки перенесён из личного аккаунта в организацию `SmartWebGit` (ROADMAP, этап 7).


## Права (permissions)

- `lib/core/permissions/app_action.dart` генерируется из `nizom-frontend/app/config/actions.ts`: `python tool/sync_permissions.py ../nizom-frontend`. Руками не править.
- Enum называется `AppAction` (во Flutter уже есть виджет `Action`).
- Маршруты с ограничением ролей: `routeRoles` в `route_roles.dart` (зеркало `ROUTE_PERMISSIONS` веба). Файл генерирует тот же скрипт, руками не править; `permissions.dart` только читает его.
- Маршруты, которых нет на вебе (расписание ментора, кошелёк и комментарии студента): `mobileRouteRoles` в `mobile_route_roles.dart`, пишется руками. Если веб получил правило для того же пути, его правило важнее, а строку отсюда убирают (это проверяет `test/core/router/route_roles_coverage_test.dart`).
- Адреса экранов: `lib/core/navigation/app_routes.dart` (`AppRoutes`). Видимость модулей в нижней панели: `lib/core/navigation/app_modules.dart`. Новый модуль = пункт в `appModules` + маршрут в `app_router.dart` (+ `routeRoles` или `mobileRouteRoles`, если защищён).
- Экраны персонала без своей вкладки (2026-12-12): маршрут в `lib/app/staff_routes.dart` (`staffScreenRoutes`, открываются поверх меню; деньги филиала — рядом, в `staff_finance_routes.dart`) и строка в `moreEntries` (`lib/features/more/presentation/more_entries.dart`) с разделом вкладки «Ещё»; строка видна по `canAccessPath`.

## Эталонный модуль и общие кирпичи

- Эталон: `lib/features/groups` (список + детали). Новые модули копируют его структуру, свою не придумывать (таблица ниже).
- Пагинация: `PagedNotifier` (`lib/shared/pagination/`) + `PagedListView`; фильтры: `SearchField`, `FilterOptionChip`. После правки в карточке список просто `invalidate`: он перечитывает все загруженные страницы сразу (до 480 строк, по 96 в запросе), прокрутка остаётся. Число строк в заголовке — `page.shownTotal`, строки на экране — `page.shown`: когда новый фильтр не загрузился, там `null`, а не строки старого фильтра.
- Возврат в приложение после минуты: раздел на экране и открытые карточки перечисляет `refreshOnReturn` (`lib/app/section_refresh.dart`), списки узнают сами через `appReturnsProvider`. Новая карточка с данными — строка в `refreshOnReturn`.
- Поиск по имени в уже загруженном списке: `matchesSearch` (`lib/core/utils/search_text.dart`: любой регистр, ё = е, «гурух» находит «гурӯҳ»); текст, похожий на телефон, для сервера чистит `personSearchText`. Свой `toLowerCase().contains` не писать.
- Быстрые действия (главная, поиск): одно место `lib/features/desk/domain/quick_action.dart` — право, запись или нет, подпись; новое действие добавляется туда и в `run_quick_action.dart`.
- Экран попал в `moreEntries` — он сам находится и в поиске по всему (`search_pages.dart`).
- Нижнее меню: `AppNavBar` (полоса внизу, активный пункт поднят, пункты листаются свайпом); отступ под него даёт `context.screenPadding`.
- Детали открываются поверх панели (`parentNavigatorKey` корневого навигатора).
- Вкладки живут одновременно (`StatefulShellRoute` + `SectionPages`): помнят прокрутку, фильтры и открытые экраны. Движение: `SectionPosition` (одна позиция), `SectionDrag` (палец), `AppNavBar` (плашка). Тап по активной вкладке возвращает в начало раздела. Данные вкладки обновляет `refreshSection` (`lib/app/section_refresh.dart`): новый раздел с цифрами добавить туда.
- Группа, её журнал и группа кластера живут внутри панели, а панель на экране может быть только одна. Поэтому `push('/groups/5')` с экрана поверх панели (курс, неотмеченные уроки, SMS) роутер сам переводит на двойник без панели `/over/groups/5` (`lib/core/navigation/over_bar.dart`, маршруты `lib/app/group_routes.dart`); «Назад» возвращает на тот же экран. Новый внутренний экран раздела добавь в оба места.
- Когда экран поверх панели своё дело сделал (уведомления, расписание), он закрывается сам: `closeAndPush` (`lib/core/navigation/close_and_push.dart`), и группа открывается с панелью.
- Выбор центра SuperAdmin: `centerIdFilterProvider` (`lib/core/center/`), UI выбора центра пока нет.

### Где смотреть в эталоне `groups`

| Что делаем | Смотри как сделано |
|---|---|
| Модель из JSON | `lib/features/groups/domain/group.dart` |
| Enum + лейбл + цвет | `group_status.dart` и `lib/core/enums/group_status_label.dart` |
| Repository | `lib/features/groups/data/groups_repository.dart` |
| Список с пагинацией и фильтрами | `groups_list_provider.dart` (наследник `PagedNotifier`), `groups_filter_provider.dart`, `groups_screen.dart`, `PagedListView` |
| Карточка списка | `widgets/group_card.dart` |
| Фильтры (поиск, чипы) | `groups_filters_bar.dart`, `SearchField`, `FilterOptionChip` |
| Экран деталей | `group_detail_screen.dart` |
| Маршрут и права | `lib/core/router/app_router.dart`, `lib/core/permissions/permissions.dart`, `lib/core/permissions/route_roles.dart` (генерируется), `lib/core/navigation/app_modules.dart`; тест `test/core/router/route_roles_coverage_test.dart` требует решение по каждому маршруту |
| Тесты | `test/features/groups/`, `test/shared/paged_notifier_test.dart` |

### Структура нового модуля

```
lib/features/<модуль>/
  domain/        модели на freezed + json_serializable (образец: groups/domain/group.dart), enum
  data/          <модуль>_repository.dart (dio только здесь)
  presentation/
    providers/   фильтр, список (PagedNotifier), детали (FutureProvider.family)
    screens/     по одному экрану на файл
    widgets/     один виджет = один файл
```

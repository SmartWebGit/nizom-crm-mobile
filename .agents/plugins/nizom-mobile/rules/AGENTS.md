# Nizom CRM Mobile — Antigravity Workspace Rules

Источник правды по процессам и архитектуре — `CLAUDE.md` в корне репозитория (если что-то расходится, прав `CLAUDE.md`). Этот файл даёт компактную выжимку критичных правил и привязывает проект к инструментам Antigravity, чтобы не терять шаги на повторные чтения и исправления.

## 1. Окружение и соседние репозитории

- ОС владельца: Windows (PowerShell 5.1, без `&&`/`||`, использовать `;`). Доступны `flutter`, `dart`, `python`/`python3`, `gh`, `adb`.
- Соседние репозитории (только чтение, код туда не писать — задачи бэку только в `nizom-docs/tasks/`):
  - `../nizom-docs` (или `C:/Users/admin/Desktop/nizom/nizom-docs` при работе из worktree) — `api/<фича>.md`, `changes/`, `tasks/`, `mobile/`.
  - `../nizom-frontend` (или соседняя папка веба) — источник правды по ролям/правам (`app/config/permissions.ts`, `actions.ts`), бизнес-правилам и паритету контролов.
- Защита секретов: НИКОГДА не читать и не выводить `.env*`, `android/key.properties`, `*.jks`, `*.keystore`, `env/*.json` (кроме `env/example.json`). Хук `guard_secrets.py` блокирует это автоматически.

## 2. Инструменты Antigravity (используй по максимуму)

- **Dart/Flutter MCP (`flutter_dart-mcp-server`)**:
  - Для быстрого анализа изменённых файлов используй `analyze_files` / `lsp` вместо повторных долгих прогонов `flutter analyze`.
  - Если пакет (`material_ui`, `flutter_riverpod`, `go_router`, `freezed`, `drift`) ведёт себя неожиданно или нужно проверить точные параметры виджета — читай исходники нужной версии через `read_package_uris` / `rip_grep_packages`, а не угадывай!
  - Если запущено приложение, используй `dtd` + `hot_reload` / `hot_restart` / `get_runtime_errors` / `widget_inspector`.
- **Ревью перед PR / сдачей**: обязательно вызывай субагента `flutter-reviewer` через `invoke_subagent` для любых изменений в `lib/` или `test/`. Блокеры и «важно» исправляй до сдачи.
- **Проектные скиллы** (автоматически подключены из `.claude/skills` + этот плагин):
  - `build-screen` — сборка/редизайн экрана по `DESIGN.md` и вебу;
  - `api-sync` — сверка `nizom-docs/api/<фича>.md` с кодом;
  - `add-l10n` — добавление строк сразу в `app_ru.arb`, `app_en.arb`, `app_tg.arb` + `flutter gen-l10n`;
  - `check` — полный чек-лист проверок перед коммитом;
  - `pr-report` — описание PR (с таблицей паритета с вебом) и чек-лист для телефона;
  - `sync-prs` — вливание свежего `main` в открытые ветки PR;
  - `tg-review` — проверка таджикских строк с владельцем;
  - `flutter-fast-loop` — быстрый цикл правка → MCP-анализ → точечный тест → визуальная проверка.

## 3. Архитектура и жёсткие правила кода (чтобы проходить ревью и `check_design.py` с 1-го раза)

- **Слои**: `экран → провайдер → репозиторий → API`. Экран и виджет НИКОГДА не читают репозиторий (`*RepositoryProvider`) и `dio` напрямую — только через провайдер/контроллер (`[repository-in-view]`).
- **Длина файла и структура**: один виджет на файл, **файлы короче 300 строк** (`[file-length]`). Разрезай шаги форм и большие секции на отдельные виджеты в `features/<модуль>/presentation/widgets/`.
- **API и модели**: только через `ApiEnvelope` (`response.dataObject`, `dataList`, `page`) и `guardApi`. Не писать модели «на глаз» — сверять с `nizom-docs/api/<фича>.md`. После правки freezed/json_serializable моделей запускать `dart run build_runner build` и коммитить `*.freezed.dart` / `*.g.dart`.
- **Даты и время**: бэк отдаёт UTC, всё отображение и границы дня/месяца — по Душанбе (UTC+5) строго через `lib/core/utils/date.dart` (`parseDate`, `dushanbeNow`, `dushanbeToday`, `formatApiDate`).
- **Деньги**: формат только через `formatTjs` (`lib/core/utils/format.dart`). Все мутации денег — с `Idempotency-Key` (`createIdempotencyKey()` один раз на нажатие + `withIdempotencyKey(key)`).
- **Асинхронность**: `final messenger = ScaffoldMessenger.of(context);` и `l10n` брать **до** `await`; после `await` проверять `mounted` / `context.mounted`; блокировать двойное нажатие (`SheetSubmit` в шторках).
- **Права и маршруты**: новый маршрут регистрируется в `app_router.dart`, `routeRoles` / `mobileRouteRoles` / `mobileExtraRouteRoles` (`lib/core/permissions/`) и `app_modules.dart`. Мутирующие кнопки учитывают `can(role, AppAction.*)` и `isReadOnlyProvider`.
- **Роль `Parent`**: родителю доступны ТОЛЬКО `/api/parent/*`, `/api/notifications`, `/api/devices`, `/api/Account/refresh|logout|logout-all`. Все остальные CRM-эндпоинты (включая `GET /User/me`) дают `403`!

## 4. Дизайн-система (частые ловушки)

- Только токены `Theme.of(context).colorScheme`, `context.appColors`, `Theme.of(context).textTheme`, `AppSpacing.*`, `AppRadius.*`, `AppSizes.*`.
- Проверяй реальные геттеры `AppColors` (`primaryFill`, `primaryEdge`, `primaryText`, `primarySoft`, `success`, `warning`, `neutral`, `card`, `border`, `muted` — **нет** `colors.info` и `colors.surfaceMuted`!).
- Иконки: только `LucideIcons.*` / `LucideIcons600.*` (запрещены `Icons.*`).
- Общие виджеты: `AppButton`, `AppIconButton`, `AppBackButton` (без `onPressed` — используй `PopScope` для перехвата «Назад»), `AppIconSquare`, `AppTile`, `AppCard`, `AppTextField`, `AppSwitch`, `AppRefresh`, `SkeletonBox` (без `borderRadius`!), `SkeletonTileList`, `EmptyState`, `ErrorState`, `BlockErrorCard`, `showAppSheet` + `AppSheetFrame`, `showConfirmDialog`, `AppToast`.
- Запрещены в экранах/фичах: сырые цвета/размеры/отступы, градиенты, `BackdropFilter`, `Animated*`, `Hero`, `Duration`/`Curves` для анимаций (таймеры/debounce можно), сырые `showModalBottomSheet`/`AlertDialog`/`SnackBar`, ID/коды в текстах.
- Все видимые строки — через l10n сразу в `app_ru.arb`, `app_en.arb`, `app_tg.arb` (обращение на «вы», `maxLines` + `ellipsis` под длинный таджикский текст).

## 5. Паритет с вебом и обязательная проверка перед сдачей

- При работе с фичей сверяй контролы с вебом (`.claude/rules/web-parity.md`) и обновляй `docs/web-parity.md` (вычёркивай сделанное, записывай отложенное).
- Финальная проверка перед коммитом/PR:
  1. `dart format .` (хук `PostToolUse` форматирует файлы автоматически, но итоговый прогон обязателен)
  2. `flutter gen-l10n` (если менялись ARB)
  3. `flutter analyze --fatal-infos`
  4. `flutter test`
  5. `python tool/check_design.py --all` и `python tool/check_l10n.py` (и `python tool/check_sounds.py` при правке звуков)
  6. Ревью диффа через субагента `flutter-reviewer`.

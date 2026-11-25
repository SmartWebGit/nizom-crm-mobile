# Nizom CRM Mobile

Мобильное приложение Nizom CRM для учебного центра. Приложение поддерживает роли SuperAdmin, Admin, Manager, Mentor, Student и User и рассчитано на Android и iOS.

## Что включает

- авторизация и управление сессией
- профиль пользователя и роли
- главная панель по роли
- расписание и журнал
- группы и студенты
- платежи и финансовые операции
- уведомления и административные сценарии
- локализация: русский, английский, таджикский

## Технологический стек

- Flutter 3.47 (версия зафиксирована в CI)
- Dart SDK 3.13.7+
- Riverpod для state management
- go_router для навигации
- Dio для HTTP
- flutter_secure_storage и shared_preferences для хранилища
- flutter_localizations + ARB для локализации
- cached_network_image и flutter_svg для медиа/иконок

## Репозитории и зависимости

В этом проекте есть привязка к другим репозиториям команды:

- `nizom-frontend` — веб-часть, источник бизнес-логики и прав
- `nizom-backend` — API
- `nizom-docs` — документация по API, задачам и изменениям

Смотрите правила в `CLAUDE.md` и `ARCHITECTURE.md`.

## Требования

- Flutter 3.47.x (как в `.github/workflows/dart.yml`), Dart SDK 3.13.7+
- Android Studio / Xcode для сборки под платформы
- Подключённый Android/iOS девайс или эмулятор
- Доступ к API окружения разработки/продакшна

## Быстрый старт

1. Установите зависимости:

```bash
flutter pub get
```

2. Сгенерируйте локали после правок ARB:

```bash
flutter gen-l10n
```

3. Запустите приложение на подключённом устройстве:

```bash
flutter run --dart-define=API_URL=<dev-url>
```

> `API_URL` не хранится в git, передавайте его через окружение или командную строку.

## Полезные команды

```bash
flutter pub get
flutter analyze
flutter test
dart format .
flutter gen-l10n
flutter run --dart-define=API_URL=<dev-url>
flutter build appbundle --dart-define=API_URL=<prod-url>
```

## Синхронизация прав

Права приложения синхронизируются со встроенным веб-приложением:

```bash
python tool/sync_permissions.py ../nizom-frontend
```

## Структура проекта

```text
.
├── android/
├── ios/
├── assets/
├── docs/
├── lib/
│   ├── core/
│   ├── features/
│   ├── l10n/
│   ├── shared/
│   ├── app.dart
│   ├── main.dart
│   └── ...
├── test/
├── tool/
├── ARCHITECTURE.md
├── CLAUDE.md
├── DESIGN.md
├── ROADMAP.md
├── analysis_options.yaml
├── l10n.yaml
├── pubspec.yaml
├── README.md
└── ...
```

## Архитектура

Проект построен по feature-first подходу:

- `lib/features/<module>/data` — API и репозитории
- `lib/features/<module>/domain` — доменные модели
- `lib/features/<module>/presentation` — экраны, провайдеры и виджеты
- `lib/core` — общие конфиги, безопасность, навигация, тема и права
- `lib/shared` — повторно используемые компоненты

Основной поток:

```text
Screen → Provider → Repository → API → backend
```

Подробности: `ARCHITECTURE.md`.

## Документация

Для этого проекта важна документация по API и изменениям в бэкенде:

- `nizom-docs/api/<feature>.md` — текущее состояние API
- `nizom-docs/changes/YYYY-MM-DD-*.md` — изменения и breaking changes
- `nizom-docs/tasks/` — задачи между командами

Если API расходится с документом, сначала проверяйте документацию и затем создавайте задачу бэкенду, не скрывая расхождение.

## Проверки перед сдачей

Перед завершением задачи обязательно запускайте:

```bash
flutter analyze
flutter test
```

Также важно не забывать форматирование:

```bash
dart format .
```

## Политика по документации и секретам

- Документацию по API и задачам ведём только в `nizom-docs`.
- Никаких секретов, токенов, паролей, строк подключения и IP/портов в `nizom-docs`.
- Не хардкодите абсолютные пути; используйте относительные пути и окружение.

## Работа с Claude Code

Код пишет Claude в Claude Code, владелец ставит задачи, проверяет на телефоне и принимает PR. Основной режим: Claude Code локально в папке репозитория (Flutter установлен, проверки Claude гоняет сам). С телефона можно работать через claude.ai/code: там Flutter нет, `analyze` и `test` проверяет CI.

- Правила для Claude: `CLAUDE.md` (единственный источник), `AGENTS.md` отсылает туда же.
- Навык сборки экрана: `/build-screen <экран>` (`.claude/skills/build-screen/`).
- Правила UI-кода: `.claude/rules/design-system.md`.
- Общие разрешения Claude Code: `.claude/settings.json`; личные: `.claude/settings.local.json` (не в git).

## Ссылки

- `ARCHITECTURE.md` — архитектура проекта и принципы разработки
- `DESIGN.md` — дизайн-система и UI-компоненты
- `ROADMAP.md` — дорожная карта проекта
- `CLAUDE.md` — правила проекта и процесс работы с Claude Code
- `AGENTS.md` — указатель на правила для других ИИ-агентов

## Лицензия

Проект пока находится в активной разработке. Для точных условий лицензии проверьте файлы репозитория и настройки проекта.

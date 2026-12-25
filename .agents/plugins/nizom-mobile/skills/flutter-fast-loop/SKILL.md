---
name: flutter-fast-loop
description: Fast edit-verify-review workflow for Nizom CRM Mobile in Antigravity using flutter_dart-mcp-server (analyze_files, lsp, rip_grep_packages, hot_reload), targeted flutter test, flutter-reviewer subagent, and adb visual checks. Use when building features, fixing bugs, or iterating rapidly on Flutter code in this repo.
---

# Быстрый цикл разработки Flutter в Antigravity

Этот скилл ускоряет работу над `nizom-crm-mobile` в 3–5 раз за счёт нативных инструментов Antigravity (вместо повторных медленных прогонов всего `flutter analyze` и угадывания API пакетов).

## 1. До правок: не угадывай API и токены

- **API бэка**: проверь `../nizom-docs/api/<фича>.md` (или `C:/Users/admin/Desktop/nizom/nizom-docs/api/<фича>.md`).
- **Виджеты и токены проекта**: перед использованием незнакомого виджета из `lib/shared/widgets/` или геттера `AppColors` открой его определение через `read_file` (в один батч вместе с основными файлами фичи).
- **Внешние пакеты** (`material_ui`, `flutter_riverpod`, `go_router`, `drift`, `freezed`): вместо догадок вызывай `flutter_dart-mcp-server` → `rip_grep_packages` или `read_package_uris` (используя `call_mcp_tool` после чтения схемы из `C:\Users\admin\.gemini\antigravity\mcp\flutter_dart-mcp-server\`).

## 2. Во время правок: батчинг + авто-форматирование

- Группируй независимые `edit_file` / `write_file` в один ход.
- После каждой записи `.dart`-файла хук `PostToolUse` (`format_dart.py`) сам запустит `dart format` — вручную гонять формат на каждом шаге не нужно.
- Следи за лимитами сразу: **до 300 строк на файл**, один виджет на файл, **без** чтения `*RepositoryProvider` из экранов/виджетов (только через провайдер/контроллер).
- Новые строки интерфейса добавляй сразу в `app_ru.arb`, `app_en.arb`, `app_tg.arb` и запускай `flutter gen-l10n`.

## 3. Быстрая проверка (секунды вместо минут)

1. **Мгновенный анализ**: вызови `flutter_dart-mcp-server` → `analyze_files` (или `flutter analyze --no-pub`, если MCP не подключён к корню worktree).
2. **Мгновенные проектные скрипты**:
   `python tool/check_design.py --all; python tool/check_l10n.py`
   (при правке звуков также `python tool/check_sounds.py`).
3. **Точечные тесты фичи**:
   `flutter test --no-pub test/features/<модуль>/`
   (быстро: 5–15 секунд вместо полного прогона 2000+ тестов).

## 4. Живая проверка на телефоне / эмуляторе (если подключено устройство)

- Проверь подключённые устройства: `adb devices` (или скилл `android-device-hub`).
- Если приложение запущено с DTD: подключись через `flutter_dart-mcp-server` → `dtd` (`listDtdUris` → `connect`) и делай `hot_reload` / `get_runtime_errors` / `widget_inspector`.
- Для визуальной сверки в светлой/тёмной теме и на таджикском языке сними скриншот с устройства (`adb exec-out screencap -p > ...`) или прогони golden/widget-тесты на ширине 360 и `textScaler: 1.3`.

## 5. Финиш перед коммитом / PR

1. Запусти субагента `flutter-reviewer` через `invoke_subagent` (с `TypeName: "flutter-reviewer"`).
2. Исправь все блокеры и «важно».
3. Прогони полный `/check`: `dart format .`, `flutter analyze --fatal-infos`, `flutter test`, `python tool/check_design.py --all`, `python tool/check_l10n.py`.
4. Собери описание PR и чек-лист для телефона через скилл `pr-report`.

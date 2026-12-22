---
name: check
description: Runs the mandatory checks of Nizom CRM Mobile before a commit (dart format, flutter analyze, flutter test, the design and l10n scripts of tool/, generated code) and reports a short table. Use before every commit, before saying a task is done, or when asked to check the project.
---

# Проверка перед коммитом

Идея: «готово» говорим только после всех проверок из `CLAUDE.md` («Как мы работаем», п. 2). Этот навык гоняет их в правильном порядке и даёт короткий итог, чтобы ничего не забыть.

## Какой у нас режим

Выполни `flutter --version`.

- Команда работает (на ПК владельца и обычно в облаке): **режим с Flutter**, гоняем все проверки сами.
  Сверь версию с `flutter-version` в `.github/workflows/dart.yml`. Отстаёт (в облачном образе так бывает): `bash tool/install_flutter.sh`, потом `export PATH="$HOME/flutter-ci/flutter/bin:$PATH" CI=true`. Без этого проверки врут.
- Команды нет (облачное окружение без SDK): **режим без Flutter**, гоняем только оба скрипта из `tool/` (`check_design.py --all`, `check_l10n.py`). `flutter analyze` и `flutter test` проверит CI после пуша, `dart format .` сделает владелец. Скажи об этом в итоге прямо.

## Порядок (локально, из корня репозитория)

1. `dart format .` первым, потому что он меняет файлы, а остальные проверки должны видеть итоговый код.
2. Менялись ARB-файлы (`lib/l10n/*.arb`) или `analyze` ругается на `app_localizations`: сначала `flutter gen-l10n`. Сгенерированные файлы в git не лежат, так что это нормально.
3. `flutter analyze`: ноль замечаний, включая `info`.
4. `flutter test`: всё зелёное.
5. `python tool/check_design.py --all`: ноль замечаний. На Windows команда `python`, на Linux `python3`.
6. `python tool/check_l10n.py`: ключи в `app_ru`, `app_en`, `app_tg` совпадают.
7. Менялись модели на `freezed` / `json_serializable`: `dart run build_runner build`. Сгенерированные `*.freezed.dart` и `*.g.dart` лежат в git, и CI падает, если они не совпадают с моделью.
8. Менялся `tool/check_design.py` или его база: `python tool/test_check_design.py`. CI гоняет и эти тесты.
9. Менялись звуки (`tool/build_sounds.py`, `assets/sounds/`, `AppSound`, `app_haptics.dart`): `python tool/check_sounds.py`, а после правки самой проверки ещё `python tool/test_check_sounds.py`. CI гоняет оба.

Те же шаги и в том же виде гоняет CI (`.github/workflows/dart.yml`): `dart format --set-exit-if-changed`, `flutter analyze --fatal-infos`, оба скрипта из `tool/`. Не отформатированный файл тоже делает CI красным.

Не останавливайся на первой красной проверке: прогони остальные, чтобы показать всю картину сразу. Исправь причины и повтори ту проверку, которая упала. Исправление может сломать уже прошедшую, поэтому в конце прогони всё заново, если менял код.

## Что нельзя делать, чтобы «позеленело»

- Не глуши замечания через `// ignore:` и не правь `analysis_options.yaml`, чтобы убрать правило.
- Не удаляй и не пропускай (`skip:`) упавший тест. Тест красный: чини код или, если тест устарел, объясни почему и обнови его.
- Не ставь `// design-ok:` в `check_design.py` без причины. Исключение допустимо только с короткой причиной в той же строке.
- Не лечи красное изменением общих виджетов в `lib/shared/` ради одной фичи.

## Итог (коротко, в чат)

```
| Проверка                          | Результат |
|-----------------------------------|-----------|
| dart format .                     | ок (изменено файлов: N) |
| flutter analyze                   | ок / N замечаний |
| flutter test                      | ок (N тестов) / упало N |
| python tool/check_design.py --all | ок / N замечаний |
| python tool/check_l10n.py         | ок / не хватает ключей |
| build_runner (если менял модели)  | ок / сгенерированное обновлено |
| tool/test_check_design.py (если менял check_design) | ок / упало N |
| tool/check_sounds.py (если менял звуки) | ок / N замечаний |
```

Если что-то красное и ты не смог починить: покажи первые 5 строк ошибки и скажи, что предлагаешь. «Готово» не говори, пока всё не зелёное и (после пуша) не зелёный CI на PR.

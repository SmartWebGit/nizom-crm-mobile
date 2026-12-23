---
name: sync-prs
description: After a PR of Nizom CRM Mobile is merged, brings the other open PR branches up to date - merges fresh main into each, resolves the usual conflicts (pubspec, ARB, generated code, doc tables), runs the checks and pushes. Use when the owner says a PR was merged, when GitHub reports a PR as merged while others are open, or when a PR shows a conflict with main.
---

# Обновить ветки открытых PR после мёржа

Идея: PR серии делаются подряд, и после мёржа одного остальные отстают от `main` или конфликтуют с ним. Владелец не должен разбирать конфликты сам. Навык вливает свежий `main` в каждую открытую ветку, решает типовые конфликты по таблице, гоняет проверки и пушит. История не переписывается: только `git merge`, без rebase и force-push, поэтому ничьи коммиты не теряются.

## Шаги

1. Свежий `main`: `git fetch origin`.
2. Открытые PR:

   ```bash
   gh api 'repos/{owner}/{repo}/pulls?state=open' --jq '.[] | "\(.number) \(.head.ref) <- \(.base.ref) \(.head.repo.full_name) \(.user.login)"'
   ```

   Берём только ветки этого же репозитория (не форки) и только PR владельца или открытые Claude. О конфликте в чужой ветке пишем владельцу, саму ветку не трогаем.
3. Порядок: сначала PR с базой `main`, потом те, что стоят на других ветках серии (порядок мёржа написан в описании PR). Если база PR — ветка, которую уже смёржили, переведи PR на `main`:

   ```bash
   gh api -X PATCH 'repos/{owner}/{repo}/pulls/<номер>' -f base=main
   ```

4. Для каждой ветки:

   ```bash
   git switch <ветка> && git pull --ff-only
   git merge origin/main --no-edit
   ```

   Ветка уже содержит `main` («Already up to date») — переходи к следующей. Конфликтов нет — сразу шаг 6.
5. Конфликты. Список файлов: `git diff --name-only --diff-filter=U`. Решай по таблице. Если файл не подходит под таблицу или непонятно, чего хотела каждая сторона: `git merge --abort` (ветка вернётся как была) и вопрос владельцу.

   | Файл | Как решать |
   |---|---|
   | `pubspec.yaml` | пакеты обеих сторон (по алфавиту, как в файле); у одного пакета две версии — более новая. Потом `flutter pub get` |
   | `pubspec.lock` | руками не сливать: `git show origin/main:pubspec.lock > pubspec.lock`, потом `flutter pub get` пересоберёт его под `pubspec.yaml` |
   | `lib/l10n/app_*.arb` | ключи обеих сторон во всех трёх файлах, следить за запятыми. Потом `flutter gen-l10n` и `python3 tool/check_l10n.py` |
   | `*.g.dart`, `*.freezed.dart` | руками не сливать: взять любую сторону, потом `dart run build_runner build` |
   | `lib/core/permissions/route_roles.dart` | файл собирается из веба: `python3 tool/sync_permissions.py ../nizom-frontend`; веба нет — строки обеих сторон |
   | `tool/check_design_baseline.txt` | строки вида `правило путь число`: у одной и той же пары «правило путь» меньшее число, строка, которой нет у одной из сторон, уходит (база только уменьшается). Потом `python3 tool/check_design.py --all` |
   | таблицы и списки в `ARCHITECTURE.md`, `ROADMAP.md`, `AGENTS.md`, `DESIGN.md`, `docs/design/mentor/README.md` | строки обеих сторон; одна и та же строка с разным статусом — более новый факт (галочка, «готово») |
   | `CLAUDE.md`, `.claude/` | обе правки, если они о разном; если об одном и том же — вопрос владельцу |
   | код в `lib/`, `test/` | слить по смыслу, только когда ясны обе стороны (обе добавили импорт, параметр, строку в список). Иначе `git merge --abort` и вопрос владельцу |

   После правки маркеров не должно остаться: `grep -rn '^<<<<<<< \|^>>>>>>> ' lib test tool *.md *.yaml` ничего не находит.
6. Проверки как в `/check` (режим по `flutter --version`): `dart format .`, `flutter analyze`, `flutter test`, `python3 tool/check_design.py --all`, `python3 tool/check_l10n.py`. Красное, которого не было ни в `main`, ни в ветке до слияния, появилось из-за слияния: чини здесь же.
7. Завершить слияние и запушить:

   ```bash
   git add <решённые файлы> && git commit --no-edit
   git push
   ```

   Push отклонён (в ветке появились новые коммиты): `git pull --no-rebase`, снова проверки, снова `git push`.
8. Отчёт владельцу, по строке на PR:
   - «#93: main влит, конфликтов не было»;
   - «#94: main влит, в `pubspec.yaml` оставлены оба пакета»;
   - «#95: не тронут, конфликт в `journal_sheet.dart`: обе стороны меняли подпись кнопки, какую оставить?».
   CI после push проверит каждую ветку; красный CI чинится, как обычно.

## Не делай

- Этот навык PR не мёржит (когда можно мёржить, сказано в `CLAUDE.md`, п. 1). Прямой push в `main` не делай.
- Не делай rebase, `git push --force`, `git reset --hard` в ветке PR.
- Не решай конфликт целиком в пользу одной стороны (`--ours`, `--theirs`) в коде и документах: пропадёт чужая правка. Исключения — сгенерированные файлы и `pubspec.lock` из таблицы.
- Не трогай ветки без открытого PR и ветки из форков.

# AGENTS.md

Nizom CRM Mobile (Flutter, Android и iOS). Код в проекте пишет Claude в Claude Code. Этот файл нужен для совместимости: так другие ИИ-агенты находят правила проекта.

**Все правила в `CLAUDE.md`.** Здесь их не дублируем, чтобы не было двух версий правды.

| Что | Где |
|---|---|
| Процесс, ветки, PR, проверки, правила кода | `CLAUDE.md` |
| Как собрать экран | `.claude/skills/build-screen/SKILL.md` (`/build-screen <экран>`) |
| Все проверки перед коммитом | `.claude/skills/check/SKILL.md` (`/check`) |
| Сверка доки бэка с кодом фичи | `.claude/skills/api-sync/SKILL.md` (`/api-sync <фича>`) |
| Новая строка интерфейса в ru, en, tg | `.claude/skills/add-l10n/SKILL.md` (`/add-l10n`) |
| Ревью diff ветки перед PR | `.claude/agents/flutter-reviewer.md` (субагент `flutter-reviewer`) |
| Влить свежий `main` в ветки открытых PR после мёржа | `.claude/skills/sync-prs/SKILL.md` (`/sync-prs`) |
| Проверка таджикских текстов с владельцем | `.claude/skills/tg-review/SKILL.md` (`/tg-review`) |
| Описание PR и чек-лист для телефона | `.claude/skills/pr-report/SKILL.md` (`/pr-report`) |
| Итоги сессии: в память, в правила проекта, текст для личных инструкций владельца | `.claude/skills/wrap-up/SKILL.md` (`/wrap-up`, запускает владелец) |
| Правила UI-кода (токены, виджеты, движение) | `.claude/rules/design-system.md` |
| Дизайн-система | `DESIGN.md` (вид текстом, картинок нет), план по экранам `docs/design/mentor/README.md` |
| Архитектура и эталон модуля (`lib/features/groups`) | `ARCHITECTURE.md` |
| Порядок работ и чек-лист модуля | `ROADMAP.md` |
| API | `../nizom-docs/api/<фича>.md` |

Если этот файл и `CLAUDE.md` расходятся, прав `CLAUDE.md`.

# AGENTS.md

Nizom CRM Mobile (Flutter, Android и iOS). Код в проекте пишет Claude в Claude Code. Этот файл нужен для совместимости: так другие ИИ-агенты находят правила проекта.

**Все правила в `CLAUDE.md`.** Здесь их не дублируем, чтобы не было двух версий правды.

| Что | Где |
|---|---|
| Процесс, ветки, PR, проверки, правила кода | `CLAUDE.md` |
| Как собрать экран | `.claude/skills/build-screen/SKILL.md` (`/build-screen <экран>`) |
| Правила UI-кода (токены, виджеты, движение) | `.claude/rules/design-system.md` |
| Дизайн-система | `DESIGN.md`, кадры в `docs/design/` |
| Архитектура и эталон модуля (`lib/features/groups`) | `ARCHITECTURE.md` |
| Порядок работ и чек-лист модуля | `ROADMAP.md` |
| API | `../nizom-docs/api/<фича>.md` |

Если этот файл и `CLAUDE.md` расходятся, прав `CLAUDE.md`.

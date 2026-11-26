# Дизайн: где что лежит

Картинок кадров в репозитории больше нет (решение 2026-11-25): вид всего приложения описан текстом и собран в коде, чтобы не было двух источников правды.

| Что | Где |
|---|---|
| Токены, UI-кит, движение и вибро, раскладка каждого экрана | [`DESIGN.md`](../../DESIGN.md) |
| Как это писать в коде | [`.claude/rules/design-system.md`](../../.claude/rules/design-system.md) |
| Как собрать экран (порядок работы) | `/build-screen` ([`.claude/skills/build-screen/SKILL.md`](../../.claude/skills/build-screen/SKILL.md)) |
| Живой образец всех компонентов | экран «UI-кит» в debug-сборке (`lib/features/ui_kit/`), открыть: долгое нажатие на версию в «Настройках» |
| Экраны холста «Nizom Mobile — Ментор», API и статус переноса | [`mentor/README.md`](mentor/README.md) |
| ТЗ на состав профиля по ролям | [`profile-review.md`](profile-review.md) |

Исходник вида: холст Claude Design «Nizom Mobile — Ментор» (у владельца). Если холст меняется, сначала правим `DESIGN.md`, потом код.

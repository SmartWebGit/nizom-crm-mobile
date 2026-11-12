---
name: build-screen
description: Builds or restyles one screen of Nizom CRM Mobile from its design frame in docs/design and the API doc, using the shared widgets and tokens. Use when asked to implement a screen, a list, a detail page or a form.
---

# Собрать экран по дизайну

Идея: дизайн уже нарисован и разложен на токены и общие виджеты. Твоя работа это связать экран с данными, а не придумывать вид. Поэтому порядок такой: сначала понять, что рисовать, потом что показывать, потом собрать из готового.

## Шаги

1. **Найди кадр.** Открой `docs/design/README.md`, найди строку экрана, посмотри картинки `<кадр>-light.png` и `<кадр>-dark.png`. Если кадра нет, остановись и спроси, а не рисуй с нуля.
2. **Прочитай правила.** `AGENTS.md`, `CLAUDE.md`, `.agents/rules/design-system.md`, `DESIGN.md` (разделы про паттерны экранов).
3. **Прочитай API-доку** из колонки «API» (`../nizom-docs/api/<фича>.md`, перед этим `git pull` там). Модели пиши только по доке. Нет эндпоинта или поле неясно: задача бэку в `nizom-docs/tasks/`, а в экране заглушка. Не угадывай.
4. **Скопируй структуру эталона** `lib/features/groups` (domain, data, presentation/providers, screens, widgets).
5. **Собери экран из готовых виджетов** (список в `.agents/rules/design-system.md`). Нужен новый общий виджет: сделай его отдельным небольшим PR в `lib/shared/widgets/` и добавь тест.
6. **Данные.** Даты и время через `lib/core/utils/date.dart` (UTC → Душанбе), деньги `formatTjs`, роли и enum-лейблы через extension. Права: `can(role, AppAction.x)`, маршрут в роутере, `routeRoles`, `app_modules.dart`.
7. **Строки** во все три ARB (ru, en, tg). Таджикские бери из `nizom-frontend/public/locales/tg`, свои пометь для проверки.
8. **Состояния.** loading (`Skeleton`), empty (`EmptyState`), error (`ErrorState` с «Повторить»), нет прав, только чтение при приостановленной подписке.
9. **Проверка** (все четыре без замечаний):
   - `dart format .`
   - `flutter analyze`
   - `flutter test`
   - `python tool/check_design.py`

   Затем запусти на устройстве или эмуляторе, сними экран в светлой и тёмной теме на ru и tg и сравни с кадром.
10. **Ответ.** Списком: изменённые файлы, новые ключи l10n, чего не хватило в API, чем экран отличается от кадра и почему.

## Не делай

- Не меняй общие виджеты ради одного экрана.
- Не добавляй зависимости без согласования.
- Не пиши цвета, размеры шрифта, отступы числами (проверит `tool/check_design.py`).

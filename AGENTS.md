# AGENTS.md — правила для ИИ-ассистентов (Antigravity, Gemini, Codex и др.)

Проект: Nizom CRM Mobile (Flutter, Android + iOS). **Сначала прочитай `CLAUDE.md`**: там все правила проекта (архитектура, права, i18n, даты, деньги, дизайн). Этот файл дополняет его для работы по шаблону.

## Эталонный модуль

Любой новый модуль копирует структуру модуля `groups`. Не придумывай свою.

| Что делаем | Смотри как сделано |
|---|---|
| Модель из JSON | `lib/features/groups/domain/group.dart` |
| Enum + лейбл + цвет | `group_status.dart` и `lib/core/enums/group_status_label.dart` |
| Repository | `lib/features/groups/data/groups_repository.dart` |
| Список с пагинацией и фильтрами | `groups_list_provider.dart` (наследник `PagedNotifier`), `groups_filter_provider.dart`, `groups_screen.dart`, `PagedListView` |
| Карточка списка | `widgets/group_card.dart` |
| Фильтры (поиск, чипы) | `groups_filters_bar.dart`, `SearchField`, `FilterOptionChip` |
| Экран деталей | `group_detail_screen.dart`, `InfoPanel` |
| Маршрут и права | `lib/core/router/app_router.dart`, `lib/core/permissions/permissions.dart`, `lib/core/navigation/app_modules.dart` |
| Тесты | `test/features/groups/`, `test/shared/paged_notifier_test.dart` |

## Дизайн

Кадры всех экранов в `docs/design/` (светлая и тёмная тема), индекс с привязкой к API и виджетам: `docs/design/README.md`. Правила: `DESIGN.md`. Как собирать экран: навык `.agents/skills/build-screen/SKILL.md` (вызов: `/build-screen`).

**Кадр это вид, а не список функций.** Состав экрана (блоки, действия, что видит каждая роль) берётся из веба и `docs/audit/FEATURE_PARITY.md`. Функцию веба нельзя убрать только потому, что её нет на кадре: делай её в том же стиле. Если не делаешь, напиши об этом в ответе с причиной.

**Веб не образец интерфейса.** Функции берём как у веба, подачу делаем лучше под телефон: группируем вместо повторов, 3 строки и «Все» вместо длинного списка, один вертикальный скролл, никаких сырых данных с бэка. Для каждого блока веба выбери: оставить, улучшить, перенести на другой экран или не делать (с причиной в ответе). Загрузка это скелетон по раскладке экрана, а не спиннер; ошибка одного блока не гасит экран. Если есть `docs/design/<экран>-review.md` (сейчас `profile-review.md`), это ТЗ на доработку, читай его первым.

Стиль дружелюбный, анимации только в общих компонентах через `AppMotion`, см. `DESIGN.md` «Дружелюбный стиль» и «Движение».

## Структура нового модуля

```
lib/features/<модуль>/
  domain/        модели и enum (fromJson вручную)
  data/          <модуль>_repository.dart (dio только здесь)
  presentation/
    providers/   фильтр, список (PagedNotifier), детали (FutureProvider.family)
    screens/     по одному экрану на файл
    widgets/     один виджет = один файл
```

## Железные правила

1. Не угадывай API. Модели и эндпоинты только по `nizom-docs/api/<фича>.md` (или по коду веба `nizom-frontend`, если файла нет). Если поле неясно, спроси.
2. Экран не ходит в dio: экран → provider → repository.
3. Все видимые строки через l10n: ключ добавляется во все три файла `lib/l10n/app_ru.arb`, `app_en.arb`, `app_tg.arb`. Таджикские тексты бери из веба `nizom-frontend/public/locales/tg/*.json`, свои помечай в ответе для проверки.
4. Никаких `Color(0x...)`, `fontSize: N`, `EdgeInsets.all(17)`, градиентов и размытия. Только `Theme.of(context)`, `AppSpacing`, `AppRadius`, `AppSizes`, `context.appColors`. Подробно: `.agents/rules/design-system.md`. Эти запреты действуют по умолчанию; если они мешают цели «дружелюбно и понятно», предложи правку `DESIGN.md` в том же PR, а не обходи молча.
5. Даты через `lib/core/utils/date.dart`, деньги через `formatTjs`, роли и enum-лейблы через extension в `lib/core/enums/`.
6. Права: кнопки через `can(role, AppAction.x)`, новый защищённый маршрут регистрируется в роутере, в `routeRoles` и в `app_modules.dart`.
7. Сначала ищи готовый виджет в `lib/shared/widgets/` и `lib/core/`. Общие виджеты не менять ради одной фичи: если нужно, отдельная правка с пояснением.
8. Списки: `PagedListView` + `PagedNotifier`. Состояния loading, empty, error обязательны.
9. Новую зависимость в `pubspec.yaml` без согласования не добавлять. Согласовано: `animations` (переходы экранов, `^2.2.0`).
10. Секреты и URL сервера в код не писать (`--dart-define=API_URL`).

## Перед сдачей

```
dart format .
flutter analyze        # без замечаний
flutter test
python tool/check_design.py   # сырые цвета, размеры, градиенты, тексты в коде
```
Проверь светлую и тёмную тему, ru/en/tg, loading/empty/error. В ответе перечисли изменённые файлы и новые строки l10n.

Шаблон промта для нового модуля: `docs/NEW_MODULE_PROMPT.md`.

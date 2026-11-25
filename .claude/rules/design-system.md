---
paths:
  - "lib/**/*.dart"
---

# Дизайн-система: как писать UI

Полные правила: `DESIGN.md`. Это ориентир, не закон: цель команды (дружелюбно, понятно, удобно) главнее отдельного правила. Правило мешает цели: назови, объясни, предложи правку `DESIGN.md` в том же PR, молча не обходи. Запреты по умолчанию (градиенты, блюр, сильные тени, розовый) остаются, пока их не снимет отдельное решение в `DESIGN.md`. Картинки экранов: `docs/design/`. Здесь только то, как это выражается в коде.

Картинки показывают вид, а не полный состав экрана: функции веба, которых на кадре нет, всё равно делаются (порядок: `.claude/skills/build-screen/SKILL.md`, шаги 1–3).

## Откуда брать значения

| Нужно | Бери так | Не так |
|---|---|---|
| цвет текста, фона, границы | `Theme.of(context).colorScheme` (`onSurface`, `onSurfaceVariant`, `surface`, `surfaceContainer`, `outlineVariant`) | `Color(0xFF...)`, `Colors.grey` |
| статус, заливка, подложка, предмет, тень | `context.appColors` (`success`/`successText`, `primaryFill`, `primaryText`, `primarySoft`, `errorFill`, `subject(slot)`, `tinted(c)`, `shadow`) | свой `withOpacity` |
| текст | `Theme.of(context).textTheme.<роль>` (роли в комментарии к `AppTypography`) | `TextStyle(fontSize: 14)` |
| отступ | `AppSpacing.s1…s6`, `AppSpacing.screenH` | `EdgeInsets.all(17)` |
| радиус | `AppRadius.*Border` | `BorderRadius.circular(10)` |
| высота кнопки, поля, строки | `AppSizes.*` | числа в экране |
| шрифт | ничего, он задан в теме (Onest) | `fontFamily: ...` |

Акцент текста и иконок на фоне экрана: `appColors.primaryText`. Заливка кнопки, FAB, hero: `appColors.primaryFill` (белый текст сверху). `colorScheme.primary` это акцент для рамки фокуса и индикаторов.

## Готовые виджеты (сначала ищи здесь)

| Задача | Виджет |
|---|---|
| кнопка | `AppButton` (`variant`: primary, tonal, text, danger; `size`: large 52, medium 48, small 40) |
| статус | `StatusBadge(tone: success/warning/error/info/neutral)`; текст статуса берётся из enum-extension, не из виджета |
| посещаемость в строке журнала | `AttendanceChip` + `AttendanceStatus.next(...)` по тапу |
| оценка | `GradeTile(grade, bonus)` |
| занятие в списке | `LessonCard(subject: appColors.subject(slot))` |
| главная карточка (ближайшее занятие) | `HeroCard` |
| переключатель режима (язык, тема, вид) | `AppSegmented` (2–4 пункта) |
| фильтр-пилюля | `FilterOptionChip` |
| появление строки списка | `FadeSlideIn` + `ListEntrance` вокруг списка (уже внутри `PagedListView`) |
| смена состояния блока (скелетон → контент) | `AppStateFade` (уже внутри `PagedListView`, `AsyncValueView`; `AsyncBlock` проявляет контент сам) |
| новая вкладка нижней панели | `pageBuilder: (_, state) => tabPage(state, ...)` в `app_router.dart` |
| отклик на нажатие | `PressableScale` (уже внутри `AppButton`) |
| карточка, показатели | `AppCard`, `MetricCard`, `KpiRow`, `InfoPanel`, `InfoItem` |
| список с пагинацией | `PagedListView` + `PagedNotifier` |
| форма | `FormSection`, `AppTextField`, `AppSelect` (длинный список), `AppChoiceChips` (2–8 коротких вариантов), `AppDatePickerField`, `AppTimePickerField` |
| нижний лист | `showAppSheet(context, builder: ...)`, заголовок `textTheme.titleMedium` |
| состояния | `EmptyState`, `ErrorState`, `Skeleton`, `AsyncValueView` |
| нижняя панель | `FloatingNavBar` (через `AppShell`) |
| «Вы уверены?» | `showConfirmDialog(..., danger: true)` для опасного |
| сообщение после действия | `messenger.showSuccess(...)` / `showError(errorMessage(l10n, e))` / `showInfo(...)` (`AppSnackBar`) |

Нужного нет: сначала проверь `docs/design/README.md` (там список «ещё нужно»), потом делай отдельный виджет в `lib/shared/widgets/` отдельным PR. Виджет только для одного экрана живёт в `features/<модуль>/presentation/widgets/`.

Ещё не написаны, но описаны в `docs/design/profile-review.md`: `GenderBadge`, `KpiGrid`, `AsyncBlock`, `SkeletonGroup`, токены `skeleton`, `female`, `femaleText`. Не заводи свои аналоги, делай их по ТЗ отдельными PR.

## Прокрутка и состояния

- Один вертикальный скролл на экран. Блок внутри экрана без своей высоты и без своего скролла. Длинный список: 3 строки + «Все» на отдельный экран (`PagedListView`).
- Загрузка: скелетон по раскладке экрана (`SkeletonBox`), не `CircularProgressIndicator` на весь экран. В `AsyncValueView` для экрана всегда передавай `loading:`.
- Ошибка одного блока не гасит экран. Пустой вторичный блок не рисуется. Пустое поле: «Не указано», не «—» и не «null».
- Нажимается ⇔ есть шеврон. Сырые строки с бэка (enum, `typeKey`, коды) на экран не выводим.
- Подробно: `DESIGN.md`, «Чтобы экран не выглядел как баг».

## Запрещено

- Градиенты (в том числе блик-shimmer у скелетона), размытие (`BackdropFilter`), свечение, 3D-картинки, декоративные иллюстрации, розовый цвет. Единственное исключение для розового: бейдж «Женский» (`GenderBadge`, токены `female` и `femaleText`).
- Белый текст на `colorScheme.primary` в тёмной теме (мало контраста): белый только на `primaryFill` и `errorFill`.
- Статус только цветом: рядом всегда текст или иконка.
- Сплошная заливка бейджа (бейдж = подложка 10–15% + цвет текста статуса).
- Шрифт меньше 13, зона касания меньше 40 (основные элементы 48). Шрифт не уменьшают, чтобы что-то влезло.
- Левая цветная полоса, кроме карточек занятий.
- Смешивать четыре разных компонента: чипы фильтров (пилюля со стрелкой), сегмент (трек с ползунком), табы (линия снизу), выбор в форме (`AppChoiceChips`, пилюли с галочкой).
- Новый пакет «чтобы было красивее»: сначала ищи встроенный виджет Flutter (Material или Cupertino). Пакет только когда встроенного нет и с согласия владельца.

- ID, UUID, `*Id`, `typeKey` и прочие служебные поля в тексте экрана (в виджете, подписи, подсказке). Показываем имя, название, дату словами. Правило и порядок: `build-screen/SKILL.md`, «Какие поля показывать». Простые случаи ловит `tool/check_design.py`.
- `showModalBottomSheet`, `showDatePicker`, `showTimePicker` прямо в экране: только `showAppSheet`, `AppDatePickerField`, `AppTimePickerField`. Лист поверх листа: нет, короткий выбор внутри листа через `AppChoiceChips`.
- `SnackBar(...)` и `AlertDialog(...)` прямо в экране: только через `AppSnackBar` и `showConfirmDialog` (или общий виджет-диалог в `lib/shared/widgets/`), чтобы все окна и сообщения выглядели одинаково.
- Своя анимация в экране: `Animated*`, `Hero`, `Duration`, `Curves`. Переходы, вкладки, появление списка, смена состояний и нажатие уже в теме, роутере и общих виджетах (`DESIGN.md`, «Движение»). Нужно новое движение: общий виджет на `AppMotion`, спокойный (100–300 ms, без пружин и повторов) и с учётом «Убрать анимации».

## Темы и языки

Каждый экран проверь в светлой и тёмной теме и на ru / en / tg: таджикские строки длиннее, текст не должен обрезаться без `ellipsis` и не должен ломать строку.

## Автопроверка

`python tool/check_design.py` перед сдачей: ловит сырые цвета, размеры шрифта, градиенты, размытие, нечётные отступы и русский текст прямо в коде. Одиночное исключение: комментарий `// design-ok: причина` в конце строки.

---
paths:
  - "lib/**/*.dart"
---

# Дизайн-система: как писать UI

Полные правила и все числа: `DESIGN.md` (вид описан текстом, картинок кадров в репозитории нет). Живой образец всех компонентов: экран «UI-кит» (`lib/features/ui_kit/`, только debug). Это ориентир, не закон: цель команды (дружелюбно, понятно, удобно) главнее отдельного правила. Правило мешает цели: назови, объясни, предложи правку `DESIGN.md` в том же PR, молча не обходи. Здесь только то, как это выражается в коде.

Стиль одной фразой: **у всего, что нажимается, снизу ребро** (кнопка 3 px, строка и клавиша 2 px), нажатие опускает лицо на ребро и даёт вибро-тик. Это делает `EdgePressable` внутри общих виджетов: в экране ребро руками не рисуют.

## Откуда брать значения

| Нужно | Бери так | Не так |
|---|---|---|
| фон экрана, карточка, рамка, текст | `colorScheme.surface`, `surfaceContainer`, `outlineVariant`, `onSurface`, `onSurfaceVariant` | `Color(0xFF...)`, `Colors.grey` |
| лицо и ребро кнопки, статус, мягкая подложка, состояние строки, аватар | `context.appColors` (`primaryFill`/`primaryEdge`, `successFill`/`successEdge`, `soft(tone)`, `tile(state)`, `avatar(id)`, `primaryText`, `primarySoft`) | свой `withValues(alpha:)` |
| текст | `Theme.of(context).textTheme.<роль>` (роли в комментарии к `AppTypography`) | `TextStyle(fontSize: 14)` |
| отступ | `AppSpacing.s1…s6`, `s1h` 6, `s2h` 10, `s4h` 20, `AppSpacing.screenH` (12) | `EdgeInsets.all(17)` |
| радиус | `AppRadius.*Border` | `BorderRadius.circular(10)` |
| высота кнопки, поля, строки, ребро | `AppSizes.*` | числа в экране |
| длительность, кривая | `AppMotion.*` (только в `lib/shared/widgets/`) | `Duration(...)`, `Curves.*` в экране |
| вибро | `AppHaptics.tick()` / `press()` / `success()` / `error()` (обычно уже внутри виджета) | `HapticFeedback.*` в экране |
| звук | ничего: тост, окна, выбор (сегмент, вкладки, чипы), посещаемость, степпер, переключатель и проверка формы играют сами. Успех, который не «сохранено», называет событие: `showSuccess(text, event: ToastEvent.removed)` (ещё `moneyIn`, `moneyOut`, `lessonDone`, `switched`) | `AppSounds.*`, `SystemSound.*` в экране |
| нажатие по своему блоку | `AppTile`, `AppCard(onTap:)`, `AppIconButton`; свой `InkWell` — только с `enableFeedback: false`, иначе Android щёлкает сам | `InkWell` без `enableFeedback` |
| шрифт | ничего, он задан в теме (Manrope, таджикские буквы из Onest) | `fontFamily: ...` |
| иконка | `LucideIcons.*` (`lucide_icons_flutter`, как на вебе); толще, для выбранного: `LucideIcons600` | `Icons.*` (Material) |

Белый текст и иконки только на `primaryFill`, `successFill`, `errorFill`, `neutral`. На `warningFill` текст и иконка тёмные (`appColors.onWarning`).

Фрагмент из гайда команды (`nizom-docs/mobile`) с `Nz*`: переименуй по таблице `DESIGN.md`, «Гайд команды и наши имена». Что из гайда уже в коде: `ARCHITECTURE.md`, «Переход на гайд команды».

## Готовые виджеты (сначала ищи здесь)

| Задача | Виджет |
|---|---|
| кнопка | `AppButton` (`variant`: primary, success, warning, danger, outline, dangerOutline, secondary, text; `size`: large 54, medium 46, small 32; `loading`, `locked`) |
| квадратная кнопка с иконкой (назад, «⋯», закрыть, колокольчик) | `AppIconButton` (`variant`: primary 44, outline 40, secondary 34; `badge`) |
| плитка-значок в начале строки или на плашке | `AppIconSquare` (`size`: small 26, dense 32, medium 34, large 40, card 52; `edge` — с ребром) |
| строка-карточка (группа, ученик, уведомление, пункт настроек) | `AppTile` (`state`: normal, selected, attention, problem; `onTap` даёт шеврон и нажатие; `bottom` для бейджей и прогресса, `subtitleMaxLines`) |
| строка урока (время слева) | `LessonRow(time:, title:, subtitle:, live:, badge:)` |
| своя нажимаемая плашка с ребром | `EdgePressable` (только в `lib/shared/widgets/`) |
| статус посещаемости в журнале | `StatusKey` + `AttendanceStatus` |
| статус, метка | `StatusBadge(tone: success / info / warning / error / neutral)`; текст статуса из enum-extension |
| счётчик на иконке | `CountBadge` |
| аватар | `InitialsAvatar(id:, name:)` (или `UserAvatar`, если есть фото) |
| поле | `AppTextField` (подпись над полем, ошибка под полем) |
| режим просмотра, язык, тема, год | `AppSegmented` (2–4 пункта) |
| разделы экрана («Активные / Завершённые», «Все / Непрочитанные») | `FolderTabs` |
| число ± (бонус, срок; удержание повторяет шаг) | `AppStepper` |
| период отчёта «‹ месяц ›», «‹ день ›» (нажатие на подпись открывает календарь) | `AppPeriodStepper.month` / `.day` |
| поле суммы («1 500 000» при наборе) | `AppTextField` + `inputFormatters: [AmountInputFormatter()]`, разбор `parseAmountInput` (`lib/core/utils/amount_input.dart`) |
| оценка «− 8 +» в строке | `GradeStepper` |
| вкл/выкл настройки | `AppSwitch` (тик и звук `on` / `off`), не голый `Switch` |
| потянуть вниз — обновить | `AppRefresh(onRefresh:, child:)`, не голый `RefreshIndicator` |
| итог, который меняется (сумма за период, баланс) | `AppRollingText` (уже внутри `MetricCard`, `FinanceLine`) |
| проверка формы по «Сохранить» | `if (!validateForm(_formKey)) return;` (`lib/shared/forms/validate_form.dart`): поля трясутся, вибро и звук `warning`. Форма проверяет поля сама: `invalidFormFeedback()`; шлёт запрос без `SheetSubmit` и пишет отказ на себе: `refusedFormFeedback()` (`form_feedback.dart`) |
| блок, который появляется и пропадает (плашка, строка ошибки) | `AppReveal(child: условие ? блок : null)` |
| заголовок группы строк («Уроки сегодня») | `SectionDivider` |
| сообщение после действия | `messenger.showSuccess(...)` / `showError(errorMessage(l10n, e))` / `showInfo(...)` / `showWarning(...)` (`AppToast`, появляется над пальцем, висит 2 с). `final messenger = ScaffoldMessenger.of(context);` читать **до** `await`; в обычном нажатии хватит `ScaffoldMessenger.of(context).showWarning(...)` |
| «Вы уверены?» | `showConfirmDialog(..., tone: AppTone.error)` (или `danger: true`); тон тот же `AppTone`, что у бейджей и тостов |
| форма поверх экрана | `showAppSheet(context, builder: (_) => AppSheetFrame(title:, subtitle:, footer:, child:))`: шапка с «×» сверху, тело прокручивается, кнопка снизу над клавиатурой; своя шапка через `header:` |
| отправка формы в шторке | миксин `SheetSubmit` у `State` шторки: `submitAndClose(() => ref.read(<провайдер действий>).<метод>(...))`, `submitting` для кнопки, `submitError` для плашки, `clearSubmitError()` при правке поля; текст ошибки `formErrorMessage(l10n, e, fallback: <своя фраза>)` |
| детали без перехода | `showAppPopover(...)` |
| действия по долгому нажатию | `showAppMenu(...)` |
| нижнее меню | `AppNavBar` (через `AppShell`, `lib/app/app_shell.dart`) |
| состояния | `SkeletonTileList`, `SkeletonBox`, `AppSkeletonizer`, `EmptyState`, `ErrorState`, `AsyncValueView`, `AsyncBlock`, `ReadOnlyBanner` |
| список с пагинацией | `PagedListView` + `PagedNotifier`; `placeholder:` (выдуманный элемент) — первая загрузка рисует настоящую строку скелетоном |
| экран-список (шапка с числом и «+», фильтры, список) | `AppListScreen(title:, subtitle:, onAdd:, filters:, list:)`, у списка `padding: AppListScreen.listPadding` |
| фильтры над списком | `AppFilterBar(searchHint:, onSearch:, fields:, chips: [FilterOptionChip…], onReset:)`: каждое поле фильтра веба — чип; фильтр, поставленный из строки списка («только этот ученик»), — `FilterPickedChip` с крестиком; значение чипа — `FilterValue<T>` (`lib/shared/pagination/filter_value.dart`) или класс фильтра фичи |
| форма | `AppSelect`, `AppChoiceChips`, `AppDatePickerField` (день рождения — `.birthday`; необязательная дата — `onCleared`), `AppDateRangeField` (любое «с — по»: одно поле, один календарь; без конца — `openEnd`), `AppTimePickerField` |
| появление строк своего списка | `ListEntrance` + `FadeSlideIn(index: i)` (уже внутри `PagedListView`) |
| новая вкладка нижнего меню | своя `StatefulShellBranch` в `app_router.dart`, пункт в `appModules`, строка в `refreshSection` (`lib/app/section_refresh.dart`) |

Как ведёт себя компонент (вид, вибро, звук, когда брать) и из какого шаблона собирать экран: `DESIGN.md`, «Решения по компонентам» и «Шаблоны экранов». Нужного нет: сначала проверь `DESIGN.md` («Компоненты»), потом делай отдельный виджет в `lib/shared/widgets/` отдельным коммитом, добавь его на экран «UI-кит» и тест. Виджет только для одного экрана живёт в `features/<модуль>/presentation/widgets/`.

## Прокрутка и состояния

- Один вертикальный скролл на экран. Блок внутри экрана без своей высоты и без своего скролла. Длинный список: 3 строки + «Все».
- Загрузка: скелетон по форме настоящих строк (`SkeletonTileList`), не `CircularProgressIndicator` на весь экран. В `AsyncValueView` для экрана всегда передавай `loading:`.
- Ошибка одного блока не гасит экран. Пустой вторичный блок не рисуется. Пустое поле: «Не указано».
- Нажимается ⇔ есть шеврон или ребро. Сырые строки с бэка на экран не выводим.
- Подписка приостановлена: `AppButton(locked: true)` и `ReadOnlyBanner`; нажатие объясняет причину тостом.

## Запрещено

- Градиенты (в том числе блик у скелетона), размытие (`BackdropFilter`), свечение, декоративные иллюстрации, розовый (кроме бейджа «Женский»).
- Ребро, рамка или тень, нарисованные руками в экране: только через общие виджеты.
- Статус только цветом: рядом всегда иконка или текст.
- Сплошная заливка бейджа (бейдж = мягкая подложка тона + текст тона).
- Шрифт меньше 11, зона касания меньше 44.
- `showModalBottomSheet`, `showDatePicker`, `showTimePicker`, `SnackBar(...)`, `AlertDialog(...)`, `showMenu` прямо в экране: только общие `showAppSheet`, `AppDatePickerField`, `AppTimePickerField`, `AppToast`, `showConfirmDialog`, `showAppMenu`.
- Своя анимация в экране: `Animated*`, `Hero`, `AnimationController`, `Duration` и `Curves` для анимаций (таймеры и debounce можно). Нужно новое движение: общий виджет на `AppMotion` с учётом «Убрать анимации».
- ID, UUID, `*Id`, `typeKey` и прочие служебные поля в тексте экрана.
- Новый пакет «чтобы было красивее»: сначала встроенный виджет Flutter. Пакет только с согласия владельца.

## Темы и языки

Каждый экран проверь в светлой и тёмной теме и на ru / en / tg: таджикские строки длиннее, текст не должен обрезаться без `ellipsis` и не должен ломать строку. Масштаб текста 1.3 и ширина 360.

## Автопроверка

`python tool/check_design.py --all` перед сдачей: иконки Material (`Icons.`), сырые цвета, размеры шрифта, градиенты, размытие, отступы не по сетке, русский текст в коде, анимации и сырые окна в фичах, импорт `features/` из `core/` и `shared/`, `dio` в экранах и общих виджетах, репозиторий в экране или виджете фичи (только через провайдер), ручной `['data']` в репозитории (только `ApiEnvelope`). Одиночное исключение: комментарий `// design-ok: причина` в конце строки. Счётные правила (`DateTime.now()` в фичах, `tryParse`, `withValues(alpha:)` в фичах, файлы длиннее 300 строк, второй виджет в файле) имеют базу в `tool/check_design_baseline.txt`: число на файл может только уменьшаться, при уменьшении строку тоже нужно поправить.

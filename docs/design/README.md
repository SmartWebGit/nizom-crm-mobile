# Дизайн: кадры и как их собирать

> **Новый холст (2026-11-25): «Nizom Mobile — Ментор»**, кадры и план переноса в [`mentor/README.md`](mentor/README.md). Пока план не согласован, действует описанное ниже; после согласования новый холст заменит этот для вида всех экранов.

Эталон дизайна: холст Claude Design «Nizom CRM Mobile» (15 кадров × светлая и тёмная тема). Холст приватный, из репозитория его не открыть, поэтому кадры лежат здесь как картинки (390 px шириной, как экран телефона): `docs/design/<кадр>-light.png` и `<кадр>-dark.png`. **Правила и токены: `DESIGN.md`.** Эти картинки показывают вид, а числа бери из `DESIGN.md` и кода (`lib/core/theme/`).

Картинка это пример компоновки, а не пиксель-в-пиксель. Если картинка спорит с `DESIGN.md` или с API-докой, прав `DESIGN.md` и дока (и напиши об этом в ответе).

**Кадр показывает вид, а не полный состав экрана.** Он нарисован на типичном случае (одна роль, основные блоки). Функции веба, которых на кадре нет, всё равно нужны и делаются в том же стиле. Полный список функций: `docs/audit/FEATURE_PARITY.md` (строка маршрута) и задача `TASK-NN` в `docs/IMPLEMENTATION_PLAN.md`; порядок работы: `.claude/skills/build-screen/SKILL.md`, шаги 1–3. Вид: кадр главнее веба. Состав: веб и API главнее кадра. Веб это список функций, а не образец интерфейса: подача на телефоне должна быть лучше веба (`DESIGN.md`, правило 7). Если у экрана есть разбор `<экран>-review.md` в этой папке, он главнее общих описаний (сейчас: [`profile-review.md`](profile-review.md)).

## Кадры

| Кадр | Экран | Роль | Модуль | API (`nizom-docs/api/`) | Готовые виджеты | Новое |
|---|---|---|---|---|---|---|
| `login` | Вход | все | `features/auth` (есть) | `auth.md` | `AppTextField`, `AppButton`, `AuthBrandHeader`, `LanguageMenuButton`, `AuthBackground` | иконки в полях, подсказки под полями, «Нужна помощь?», компактный язык справа вверху, однотонный фон без иллюстраций |
| `home-student` | Главная студента | Student | `features/home` | `students.md`, `wallet.md`, `groups.md` | `HeroCard`, `LessonCard`, `MetricCard`, `SectionHeading` | карточка баланса с бейджем «Долгов нет» |
| `schedule` | Расписание | Student, Mentor | `features/schedule` (нового нет) | `groups.md`, `mentor-dashboard.md` (расписание недели) | `LessonCard`, `StatusBadge` | `WeekStrip` (дни недели с точками) |
| `payments` | Платежи | Student | `features/payments` | `wallet.md`, `payment-status.md` | `AppCard`, `StatusBadge` | строки истории «+» и «−» |
| `profile` | Профиль (каркас, состав зависит от роли) | все | `features/profile` (есть) | `users-employees.md` и доки ролевых блоков | `AppSegmented` (язык, тема), `AppCard` | строки-списки по секциям; ролевой состав в `DESIGN.md`, «Профиль: состав по ролям» |
| `journal` | Журнал дня | Mentor | `features/journal` | `journal.md` | `AttendanceChip`, `GradeTile`, `AppButton` | сводка (полоса + 5 счётчиков), закреплённая кнопка «Сохранить · N из M» |
| `notifications` | Уведомления | Mentor | `features/notifications` | `mentor-notifications.md` | `FilterOptionChip`/чипы, `StatusBadge` | строка уведомления |
| `home-admin` | Главная админа | Admin, Manager | `features/home` | `dashboard.md` | `MetricCard`, `KpiRow`, `LessonCard` | блок «Оплаты за месяц», список должников |
| `students` | Студенты (список) | Admin, Manager | `features/students` | `students.md`, `export.md` | `PagedListView`, `SearchField`, `FilterOptionChip`, `StatusBadge` | строка студента, FAB «+» |
| `filter` | Фильтр студентов | Admin, Manager | `features/students` | `students.md` (параметры списка) | `FilterSheet`, `AppSelect` | чипы «Без долга / С долгом» |
| `student-card` | Карточка студента | Admin, Manager | `features/students` | `students.md`, `student-groups.md`, `wallet.md` | `InfoPanel`, `InfoItem`, `AppButton` | табы, опекуны (телефон + родство) |
| `new-student` | Новый студент | Admin, Manager | `features/students` | `students.md` | `AppTextField`, `AppSelect`, `FormSection`, `AppButton` | закреплённая кнопка сохранения |
| `comp-controls`, `comp-surfaces` | Лист компонентов | | | | | сверка вида виджетов |
| `tokens` | Лист токенов | | | | | сверка цветов |

Если нужного эндпоинта в доке нет (например «мои уроки на неделю» для студента), не придумывай: создай задачу бэку в `nizom-docs/tasks/` (см. `CLAUDE.md`).

## Что уже сделано в коде (ветка `design/new-ui`)

- Токены: `lib/core/theme/` (`AppColors` с `primaryFill`, `primaryText`, `primarySoft`, `successText`…, `subjects`; `AppRadius` 8/12/16/20/24; `AppSizes` 52/48/40; шрифт Onest в `assets/fonts/`).
- Виджеты: `AppButton` (размеры и `danger`), `StatusBadge`, `FloatingNavBar` (плоская панель), `FilterOptionChip`, `AppSegmented`, `AttendanceChip`, `GradeTile`, `LessonCard`, `HeroCard`, `DashedBorder`; enum `AttendanceStatus` (`lib/core/enums/`).
- Проверки: `test/core/theme/app_colors_contrast_test.dart` (контраст AA в обеих темах), `tool/check_design.py` (сырые цвета, размеры, градиенты, тексты в коде).

## Что ещё нужно сделать (по порядку)

1. Прогнать `flutter pub get`, `flutter gen-l10n`, `dart format .`, `flutter analyze`, `flutter test`, поправить замечания (код новой ветки писался без запуска Flutter).
2. Посмотреть на телефоне существующие экраны (вход, главная, профиль, группы): они подхватили новые токены автоматически, но проверь отступы и шрифт.
3. Новые общие виджеты по кадрам (по одному на PR): `WeekStrip`, `JournalSummary`, `KeyValueRow`, `SwitchRow`, `SubjectTile` (плитка предмета), `InitialsAvatar` (инициалы на тинте предмета; сейчас `UserAvatar`).
4. Экраны по порядку: журнал дня (Mentor), расписание, главная студента, платежи, студенты (список, фильтр, карточка, форма), главная админа, уведомления.
5. Профиль: доработать по ТЗ `docs/design/profile-review.md` (скелетон, состояния блоков, один скролл, «Настройки» отдельным экраном, бейдж пола, форматы, состав по ролям). Порядок PR там же: токены и бейдж, утилиты, общие виджеты (`SkeletonGroup`, `KpiGrid`, `AsyncBlock`), затем сам экран. Перечень функций: `DESIGN.md`, «Профиль: состав по ролям», задача `TASK-10`.

## Открытые вопросы к команде и владельцу

- Шкала оценок: API принимает 0–100, а в примерах доков оценка 5. Уточнить у команды, прежде чем рисовать `GradeTile` как «из 100».
- Бирюзовый цвет предмета (`#0891B2`) на вебе не используется: согласовать.
- Как номер предмета (`subjectId`) отображается на слот цвета 0–3 (`AppColors.subject(slot)`): решить один раз и записать здесь.
- Телефон центра для «Нужна помощь? Позвонить в центр»: откуда брать (поле центра в API?).
- Таджикские строки журнала (`attendance*`, `gradeLabel`) написаны мной и не сверены с `nizom-frontend/public/locales/tg`: проверить.
- Профиль: ролевое содержимое и экран «Настройки» не нарисованы (кабинет студента, дашборд и зарплата ментора, личные данные). Дорисовать кадры `profile-student`, `profile-mentor`, `profile-staff`, `settings` в холсте или принять сборку по `profile-review.md` и паттерну «Детали».
- Скелетон: подобрать на устройстве значения токена `skeleton` (в ТЗ стартовые `#CBD5E1` и `#475569`), критерий контраста в самой тусклой фазе пульса не ниже 1.2.
- Пол: проверить, есть ли `gender` в `GET /User/me` (в модели `UserProfile` его нет); нет: задача бэку.

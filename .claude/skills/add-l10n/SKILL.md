---
name: add-l10n
description: Adds one or more UI strings to all three ARB files of Nizom CRM Mobile (ru, en, tg) in the project format, then regenerates and verifies the localizations. Use whenever a screen or widget needs a new visible text, or when check_design.py reports a hardcoded string.
---

# Добавить строку интерфейса (ru, en, tg)

Идея: любая видимая строка идёт через l10n, а новый ключ добавляется **сразу во все три файла**. Если забыть один, приложение на этом языке покажет пустоту или упадёт при сборке. Шаблон-источник правды: `lib/l10n/app_ru.arb` (см. `l10n.yaml`).

Нужно: для каждой строки знать, где она показывается и (если есть вставки) какие данные в неё подставляются.

## Шаги

1. **Не дублируй.** Поищи, нет ли уже такого ключа или такого же текста: `grep -n "<кусок текста>" lib/l10n/app_ru.arb`. Есть: используй готовый.
2. **Придумай имя ключа** в `lowerCamelCase`, по образцу соседних: `<область><Смысл>`, например `authSignIn`, `validationPasswordRequired`, `forgotCodeSentTo`. Область это экран или группа (`auth`, `validation`, `forgot`, `journal`). Не называй ключ по тексту (`enterYourName`), называй по роли (`profileNameLabel`).
3. **Текст.** На «вы», коротко и по-человечески, без кодов и ID (`DESIGN.md`, «Дружелюбный стиль»). Три языка:
   - `ru`: пишешь сам;
   - `en`: пишешь сам;
   - `tg`: **сначала ищи в вебе** (`../nizom-frontend/public/locales/tg/*.json`; у нас на машине папка веба может называться `../nizom-crm`). Нашёл: бери как есть. Нет: пиши сам и пометь для проверки (шаг 5).
4. **Впиши ключ в три файла** рядом с родственными ключами (не в конец без смысла). Формат файлов: отступ **табом**, кодировка UTF-8 без BOM, после значения запятая, без пустой запятой в последней строке. Порядок строк в `ru`, `en`, `tg` одинаковый.
   - Строка со вставкой пишется как `"Привет, {name}"`, а описание вставки (`@ключ` с `placeholders`) живёт **только в `app_ru.arb`**, сразу после ключа:
     ```
     "forgotCodeSentTo": "Код отправлен по SMS на телефон из профиля «{username}».",
     "@forgotCodeSentTo": {
     	"placeholders": {
     		"username": {
     			"type": "String"
     		}
     	}
     },
     ```
     В `en` и `tg` только сама строка с тем же `{username}`.
   - Числа и множественное число: ICU-формат `{count, plural, one{...} other{...}}`, тип `int`. Деньги и даты форматируй хелперами (`lib/core/utils/format.dart`, `date.dart`), а в ARB передавай уже готовой строкой.
5. **Таджикский, которого нет в вебе**: в `app_ru.arb` после ключа добавь
   ```
   "@ключ": {
   	"description": "New string, not on the web. Tajik needs review."
   },
   ```
   Так владелец найдёт такие строки при проверке. Если у ключа уже есть блок `@ключ` (из-за placeholders), добавь `description` в него. В PR перечисли эти ключи.
6. **Сгенерируй и проверь.**
   - `flutter gen-l10n`
   - Одинаковые ли наборы ключей и валидный ли JSON во всех трёх файлах:
     ```
     python -I -c "import json; d={l:json.load(open(f'lib/l10n/app_{l}.arb',encoding='utf-8')) for l in ('ru','en','tg')}; k={l:{x for x in v if not x.startswith('@')} for l,v in d.items()}; assert k['ru']==k['en']==k['tg'], (k['ru']^k['en'], k['ru']^k['tg']); print('ok', len(k['ru']))"
     ```
     На Linux `python3` вместо `python`. Печатает `ok <число>`: ключи совпадают. Иначе покажет, каких не хватает.
   - Используй строку в коде через `context.l10n` (как в соседних экранах, например `context.l10n.appName`), а не через `Text('...')`.
7. Прогони `/check`.

## Не делай

- Не добавляй ключ только в один или два файла.
- Не оставляй `Text('Привет')` с кириллицей в экране: `tool/check_design.py` это поймает (`hardcoded-text`).
- Не правь сгенерированные `lib/l10n/app_localizations*.dart` руками, их нет в git.
- Не вставляй ID, коды и технические значения в текст.
- Не переиспользуй чужой ключ для другого смысла «потому что текст совпал». Совпал сейчас, разойдётся при переводе.

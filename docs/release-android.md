# Релизная сборка Android и публикация в Google Play

Краткая инструкция по сборке подписанного релиза `Nizom CRM Mobile`.

> **Важно:** файлы ключей (`*.jks`, `*.keystore`, `android/key.properties`, `env/prod.json`) хранятся **только локально** и никогда не попадают в git (они уже в `.gitignore`).

## 1. Что нужно установить
- Java 17 (в комплекте есть `keytool`).
- Flutter `3.50.x` (`flutter --version`).

## 2. Создать upload-ключ и `android/key.properties`
Сделайте резервную копию ключа в надёжном месте — потеря ключа усложнит обновление приложения в Google Play.

```powershell
keytool -genkey -v -keystore android\upload-keystore.jks `
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Создайте файл `android/key.properties` с четырьмя строками (подставьте свои значения):

```properties
storePassword=<пароль хранилища>
keyPassword=<пароль ключа>
keyAlias=upload
storeFile=upload-keystore.jks
```

Путь `storeFile` считается от папки `android/`. Если файла `android/key.properties` нет (например, в CI или на новом ПК), сборка автоматически использует debug-ключ, чтобы тестовые сборки продолжали работать.

## 3. Заполнить `env/prod.json`
Скопируйте `env/example.json` в `env/prod.json` и укажите реальные значения:

```json
{
  "API_URL": "https://<адрес сервера без /api>",
  "WEB_URL": "https://<адрес веб-версии без / на конце>",
  "SUPPORT_PHONE": "",
  "SENTRY_DSN": "<DSN проекта в Sentry>",
  "SENTRY_ENV": "prod"
}
```

`SUPPORT_PHONE` необязателен: если указать номер (например, `+992900112233`), в окне «Нужна помощь?» на экране входа и в профиле появится кнопка «Позвонить». Если пусто или значение не является номером телефона — кнопка скрыта.

## 4. Сборка релиза
- **Для Google Play (`.aab`):**
  ```powershell
  flutter build appbundle --release --dart-define-from-file=env/prod.json
  ```
  Готовый файл: `build\app\outputs\bundle\release\app-release.aab`.

- **Прямой `.apk` для установки на телефон:**
  ```powershell
  flutter build apk --release --dart-define-from-file=env/prod.json
  ```
  Готовый файл: `build\app\outputs\flutter-apk\app-release.apk`.

На ноутбуках с 7–8 ГБ ОЗУ память Gradle ограничена в `android/gradle.properties` (`-Xmx3G -XX:MaxMetaspaceSize=1G`), чтобы сборка не падала с OOM.

## 5. Чек-лист безопасности перед публикацией
1. **GitHub-репозиторий**: перевести `SmartWebGit/nizom-crm-mobile` в **Private** (или удалить старые тестовые pre-release `test-pr-*` APK, чтобы адрес сервера нельзя было скачать публично).
2. **Ключ Firebase**: в Google Cloud Console ограничить Android API-ключ по package name `tj.nizom.nizom_crm_mobile` и SHA-1 сертификата (upload-ключа и ключа подписи Google Play).
3. **`applicationId`**: до первой загрузки в Google Play окончательно подтвердить `tj.nizom.nizom_crm_mobile` в `android/app/build.gradle.kts` — после публикации изменить его нельзя.

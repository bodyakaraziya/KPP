# План реалізації лабораторної №7 — FishLog (Flutter)

**Тема:** Налаштування середовищ та CI/CD для тестування та розгортання застосунку.
**Цільова платформа:** Android (завдання 1.1 + 2.1 з методички).
**Гілка:** `lab07` (створюється від поточного стану `lab06`; після перевірки — PR у `main`).

---

## 1. Що потрібно зробити (завдання з методички)

| Завдання | Суть |
|---|---|
| **1** | Налаштувати дві конфігурації Flutter-застосунку `dev` і `prod` для Android через **Product Flavors**. Конфігурації мають відрізнятися щонайменше одним параметром (назва застосунку, ідентифікатор або ресурси). Обидві конфігурації мають запускатися командами Flutter без ручного редагування коду. Відмінності між ними потрібно продемонструвати. |
| **2** | Налаштувати CI/CD для Android: автоматичне збирання та доставка через **Firebase App Distribution**. Workflow: отримання коду → встановлення залежностей → `flutter analyze` та/або `flutter test` → збирання застосунку. Збірка повинна проходити з однією з конфігурацій (`dev` або `prod`) без редагування коду. |

Дозволяється використовувати один спільний Firebase-проєкт для обох конфігурацій (окрема серверна інфраструктура не потрібна).

---

## 2. Поточний стан проєкту (оцінка)

- **Flutter 3.47.9**, Android, Firebase-проєкт `fishlog-cbb8f` (Android + Web).
- FlutterFire підключено: `firebase_options.dart`, `google-services.json`, плагіни Analytics + Crashlytics.
- `applicationId = com.example.fishlog`, ярлик додатка "FishLog", версія `1.0.0+1`.
- Немає тестів (`test/` відсутній) і немає CI (каталогу `.github/workflows` немає).
- Гілка `lab06` чиста, remote `origin` → `github.com/bodyakaraziya/KPP.git`.
- Java локально 1.8 — для локальної збірки знадобиться JDK 17+ (у GitHub Actions налаштовується автоматично).

---

## 3. Етапи реалізації

Правило: **спочатку все ззовні (зовнішні сервіси/інфраструктура), потім в коді.**

### Етап 0 — гілка репозиторію (в коді)
1. Створити гілку `lab07` від поточного стану `lab06`.
2. Коміти робити по етапах. Після завершення і перевірки — відкрити PR у `main`.

### Етап 1 — зовні: Firebase (до написання коду)

1.1. У Firebase-проєкті `fishlog-cbb8f` зареєструвати два Android-додатки:
- `com.example.fishlog.dev` — для flavor `dev`.
- `com.example.fishlog` — для flavor `prod`.

1.2. Завантажити `google-services.json` для обох додатків. Вони pokладуться у проєкт на етапі 3.3 (per-flavor джерела).

1.3. У **Firebase App Distribution** створити групу тестувальників і додати електронні пошти (власні / викладача) — для demonstraції доставки збірки.

1.4. Отримати токен CI: `firebase login:ci`. Цей токен потрапляє лише в GitHub Secrets (етап 2.2), **ні в якому разі не комітиться в репозиторій**.

1.5. Записати Firebase App ID prod-додатка — знадобиться для опції `--app` при розповсюдженні збірки.

### Етап 2 — зовні: GitHub (до написання коду)

2.1. Переконатися, що кодpush-нено в `origin` (remote вже додано).

2.2. У GitHub репозиторії (Settings → Secrets and variables → Actions) додати Secrets:
- `FIREBASE_TOKEN` — з етапу 1.4.
- `FIREBASE_APP_ID_PROD` — App ID prod-додатка з етапу 1.5.

2.3. Підготувати файли середовища `.env.dev` / `.env.prod` (наприклад: `APP_ENV`, `API_BASE_URL`, `ENABLE_LOGGING`). Закомітити лише приклади `.env.dev.example` / `.env.prod.example`; реальні `.env.*` додати до `.gitignore`.

### Етап 3 — в коді: Flutter Flavors (Android)

3.1. `android/app/build.gradle.kts` — додати:
```kotlin
flavorDimensions += "environment"
productFlavors {
    create("dev") {
        dimension = "environment"
        applicationIdSuffix = ".dev"
        versionNameSuffix = "-dev"
        resValue("string", "app_name", "FishLog Dev")
    }
    create("prod") {
        dimension = "environment"
        resValue("string", "app_name", "FishLog")
    }
}
```
Відмінності між конфігураціями: `applicationId` (суфікс `.dev`), `versionName` (суфікс `-dev`), назва додатка (`app_name`).

3.2. `android/app/src/main/AndroidManifest.xml`: замінити `android:label="FishLog"` на `android:label="@string/app_name"`.

3.3. `android/app/src/dev/google-services.json` і `android/app/src/prod/google-services.json` — файли з етапу 1.2 (Google-services плагін підбиває конфігурацію за flavor).

3.4. `lib/core/config/app_config.dart` — клас конфігурації з `String.fromEnvironment`:
```dart
class AppConfig {
  static const String env = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '...');
  static const bool enableLogging = bool.fromEnvironment('ENABLE_LOGGING', defaultValue: true);
}
```

3.5. `lib/main.dart` — ініціалізація `AppConfig` у `main()`. Команди запуску **без редагування коду**:
```
flutter run --flavor dev  --dart-define=APP_ENV=dev
flutter run --flavor prod --dart-define=APP_ENV=prod
```

3.6. Демонстрація відмінностей (для звіту): назва в лаунчері (`FishLog Dev` vs `FishLog`), `applicationId` у Gradle/менеджері пакетів, значення `AppConfig.env` (опціонально — маленька етикетка середовища на екрані/в логах).

### Етап 4 — в коді: тести для CI

4.1. Створити `test/` з модульними тестами чистих утиліт (`validators`, `relative_time`, `ukrainian_plural`), щоб `flutter test` проходив без Firebase.

4.2. Локально запустити `flutter analyze` і виправити критичні помилки перед пушем.

### Етап 5 — в коді: CI/CD (GitHub Actions)

5.1. `.github/workflows/ci.yml`:
- triggers: `push` на гілки `main` / `lab07`, `pull_request`, `workflow_dispatch`.
- Job `test`: Ubuntu, setup Java 17 + Flutter stable, `flutter pub get`, `flutter analyze`, `flutter test`.
- Job `build` (після `test`): `flutter build apk --flavor prod --release` — конфігурація передається через `--flavor`, код не змінюється. APK завантажується як GitHub Actions artifact.
- Job/крок `distribute`: `firebase appdistribution:distribute` з `--app $FIREBASE_APP_ID_PROD`, `--token $FIREBASE_TOKEN`, `--groups testers`.

5.2. Додати до `.gitignore`: `.env.*`, `*.jks` (залишаються локально/в Secrets).

### Етап 6 — перевірка та demonstraція

6.1. Локально запустити обидві конфігурації наemu/пристрої і порівняти назви та `applicationId`.

6.2. Закомітити і pushed — переглянути успішний CI-запуск у GitHub Actions, завантажити APK-артефакт.

6.3. (Опціонально) розповісти сборку тестувальникові через Firebase App Distribution і показати сповіщення на пошту.

---

## 4. Звіт лабораторної (вимоги методички)

Складова: титульний аркуш, тема, мета, постановка завдання, отримані результати, висновки.

У розділі «Отримані результати» надати:
- опис обох конфігурацій (`dev` / `prod`) і чим вони відрізняються;
- команди запуску обох конфігурацій;
- скріншоти/відео запусків з демонстрацією відмінностей;
- схема/список етапів CI-Workflow;
- скріншот успішної збірки у GitHub Actions;
- посилання/скріншот доставки збірки у Firebase App Distribution.

Також надати відповіді на контрольні питання 1–15 з методички.

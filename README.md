# OkiOk Support

Внутреннее Android-приложение службы поддержки OkiOk: рабочее место оператора,
старшего оператора и администратора. Написано на Flutter и работает поверх
существующей OkiOk CMS (Node.js/Express + PostgreSQL).

Приложение не создаёт собственную базу пользователей и не дублирует
бизнес-логику: все обращения, профили, объявления, платежи и права приходят из
CMS. Клиент только отображает данные и отправляет действия, каждое из которых
повторно проверяется сервером.

> Приложение предназначено для сотрудников поддержки. Обычный пользователь
> OkiOk не сможет войти: сервер проверяет роль (`operator`,
> `senior_operator`, `admin`).

**Версия:** `1.0.0+1`. Совместимость и изменения см. в [CHANGELOG.md](CHANGELOG.md).

---

## Возможности

### Главная панель
- Счётчики очереди: новые, мои, в работе, ожидают пользователя, ожидают
  администратора, просроченные, решённые, срочные.
- Статистика за день: создано, закрыто, мои решённые, среднее время первого
  ответа.
- Быстрые действия: поиск пользователя, объявления, модерация, платёж, новое
  обращение, запросы администратору.

### Обращения (тикеты)
- Очередь с фильтрами по статусу, приоритету, категории и назначению; поиск по
  номеру `OK-XXXXXXXX`, теме, имени, email, телефону.
- Карточка: статус, приоритет, SLA, пользователь, ответственный, история
  действий, связанные запросы администратору.
- Назначение на себя, передача, смена приоритета/статуса/категории, закрытие и
  переоткрытие.
- Переписка с пользователем, вложения, быстрые ответы, внутренние заметки.
- Статусы: новое, открыто, в работе, ожидает пользователя, ожидает
  администратора, решено, закрыто. Приоритеты: обычный, высокий, критический.

### Пользователи
- Поиск по ID, телефону, email, имени или логину.
- Карточка 360°: баланс/холд/бонусы, магазины, счётчики, платежи, проводки,
  обращения, объявления, запросы администратору, действия сотрудников.
- Блокировка/разблокировка, редактирование профиля и корректировка баланса
  администратором, создание обращения от имени пользователя.

### Объявления
- Поиск и фильтры, галерея, автор, описание, цена, история модерации, жалобы.
- Одобрение, отклонение (с причиной), скрытие/восстановление, редактирование
  допустимых полей, удаление с уведомлением владельца.

### Платежи и финансы
- Поиск платежей, карточка с проводками и связанными запросами.
- Возврат платежа администратором; оператор только создаёт запрос.

### Запросы администратору
- Создаются из обращения, содержат причину и параметры операции.
- Администратор одобряет или отклоняет запрос; сервер исполняет операцию
  только после явного одобрения и защищает её от повторного выполнения.

### Модерация
- Жалобы на контент и отзывы с действиями по правам.

### Администрирование
- Сотрудники, роли `operator` / `senior_operator` / `admin`, granular-права.
- Статистика операторов и журнал аудита.

### Уведомления
- Реальное время по WebSocket, локальные уведомления Android, RuStore Push.
- Настройки звука, вибрации и режима.

---

## Требования

| Компонент | Версия |
|---|---|
| Flutter | 3.50+ (проект проверен на 3.50.3) |
| Dart | 3.14+ |
| Android SDK | compileSdk 37, minSdk 24, targetSdk 36 |
| JDK | 17 |
| Backend | OkiOk CMS с модулем поддержки (Node.js 20+, PostgreSQL 14+) |

---

## Быстрый старт

```bash
git clone https://github.com/pacasela/okiok-support.git
cd okiok-support
flutter pub get
flutter run --dart-define=API_BASE_URL=https://your-cms.example/api
```

Для эмулятора Android, если CMS запущена на компьютере:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3021/api
```

Для реального сервера `API_BASE_URL` передаётся при сборке или запуске.
Значение по умолчанию в коде — заглушка `https://your-cms.example/api`.

### Подключение к своему backend

Приложению нужен CMS-инстанс с модулем поддержки (маршруты `/api/support/*`,
`/api/admin-requests/*` и расширения `/api/conversations/*`). Модуль входит в
репозиторий OkiOk CMS: миграция `db/migrations/113_support_desk.sql` и
`server/routes/support.js`, `server/routes/adminRequests.js`,
`server/permissions.js`.

Если маршрутов нет, экраны данных покажут «Маршрут не найден» (404) — это
признак, что backend старше клиента.

Требования к серверу:
- вход сотрудника через `POST /api/auth/login` (JWT);
- роль в `profiles.role` — `operator`, `senior_operator` или `admin`;
- `GET /api/support/me` возвращает профиль и список прав;
- WebSocket `/ws` для реального времени (адрес выводится из `API_BASE_URL`:
  `https://host/api` → `wss://host/ws`).

---

## Интеграция в свой проект

Приложение можно использовать как основу для собственного внутреннего клиента.

- **Дизайн-система** живёт в `lib/core/theme` и `lib/core/widgets` и не зависит
  от API: токены OkiOk, светлая и тёмная темы, готовые карточки, чипы, поля и
  шторки.
- **Слой API** (`lib/core/api`) — тонкая обёртка над Dio с единой обработкой
  ошибок и Bearer-токеном. Замените `apiBaseUrlProvider` на свой адрес.
- **Авторизация** (`lib/core/auth`) хранит токен в `flutter_secure_storage` и
  завершает сессию по 401 или после 30 минут неактивности.
- **Фичи** (`lib/features/*`) разделены на `data/` (модели, репозитории,
  провайдеры Riverpod) и `presentation/` (экраны, виджеты). Чтобы подключить
  свой backend, замените реализации репозиториев, сохранив модели.
- **Права** (`lib/core/security/permissions.dart`) повторяют серверный каталог
  прав. Клиент использует их только для скрытия UI; решения всегда принимает
  сервер.

---

## Настройка Android

### Своё имя пакета

`applicationId` (Android package) должен быть уникальным в RuStore и Google
Play. Имя Dart-пакета в `pubspec.yaml` на это не влияет.

1. `android/app/build.gradle.kts`:

```kotlin
android {
    namespace = "ru.example.support"
    defaultConfig {
        applicationId = "ru.example.support"
    }
}
```

2. Переименуйте `MainActivity.kt` под новый пакет:

```
android/app/src/main/kotlin/ru/example/support/MainActivity.kt
```

```kotlin
package ru.example.support
```

Каталог должен совпадать с `namespace`, иначе `.MainActivity` из манифеста
не найдётся.

3. В `AndroidManifest.xml` замените action кастомного intent-фильтра:

```xml
<action android:name="ru.example.support.OPEN" />
```

и при необходимости `android:label`.

4. Синхронно переименуйте MethodChannel push-а:
   `lib/core/push/push_service.dart` и `MainActivity.kt`:
   `ru.okiok.okiok_support/push` → `ru.example.support/push`.

5. Создайте новый keystore и `android/key.properties` (см. ниже): у нового
   пакета будет новый отпечаток подписи.

6. Создайте новый push-проект RuStore под новый пакет и отпечаток, впишите
   project id в `android/gradle.properties` и сервисный токен в `server/.env`
   вашей CMS.

7. Пересоберите:

```bash
flutter clean
flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=https://your-cms.example/api
```

Старое приложение на устройстве останется отдельным: Android считает разные
`applicationId` разными приложениями.

### Подпись приложения

1. Создайте keystore:

```bash
keytool -genkeypair -v -keystore android/app/my-release.jks \
  -alias my_key -keyalg RSA -keysize 2048 -validity 10000
```

2. Создайте `android/key.properties` (файл в `.gitignore`):

```properties
storePassword=...
keyPassword=...
keyAlias=my_key
storeFile=my-release.jks
```

Без `key.properties` release-сборка подписывается debug-ключом.

### RuStore Push (опционально)

1. Создайте push-проект в RuStore Console для вашего пакета и подписи.
2. Укажите project id в `android/gradle.properties`:

```properties
rustorePushProjectId=ваш_project_id
```

3. На сервере CMS задайте сервисный токен проекта:
   `RUSTORE_PUSH_SUPPORT_PROJECT_ID` и `RUSTORE_PUSH_SUPPORT_TOKEN` в
   `server/.env` (никогда не коммитьте их).

Если `rustorePushProjectId` пуст, RuStore SDK не инициализируется, а приложение
продолжает работать с WebSocket и локальными уведомлениями.

### Иконка

Исходное изображение лежит в `assets/icon/app_icon.png`. Перегенерировать
Android-иконки:

```bash
dart run flutter_launcher_icons
```

---

## Сборка APK

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://your-cms.example/api
```

Готовый файл: `build/app/outputs/flutter-apk/app-release.apk`.

Особенности конфигурации, которые не стоит убирать:
- `compileSdk = 37` — требование `flutter_local_notifications` и
  `androidx.core` 1.19;
- `isMinifyEnabled = false` для release — R8 без keep-правил вырезает
  Room/WorkManager и приложение падает на старте;
- фиксация `desugar_jdk_libs` 2.1.5 в `android/build.gradle.kts`;
- отключение lint-задач плагинов (баг lint в AGP 9);
- `android.overridePathCheck=true` в `android/gradle.properties` нужен только
  при сборке из каталога с кириллицей.

---

## Тестирование

```bash
flutter analyze
flutter test
```

Покрыты: парсинг моделей, фильтры, права ролей, форматирование, виджеты
дизайн-системы, обе темы, экран входа и валидация формы.

---

## Архитектура

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── api/            Dio-клиент, ApiException
│   ├── auth/           вход, модели, secure storage
│   ├── notifications/  локальные уведомления и настройки
│   ├── push/           RuStore Push
│   ├── realtime/       WebSocket-клиент
│   ├── routing/        go_router
│   ├── security/       права, таймаут сессии
│   ├── storage/        SharedPreferences
│   ├── theme/          токены, light/dark
│   ├── utils/
│   └── widgets/        дизайн-система
└── features/
    ├── auth, shell, dashboard, tickets, chat, users, listings,
    ├── payments, admin_requests, moderation, notifications,
    └── staff, profile
```

Стек: Material 3 (`material_ui`), Riverpod 3, Dio, go_router,
flutter_secure_storage, web_socket_channel, flutter_rustore_push.

---

## Безопасность

- Токен сессии хранится только в `flutter_secure_storage`.
- Автоматический выход по 401 и после 30 минут неактивности.
- В приложении нет секретов API и ключей; серверные токены живут в
  `server/.env` CMS.
- Release-трафик только по HTTPS; cleartext разрешён лишь для localhost.
- Внутренние заметки и их вложения не попадают в пользовательскую переписку.
- `allowBackup=false`.
- Клиент не является источником истины для прав.

---

## Решение проблем

| Симптом | Причина / решение |
|---|---|
| «Маршрут не найден» после входа | Backend CMS без модуля поддержки или старая версия |
| «Доступ разрешён только сотрудникам» | У аккаунта нет роли сотрудника |
| Приложение падает на старте | Не отключайте `isMinifyEnabled = false` без keep-правил |
| Ошибка AOT `app.dill` | Соберите из пути без кириллицы (или включите `android.overridePathCheck`) |
| Push не приходит | Нет `rustorePushProjectId`, RuStore не установлен или сервисный токен не задан на сервере |

---

## Лицензия

MIT (см. `LICENSE`). Код можно свободно использовать, изменять и распространять,
в том числе в коммерческих проектах, без оплаты. Единственное условие —
сохранить текст лицензии и уведомление об авторских правах.

---

## Оставшиеся задачи

- Финальная проверка фонового push на реальном устройстве.

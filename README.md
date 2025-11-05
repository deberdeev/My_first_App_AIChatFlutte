## AIChatFlutter (многостраничная версия)

Мультиплатформенное Flutter‑приложение для общения с ИИ с поддержкой провайдеров OpenRouter и VseGPT, статистикой использования токенов и графиком расходов по дням. Реализована многостраничная архитектура, локальное хранение настроек и аналитики, а также динамическая загрузка доступных моделей с поиском по имени.

- Исходный проект-референс: [neuro-fill/AIChatFlutter](https://github.com/neuro-fill/AIChatFlutter)

### Основные возможности
- Главная: чат (отправка сообщений, получение ответов), индикатор отправки.
- Настройки:
  - Выбор провайдера: OpenRouter или VseGPT.
  - Ввод API‑ключей для каждого провайдера.
  - Выбор модели:
    - Динамический список доступных моделей с API провайдера.
    - Полнотекстовый поиск (Autocomplete) по подстроке без учета регистра.
    - Кнопка обновления списка моделей и индикатор загрузки.
    - Возможность ввести произвольный идентификатор модели ("Другая…").
  - Параметры генерации: max_tokens, temperature.
  - Тарифы за 1000 токенов: USD (для OpenRouter) и RUB (для VseGPT) — для расчета стоимости сообщений.
- Статистика токенов: агрегированные prompt/completion/total по моделям, суммарные расходы (USD и RUB отдельно).
- График расходов по дням: столбчатая диаграмма с переключателем валюты USD/RUB.

### Архитектура проекта
```
lib/
  api/openrouter_client.dart        # Вызовы API (chat/completions, models)
  app.dart                          # MaterialApp, MultiProvider, нижняя навигация (4 экрана)
  main.dart                         # Точка входа, загрузка env, запуск приложения
  models/
    message.dart                    # Сообщение чата
    provider_type.dart              # Тип провайдера (OpenRouter | VseGPT)
    usage_record.dart               # Запись аналитики (дата, модель, токены, стоимость)
  providers/
    app_settings_provider.dart      # Настройки: провайдер, ключи, модель, параметры, цены
    analytics_provider.dart         # Аналитика (агрегации для UI)
    chat_provider.dart              # Диалог: отправка, запись аналитики
  screens/
    home_screen.dart                # Главная (чат)
    settings_screen.dart            # Настройки + поиск и выбор модели
    stats_screen.dart               # Статистика по моделям
    expenses_chart_screen.dart      # График расходов по дням (fl_chart)
  services/
    analytics_service.dart          # Агрегации: по моделям, по дням
    storage_service.dart            # Локальное JSON-хранилище
env                                   # Файл окружения с ключом OPENROUTER_API_KEY
```

### Навигация
- Нижняя панель (NavigationBar) на 4 вкладки: Главная, Настройки, Статистика, График.
- Отрисовка через IndexedStack для сохранения состояния экранов при переключении.

### Провайдеры и API
- Базовые URL:
  - OpenRouter: `https://openrouter.ai/api/v1`
  - VseGPT: `https://api.vsetgpt.ru/v1`
- Авторизация: заголовок `Authorization: Bearer <API_KEY>`.
- Эндпоинты:
  - Chat: `POST /chat/completions`
  - Models: `GET /models`

### Модели: динамическая загрузка и поиск
- `GET /models` выполняется при старте, смене провайдера/ключа и по кнопке обновления.
- Autocomplete по подстроке без учета регистра (например, «free»).
- При ошибке отображается сообщение и используется запасной список.

### Сообщения, стоимость и аналитика
- После каждого ответа API записывается UsageRecord (дата, провайдер, модель, токены, стоимость). Валюта: USD (OpenRouter) или RUB (VseGPT).
- Стоимость: `(totalTokens / 1000) * pricePer1K`, где `pricePer1K` задается в «Настройках» отдельно для USD и RUB.

### Установка и запуск
1) Установите Flutter SDK.
2) Откройте проект: `C:\Users\User\Study\my_first_app`
3) Создайте файл `env` в корне проекта со строкой:
```
OPENROUTER_API_KEY=Ваш_API_KEY
```
4) Установите зависимости:
```
flutter pub get
```
5) Запуск (CLI):
```
flutter emulators --launch Medium_Phone
flutter run -d emulator-5554 -t lib/main.dart
```
6) Запуск (Android Studio): File → Open → выберите папку проекта → Device Manager → запустите AVD → Run рядом с `lib/main.dart`.

### Примечания
- INTERNET‑разрешение добавлено в `android/app/src/main/AndroidManifest.xml`.
- Файл окружения — `env`; `.env` не используется.
- Цены за 1K токенов задаются в «Настройках» для корректного расчета расходов.

### Устранение неполадок
- Ошибка ассета `.env`: используйте файл `env`.
- Ошибка API 402 (OpenRouter): недостаточно кредитов — проверьте ключ/счет, либо смените провайдера/модель.
- Эмулятор не запускается: перезапустите ADB, выполните cold boot AVD с `-wipe-data -no-snapshot -gpu angle_indirect`.

### Безопасность ключей
- Не храните реальные ключи в репозитории. Для продакшн используйте безопасные хранилища.

### Благодарности
- Идеи и структура: [neuro-fill/AIChatFlutter](https://github.com/neuro-fill/AIChatFlutter)


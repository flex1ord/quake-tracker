# Quake Tracker

Трекер землетрясений на Flutter. Данные — [USGS Earthquake API](https://earthquake.usgs.gov/fdsnws/event/1/):
публичный GeoJSON без ключа и регистрации.

## Что умеет

- Лента событий за час / сутки / неделю / месяц с фильтром по магнитуде и
  сортировкой «сначала свежие» или «сначала сильные»
- Офлайн-первый кэш: лента читается из SQLite, сеть только доливает свежее
- Деталка события: координаты, глубина, интенсивность, PAGER-алерт, цунами
- Настройки: порог уведомлений, интервал фоновой синхронизации, тема
- Фоновый поллинг USGS и пуши через FCM — каждый в своём изоляте

## Стек

| Слой | Чем |
| --- | --- |
| Состояние | `flutter_bloc`, только Cubit |
| БД | Drift (SQLite, WAL, доступ из нескольких изолятов) |
| Сеть | Dio |
| Навигация | go_router |
| DI | get_it |
| Фон | firebase_messaging + workmanager |
| Тяжёлый JSON | `Isolate.run` |

## Запуск

```bash
flutter pub get
dart run build_runner build          # кодогенерация Drift
flutter run                          # Windows десктоп удобнее всего для разработки
```

Тесты и анализ:

```bash
flutter analyze
flutter test
```

### Про Firebase

`google-services.json` в репозиторий не кладём. Без него Firebase не стартует,
и приложение это переживает: FCM и workmanager просто не поднимаются, лента
работает от сети. Инициализация обёрнута в try/catch в `main.dart`.

## Структура

```
lib/
├── app/          # MaterialApp, роутер, тема
├── core/         # ошибки, сеть, БД, фоновые изоляты, DI
├── shared/       # переиспользуемые виджеты и расширения
└── features/
    ├── quake_feed/   # data / domain / presentation
    └── settings/     # data / domain / presentation
```

Правила слоёв, state management и работы с изолятами — в [AGENTS.md](AGENTS.md).

## Данные

USGS не требует ключа и разрешает использовать фиды свободно; в деталке
события всегда есть ссылка на первоисточник.

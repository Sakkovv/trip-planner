# Trip & Meal Planner

Кроссплатформенное Flutter-приложение для планирования поездок и подбора рецептов с офлайн-кэшированием, локальным хранением настроек и защищённой авторизацией.

## Архитектура и стек
- **Слои:** `lib/core/` (сеть, исключения, хранилища, общие виджеты) и `lib/features/` (`auth`, `meals`, `trips`, `settings`).
- **State Management:** `Provider` (`ChangeNotifier`, `context.watch` / `context.read`).
- **API и хранилища:** TheMealDB API, MockAPI, `http`, `flutter_secure_storage`, `shared_preferences`, `path_provider`.

## Запуск и тестирование
```bash
flutter pub get
flutter analyze
flutter test
flutter run
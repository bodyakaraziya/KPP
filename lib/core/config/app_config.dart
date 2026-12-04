/// Конфігурація середовища виконання (dev / prod).
///
/// Значення беруться з `--dart-define` при збірці / запуску Flutter.
/// Наприклад:
///   flutter run --flavor dev  --dart-define=APP_ENV=dev
///   flutter run --flavor prod --dart-define=APP_ENV=prod
class AppConfig {
  /// Поточне середовище: 'dev' або 'prod'.
  static const String env = String.fromEnvironment('APP_ENV', defaultValue: 'dev');

  /// Базова URL API.
  static const String apiBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: 'https://api.fishlog.example.com');

  /// Увімкнути розширене логування.
  static const bool enableLogging =
      bool.fromEnvironment('ENABLE_LOGGING', defaultValue: true);

  AppConfig._();
}

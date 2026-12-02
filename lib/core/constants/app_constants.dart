/// Global application constants.
class AppConstants {
  AppConstants._();

  static const String appName = 'NBSE Connect';
  static const String appVersion = '1.0.0';

  // Network timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  // Local Storage / Shared Preferences Keys
  static const String keyAuthToken = 'auth_token';
  static const String keyThemeMode = 'theme_mode';
  static const String keyUserData = 'user_data';
}

/// Backend REST API endpoints.
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.nbseconnect.org/v1';

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String profile = '/auth/profile';

  // Feature endpoints
  static const String announcements = '/announcements';
  static const String notifications = '/notifications';
  static const String results = '/results';
  static const String notificationsCount = '/notifications/unread-count';
}

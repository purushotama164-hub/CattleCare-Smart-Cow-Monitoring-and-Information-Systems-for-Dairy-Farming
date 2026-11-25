class AppConstants {
  static const String appTitle = 'CattleCare';
  static const String appSubtitle = 'Smart Cow Monitoring System';

  // Configurable base URL with smart fallback for Android (127.0.0.1 <-> 10.0.2.2)
  static String _activeBaseUrl = 'http://127.0.0.1:8000/api/v1';

  static String get apiBaseUrl => _activeBaseUrl;

  static void setBaseUrl(String url) {
    _activeBaseUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  static const List<String> defaultCandidateBaseUrls = [
    'http://127.0.0.1:8000/api/v1',
    'http://10.0.2.2:8000/api/v1',
  ];

  static const String customServerUrlKey = 'custom_server_base_url';
  static const String tokenKey = 'jwt_auth_token';
  static const String userEmailKey = 'logged_user_email';
  static const String userNameKey = 'logged_user_name';
  static const String userRoleKey = 'logged_user_role';
  static const String userUniqueIdKey = 'logged_user_unique_id';
}
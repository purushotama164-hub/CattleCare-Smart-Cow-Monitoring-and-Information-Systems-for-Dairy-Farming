class AppConstants {
  static const String appTitle = 'CattleCare';
  static const String appSubtitle = 'Smart Cow Monitoring System';

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  // Configurable base URL with smart failover (LAN Wi-Fi <-> USB 127.0.0.1 <-> Emulator 10.0.2.2)
  static String _activeBaseUrl =
      _envBaseUrl.isNotEmpty ? normalizeBaseUrl(_envBaseUrl) : 'http://10.150.167.223:8000/api/v1';

  static String get apiBaseUrl => _activeBaseUrl;

  static void setBaseUrl(String url) {
    final normalized = normalizeBaseUrl(url);
    if (normalized.isNotEmpty) {
      _activeBaseUrl = normalized;
    }
  }

  /// Normalizes user input such as "10.150.167.223", "10.150.167.223:8000",
  /// or "http://10.150.167.223:8000/" into "http://10.150.167.223:8000/api/v1".
  static String normalizeBaseUrl(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return '';
    if (!s.startsWith('http://') && !s.startsWith('https://')) {
      s = 'http://$s';
    }
    s = s.replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(s);
    if (uri == null || uri.host.isEmpty) return s;

    // Default backend port is 8000 if user entered only an IP/host
    final effectivePort = uri.hasPort
        ? uri.port
        : (uri.scheme == 'http' ? 8000 : null);
    var path = uri.path.replaceAll(RegExp(r'/+$'), '');
    if (path.isEmpty) {
      path = '/api/v1';
    } else if (!path.endsWith('/api/v1')) {
      path = '$path/api/v1';
    }

    return Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: effectivePort,
      path: path,
    ).toString();
  }

  static const String defaultLanBaseUrl = 'http://10.150.167.223:8000/api/v1';

  static const List<String> defaultCandidateBaseUrls = [
    defaultLanBaseUrl,
    'http://127.0.0.1:8000/api/v1',
    'http://10.0.2.2:8000/api/v1',
    'http://10.10.64.150:8000/api/v1',
  ];

  static const String customServerUrlKey = 'custom_server_base_url';
  static const String tokenKey = 'jwt_auth_token';
  static const String userEmailKey = 'logged_user_email';
  static const String userNameKey = 'logged_user_name';
  static const String userRoleKey = 'logged_user_role';
  static const String userUniqueIdKey = 'logged_user_unique_id';
}
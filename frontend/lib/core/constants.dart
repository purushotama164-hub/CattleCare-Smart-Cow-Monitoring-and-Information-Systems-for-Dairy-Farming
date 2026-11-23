import 'package:flutter/foundation.dart';

class AppConstants {
  static const String appTitle = 'CattleCare';
  static const String appSubtitle = 'Smart Cow Monitoring System';

  static String get apiBaseUrl {
    // 127.0.0.1 works seamlessly across web, desktop, and Android (via adb reverse)
    return 'http://127.0.0.1:8000/api/v1';
  }

  static const String tokenKey = 'jwt_auth_token';
  static const String userEmailKey = 'logged_user_email';
  static const String userNameKey = 'logged_user_name';
  static const String userRoleKey = 'logged_user_role';
  static const String userUniqueIdKey = 'logged_user_unique_id';
}
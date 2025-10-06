import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static const String _currentUserEmailKey = 'current_user_email';
  static const String _currentUserNameKey = 'current_user_name';
  static const String _currentUserRoleKey = 'current_user_role';
  static const String _rememberMeKey = 'remember_me';
  static const String _savedEmailKey = 'saved_email';
  static const String _savedPasswordKey = 'saved_password';

  static Future<void> setCurrentUser({
    required String email,
    required String name,
    required String role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserEmailKey, email);
    await prefs.setString(_currentUserNameKey, name);
    await prefs.setString(_currentUserRoleKey, role);
  }

  static Future<String?> getCurrentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserEmailKey);
  }

  static Future<String?> getCurrentUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserNameKey);
  }

  static Future<String?> getCurrentUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserRoleKey);
  }

  static Future<bool> isAdmin() async {
    final role = await getCurrentUserRole();
    // Only users with role 'admin' are admins
    return role == 'admin';
  }

  static Future<void> clearCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserEmailKey);
    await prefs.remove(_currentUserNameKey);
    await prefs.remove(_currentUserRoleKey);
  }

  // Remember Me functionality
  static Future<void> setRememberMe(bool rememberMe) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberMeKey, rememberMe);
  }

  static Future<bool> getRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_rememberMeKey) ?? false;
  }

  static Future<void> saveCredentials({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_savedEmailKey, email);
    await prefs.setString(_savedPasswordKey, password);
  }

  static Future<Map<String, String?>> getSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'email': prefs.getString(_savedEmailKey),
      'password': prefs.getString(_savedPasswordKey),
    };
  }

  static Future<void> clearSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_savedEmailKey);
    await prefs.remove(_savedPasswordKey);
    await prefs.remove(_rememberMeKey);
  }

  static Future<bool> hasValidSavedCredentials() async {
    final rememberMe = await getRememberMe();
    if (!rememberMe) return false;

    final credentials = await getSavedCredentials();
    return credentials['email'] != null &&
        credentials['email']!.isNotEmpty &&
        credentials['password'] != null &&
        credentials['password']!.isNotEmpty;
  }

  static Future<bool> isUserLoggedIn() async {
    final email = await getCurrentUserEmail();
    return email != null && email.isNotEmpty;
  }

  static Future<bool> shouldAutoLogin() async {
    // Check if user is already logged in
    final isLoggedIn = await isUserLoggedIn();
    if (isLoggedIn) {
      return true;
    }

    // Check if "Remember Me" is enabled and has valid credentials
    return await hasValidSavedCredentials();
  }

  static Future<void> logout() async {
    // Clear all user data and saved credentials
    await clearCurrentUser();
    await clearSavedCredentials();
  }
}

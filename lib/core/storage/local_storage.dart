import 'package:shared_preferences/shared_preferences.dart';
import '../../app/constants/app_constants.dart';

/// Clean abstraction over SharedPreferences for persisting auth credentials and app state.
class LocalStorage {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Token storage
  static Future<bool> saveToken(String token) async {
    await init();
    return _prefs!.setString(AppConstants.tokenKey, token);
  }

  static String? getToken() {
    return _prefs?.getString(AppConstants.tokenKey);
  }

  static bool hasToken() {
    final token = getToken();
    return token != null && token.isNotEmpty;
  }

  // User profile JSON caching
  static Future<bool> saveUserData(String jsonString) async {
    await init();
    return _prefs!.setString(AppConstants.userDataKey, jsonString);
  }

  static String? getUserData() {
    return _prefs?.getString(AppConstants.userDataKey);
  }

  // Profile completion flag
  static Future<bool> setProfileCompleted(bool completed) async {
    await init();
    return _prefs!.setBool(AppConstants.isProfileCompleteKey, completed);
  }

  static bool isProfileCompleted() {
    return _prefs?.getBool(AppConstants.isProfileCompleteKey) ?? false;
  }

  // Clear all storage on logout
  static Future<void> clearAuthData() async {
    await init();
    await _prefs!.remove(AppConstants.tokenKey);
    await _prefs!.remove(AppConstants.userDataKey);
    await _prefs!.remove(AppConstants.isProfileCompleteKey);
  }
}

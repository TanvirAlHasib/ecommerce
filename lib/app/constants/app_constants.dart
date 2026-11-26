/// App-wide static constants.
class AppConstants {
  AppConstants._();

  static const String appName = 'CraftyBay';
  static const String appVersion = 'Version 1.0';

  // Network timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // OTP Timer
  static const int otpExpireDurationSeconds = 120;

  // Storage keys
  static const String tokenKey = 'user_auth_token';
  static const String userDataKey = 'user_cached_profile';
  static const String isProfileCompleteKey = 'is_profile_complete';

  // Default dimensions
  static const double defaultPadding = 16.0;
  static const double cardBorderRadius = 12.0;
  static const double buttonBorderRadius = 8.0;
}

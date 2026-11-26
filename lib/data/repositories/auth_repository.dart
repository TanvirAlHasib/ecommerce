import 'dart:convert';
import '../../app/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../../core/storage/local_storage.dart';
import '../models/user_model.dart';

/// Repository for handling authentication, OTP verification, and user profiles.
class AuthRepository {
  /// Sign in with email and password
  Future<ApiResponse<UserModel>> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.post(
      ApiConstants.login,
      body: {
        'email': email,
        'password': password,
      },
    );

    if (response.isSuccess && response.data != null) {
      final data = response.data;
      String? token;
      Map<String, dynamic> userMap = {};

      if (data is Map<String, dynamic>) {
        token = data['token'] ?? data['data']?['token'];
        userMap = data['data'] is Map<String, dynamic> ? data['data'] : data;
      }

      if (token != null) {
        await LocalStorage.saveToken(token);
      }

      final user = UserModel.fromJson(userMap, token);
      await LocalStorage.saveUserData(jsonEncode(user.toJson()));
      return ApiResponse.success(user, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Login failed. Please check your credentials.',
      statusCode: response.statusCode,
    );
  }

  /// Sign up a new user
  Future<ApiResponse<UserModel>> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
    String? city,
    String? address,
    String? avatarUrl,
  }) async {
    final response = await ApiClient.post(
      ApiConstants.signup,
      body: {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'password': password,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (city != null && city.isNotEmpty) 'city': city,
        if (address != null && address.isNotEmpty) 'address': address,
        if (avatarUrl != null && avatarUrl.isNotEmpty) 'avatar_url': avatarUrl,
      },
    );

    if (response.isSuccess && response.data != null) {
      final data = response.data;
      String? token;
      Map<String, dynamic> userMap = {};

      if (data is Map<String, dynamic>) {
        token = data['token'] ?? data['data']?['token'];
        userMap = data['data'] is Map<String, dynamic> ? data['data'] : data;
      }

      if (token != null) {
        await LocalStorage.saveToken(token);
      }

      final user = UserModel.fromJson(userMap, token);
      return ApiResponse.success(user, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Signup failed.',
      statusCode: response.statusCode,
    );
  }

  /// Verify 4-digit OTP code
  Future<ApiResponse<String>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final response = await ApiClient.post(
      ApiConstants.verifyOtp,
      body: {
        'email': email,
        'otp': otp,
      },
    );

    if (response.isSuccess && response.data != null) {
      String? token;
      if (response.data is Map) {
        token = response.data['token'] ?? response.data['data']?['token'] ?? response.data['data'];
      } else if (response.data is String) {
        token = response.data;
      }

      if (token != null && token.isNotEmpty) {
        await LocalStorage.saveToken(token);
        return ApiResponse.success(token, statusCode: response.statusCode);
      }
      return ApiResponse.success('Verified successfully', statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Invalid OTP code. Please try again.',
      statusCode: response.statusCode,
    );
  }

  /// Resend verification OTP code
  Future<ApiResponse<bool>> resendOtp({required String email}) async {
    final response = await ApiClient.post(
      ApiConstants.resendOtp,
      body: {'email': email},
    );

    if (response.isSuccess) {
      return ApiResponse.success(true, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to resend OTP.',
      statusCode: response.statusCode,
    );
  }

  /// Fetch authenticated user profile
  Future<ApiResponse<UserModel>> getProfile() async {
    final response = await ApiClient.get(ApiConstants.profile);

    if (response.isSuccess && response.data != null) {
      final data = response.data;
      Map<String, dynamic> userMap = {};
      if (data is Map<String, dynamic>) {
        userMap = data['data'] is Map<String, dynamic> ? data['data'] : data;
      }

      final user = UserModel.fromJson(userMap, LocalStorage.getToken());
      await LocalStorage.saveUserData(jsonEncode(user.toJson()));
      return ApiResponse.success(user, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Unable to fetch user profile.',
      statusCode: response.statusCode,
    );
  }

  /// Update user profile details
  Future<ApiResponse<UserModel>> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? city,
    String? address,
    String? avatarUrl,
  }) async {
    final response = await ApiClient.patch(
      ApiConstants.profile,
      body: {
        if (firstName != null) 'first_name': firstName,
        if (lastName != null) 'last_name': lastName,
        if (phone != null) 'phone': phone,
        if (city != null) 'city': city,
        if (address != null) 'address': address,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      },
    );

    if (response.isSuccess && response.data != null) {
      final data = response.data;
      Map<String, dynamic> userMap = {};
      if (data is Map<String, dynamic>) {
        userMap = data['data'] is Map<String, dynamic> ? data['data'] : data;
      }

      final user = UserModel.fromJson(userMap, LocalStorage.getToken());
      await LocalStorage.saveUserData(jsonEncode(user.toJson()));
      await LocalStorage.setProfileCompleted(true);
      return ApiResponse.success(user, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to update profile.',
      statusCode: response.statusCode,
    );
  }
}

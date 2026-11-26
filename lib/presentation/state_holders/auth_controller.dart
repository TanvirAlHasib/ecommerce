import 'package:flutter/material.dart';
import '../../core/storage/local_storage.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

/// State controller managing authentication and user session.
class AuthController extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  bool _isLoading = false;
  String? _errorMessage;
  UserModel? _user;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserModel? get user => _user;
  bool get isLoggedIn => LocalStorage.hasToken();

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Sign in with email and password
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    final response = await _authRepository.login(email: email, password: password);
    _setLoading(false);

    if (response.isSuccess && response.data != null) {
      _user = response.data;
      notifyListeners();
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  /// Verify 4-digit OTP code
  Future<bool> verifyOtp({
    required String email,
    required String otp,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    final response = await _authRepository.verifyOtp(email: email, otp: otp);
    _setLoading(false);

    if (response.isSuccess) {
      // Refresh profile after verification
      await getProfile();
      notifyListeners();
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  /// Resend verification OTP code
  Future<bool> resendOtp(String email) async {
    _setLoading(true);
    _errorMessage = null;

    final response = await _authRepository.resendOtp(email: email);
    _setLoading(false);

    if (response.isSuccess) {
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  /// Fetch user profile
  Future<void> getProfile() async {
    if (!isLoggedIn) return;

    final response = await _authRepository.getProfile();
    if (response.isSuccess && response.data != null) {
      _user = response.data;
      notifyListeners();
    }
  }

  /// Complete or update user profile
  Future<bool> completeProfile({
    required String firstName,
    required String lastName,
    required String phone,
    required String city,
    required String address,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    final response = await _authRepository.updateProfile(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      city: city,
      address: address,
    );
    _setLoading(false);

    if (response.isSuccess && response.data != null) {
      _user = response.data;
      notifyListeners();
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  /// Clear token and profile on logout
  Future<void> logout() async {
    await LocalStorage.clearAuthData();
    _user = null;
    notifyListeners();
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pakistanone/features/alerts/services/alerts_push.dart';
import 'package:pakistanone/features/auth/services/auth_service.dart';
import 'package:pakistanone/features/auth/models/login_request_model.dart';
import 'package:pakistanone/features/auth/models/register_request_model.dart';
import 'package:pakistanone/features/auth/models/forgot_password_request_model.dart';
import 'package:pakistanone/features/auth/models/verify_otp_request_model.dart';
import 'package:pakistanone/features/auth/models/reset_password_request_model.dart';
import 'package:pakistanone/shared/models/user_model.dart';
import 'package:pakistanone/core/utils/secure_storage_util.dart';

enum AuthState { initializing, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String? _errorMessage;
  String? _recoveryEmail; // To hold the email for OTP verification later
  String? _recoveryOtp; // To hold the OTP for password reset later
  UserModel? _user;
  AuthState _authState = AuthState.unauthenticated;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get recoveryEmail => _recoveryEmail;
  UserModel? get user => _user;
  bool get isAuthenticated => _authState == AuthState.authenticated;
  AuthState get authState => _authState;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = LoginRequestModel(email: email, password: password);
      final response = await _authService.login(request);

      if (response.token.isNotEmpty) {
        await SecureStorageUtil.saveToken(response.token);
        await checkSession(); // Load profile and validate session immediately
        _isLoading = false;
        notifyListeners();
        return isAuthenticated;
      } else {
        _errorMessage = 'Invalid token received';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      // Remove "Exception: " prefix if present for cleaner UI
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginWithGoogle(String idToken) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authService.loginWithGoogle(idToken);

      if (response.token.isNotEmpty) {
        await SecureStorageUtil.saveToken(response.token);
        await checkSession(); // Load profile and validate session immediately
        _isLoading = false;
        notifyListeners();
        return isAuthenticated;
      } else {
        _errorMessage = 'Invalid token received from backend';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      // Remove "Exception: " prefix if present for cleaner UI
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String fullName, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = RegisterRequestModel(
        fullName: fullName,
        email: email,
        password: password,
      );
      await _authService.register(request);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      // Remove "Exception: " prefix if present for cleaner UI
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = ForgotPasswordRequestModel(email: email);
      await _authService.forgotPassword(request);

      _recoveryEmail =
          email; // Store the email so OTP screen can use it if needed
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyOtp(String otp) async {
    if (_recoveryEmail == null || _recoveryEmail!.isEmpty) {
      _errorMessage =
          'Email address not found. Please restart the forgot password process.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = VerifyOtpRequestModel(email: _recoveryEmail!, otp: otp);
      await _authService.verifyOtp(request);

      _recoveryOtp = otp; // Cache OTP for the reset step
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword(String newPassword) async {
    if (_recoveryEmail == null ||
        _recoveryEmail!.isEmpty ||
        _recoveryOtp == null ||
        _recoveryOtp!.isEmpty) {
      _errorMessage =
          'Missing recovery data. Please restart the password reset process.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = ResetPasswordRequestModel(
        email: _recoveryEmail!,
        otp: _recoveryOtp!,
        newPassword: newPassword,
      );
      await _authService.resetPassword(request);

      // Clear recovery state to prevent data leakage or accidental reuse
      _recoveryEmail = null;
      _recoveryOtp = null;

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> checkSession() async {
    _authState = AuthState.initializing;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final token = await SecureStorageUtil.getToken();
    if (token == null || token.isEmpty) {
      _authState = AuthState.unauthenticated;
      _user = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final userProfile = await _authService.getProfile();
      _user = userProfile;
      _authState = AuthState.authenticated;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      final errorStr = e.toString();
      _errorMessage = errorStr.replaceAll('Exception: ', '');
      _user = null;
      _authState = AuthState.unauthenticated;
      _isLoading = false;

      // Clear token if unauthorized / expired or not found
      if (errorStr.contains('Unauthorized')) {
        await SecureStorageUtil.deleteToken();
      }

      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      try {
        await const MethodChannel(
          'pakistanone/bill_reminders',
        ).invokeMethod<void>('clear');
      } on MissingPluginException {
        // Bill reminders are available on Android.
      } on PlatformException {
        // Sign-out must still finish when device notifications are unavailable.
      }
      await AlertsPush.unregister();
      await SecureStorageUtil.deleteToken();
    } catch (e) {
      debugPrint('Error deleting token during logout: $e');
    }

    _user = null;
    _recoveryEmail = null;
    _recoveryOtp = null;
    _errorMessage = null;
    _authState = AuthState.unauthenticated;

    _isLoading = false;
    notifyListeners();
  }
}


import 'package:flutter/foundation.dart';

class ApiConfig {
  // =========================
  // Base URLs
  // =========================

  // Android devices connected over USB reach the local gateway through
  // `adb reverse tcp:3000 tcp:3000`, avoiding Wi-Fi IP changes. Override
  // API_GATEWAY_URL at build time when using a device on the local network.
  static const String gatewayUrlProd = 'https://pakistanone.kpitb.online';
  static const String gatewayUrl = String.fromEnvironment(
    'API_GATEWAY_URL',
    defaultValue: kReleaseMode ? gatewayUrlProd : 'http://127.0.0.1:3000',
  );
  static const String baseUrl = '$gatewayUrl/api';

  // =========================
  // Authentication Endpoints
  // =========================

  static const String authRegister = '/auth/register';
  static const String authLogin = '/auth/login';
  static const String authProfile = '/auth/profile';
  static const String authForgotPassword = '/auth/forgot-password';
  static const String authVerifyOtp = '/auth/verify-otp';
  static const String authResetPassword = '/auth/reset-password';
  static const String authGoogle = '/auth/google';

  // E-Identity
  static const String identityProfile = '/identity/profile';

  // =========================
  // Network Configuration
  // =========================

  /// Connection timeout (30 seconds)
  static const int connectTimeout = 30000;

  /// Receive timeout (30 seconds)
  static const int receiveTimeout = 30000;
}

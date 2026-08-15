class ApiConfig {
  // =========================
  // Base URLs
  // =========================

  /// Development API URL (Node.js running on your PC)
  /// Replace the IP if your computer's IP changes.
  // Changed to point to the new API Gateway (port 3000)
  static const String baseUrlDev = 'http://127.0.0.1:3000/api';

  /// Production API URL
  static const String baseUrlProd = 'https://api.pakistanone.com/api';

  /// Current Base URL
  static const String baseUrl = baseUrlDev;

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

  // =========================
  // Network Configuration
  // =========================

  /// Connection timeout (30 seconds)
  static const int connectTimeout = 30000;

  /// Receive timeout (30 seconds)
  static const int receiveTimeout = 30000;
}
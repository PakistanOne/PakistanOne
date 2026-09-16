import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:pakistanone/core/network/api_config.dart';
import 'package:pakistanone/features/auth/models/login_request_model.dart';
import 'package:pakistanone/features/auth/models/login_response_model.dart';
import 'package:pakistanone/features/auth/models/register_request_model.dart';
import 'package:pakistanone/features/auth/models/register_response_model.dart';
import 'package:pakistanone/features/auth/models/forgot_password_request_model.dart';
import 'package:pakistanone/features/auth/models/forgot_password_response_model.dart';
import 'package:pakistanone/features/auth/models/verify_otp_request_model.dart';
import 'package:pakistanone/features/auth/models/verify_otp_response_model.dart';
import 'package:pakistanone/features/auth/models/reset_password_request_model.dart';
import 'package:pakistanone/features/auth/models/reset_password_response_model.dart';
import 'package:pakistanone/shared/models/user_model.dart';
import 'package:pakistanone/core/utils/secure_storage_util.dart';

class AuthService {
  Future<LoginResponseModel> login(LoginRequestModel request) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authLogin}');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'ngrok-skip-browser-warning': 'true',
            },
            body: json.encode(request.toJson()),
          )
          .timeout(const Duration(milliseconds: ApiConfig.connectTimeout));

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return LoginResponseModel.fromJson(responseBody);
      } else {
        final errorMessage = responseBody['message'] ?? 'Failed to login';
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is Exception && !e.toString().contains('Network or server error')) {
        rethrow;
      }
      throw Exception('Network or server error: ${e.toString()}');
    }
  }

  Future<LoginResponseModel> loginWithGoogle(String idToken) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authGoogle}');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'ngrok-skip-browser-warning': 'true',
            },
            body: json.encode({'idToken': idToken}),
          )
          .timeout(const Duration(milliseconds: ApiConfig.connectTimeout));

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return LoginResponseModel.fromJson(responseBody);
      } else {
        final errorMessage =
            responseBody['message'] ?? 'Failed to login with Google';
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is Exception && !e.toString().contains('Network or server error')) {
        rethrow;
      }
      throw Exception('Network or server error: ${e.toString()}');
    }
  }

  Future<RegisterResponseModel> register(RegisterRequestModel request) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authRegister}');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'ngrok-skip-browser-warning': 'true',
            },
            body: json.encode(request.toJson()),
          )
          .timeout(const Duration(milliseconds: ApiConfig.connectTimeout));

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return RegisterResponseModel.fromJson(responseBody);
      } else {
        final errorMessage = responseBody['message'] ?? 'Failed to register';
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is Exception && !e.toString().contains('Network or server error')) {
        rethrow;
      }
      throw Exception('Network or server error: ${e.toString()}');
    }
  }

  Future<ForgotPasswordResponseModel> forgotPassword(
    ForgotPasswordRequestModel request,
  ) async {
    try {
      final url = Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.authForgotPassword}',
      );

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'ngrok-skip-browser-warning': 'true',
            },
            body: json.encode(request.toJson()),
          )
          .timeout(const Duration(milliseconds: ApiConfig.connectTimeout));

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ForgotPasswordResponseModel.fromJson(responseBody);
      } else {
        final errorMessage =
            responseBody['message'] ?? 'Failed to process request';
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is Exception && !e.toString().contains('Network or server error')) {
        rethrow;
      }
      throw Exception('Network or server error: ${e.toString()}');
    }
  }

  Future<VerifyOtpResponseModel> verifyOtp(
    VerifyOtpRequestModel request,
  ) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authVerifyOtp}');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'ngrok-skip-browser-warning': 'true',
            },
            body: json.encode(request.toJson()),
          )
          .timeout(const Duration(milliseconds: ApiConfig.connectTimeout));

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return VerifyOtpResponseModel.fromJson(responseBody);
      } else {
        final errorMessage = responseBody['message'] ?? 'Failed to verify OTP';
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is Exception && !e.toString().contains('Network or server error')) {
        rethrow;
      }
      throw Exception('Network or server error: ${e.toString()}');
    }
  }

  Future<ResetPasswordResponseModel> resetPassword(
    ResetPasswordRequestModel request,
  ) async {
    try {
      final url = Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.authResetPassword}',
      );

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'ngrok-skip-browser-warning': 'true',
            },
            body: json.encode(request.toJson()),
          )
          .timeout(const Duration(milliseconds: ApiConfig.connectTimeout));

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ResetPasswordResponseModel.fromJson(responseBody);
      } else {
        final errorMessage =
            responseBody['message'] ?? 'Failed to reset password';
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is Exception && !e.toString().contains('Network or server error')) {
        rethrow;
      }
      throw Exception('Network or server error: ${e.toString()}');
    }
  }

  Future<UserModel> getProfile() async {
    try {
      final token = await SecureStorageUtil.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Unauthorized');
      }

      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authProfile}');

      final response = await http
          .get(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
              'ngrok-skip-browser-warning': 'true',
            },
          )
          .timeout(const Duration(milliseconds: ApiConfig.connectTimeout));

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final userData =
            responseBody['user'] ?? responseBody['data'] ?? responseBody;
        return UserModel.fromJson(userData);
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception('Unauthorized');
      } else {
        final errorMessage =
            responseBody['message'] ?? 'Failed to fetch profile';
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is Exception && !e.toString().contains('Network or server error')) {
        rethrow;
      }
      throw Exception('Network or server error: ${e.toString()}');
    }
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pakistanone/core/network/api_config.dart';
import 'package:pakistanone/core/utils/secure_storage_util.dart';
import 'package:pakistanone/features/e_identity/models/e_identity_profile.dart';

class EIdentityService {
  Uri get _url =>
      Uri.parse('${ApiConfig.gatewayUrl}${ApiConfig.identityProfile}');

  Future<Map<String, String>> _headers() async {
    final token = await SecureStorageUtil.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Please sign in again.');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<EIdentityProfile?> getProfile() async {
    final response = await http
        .get(_url, headers: await _headers())
        .timeout(const Duration(milliseconds: ApiConfig.connectTimeout));
    if (response.statusCode == 404) return null;
    return _profileFrom(response);
  }

  Future<EIdentityProfile> createProfile(EIdentityProfile profile) async {
    final response = await http
        .post(
          _url,
          headers: await _headers(),
          body: jsonEncode(profile.toJson()),
        )
        .timeout(const Duration(milliseconds: ApiConfig.connectTimeout));
    return _profileFrom(response);
  }

  Future<EIdentityProfile> updateProfile(EIdentityProfile profile) async {
    final response = await http
        .patch(
          _url,
          headers: await _headers(),
          body: jsonEncode(profile.toJson()),
        )
        .timeout(const Duration(milliseconds: ApiConfig.connectTimeout));
    return _profileFrom(response);
  }

  EIdentityProfile _profileFrom(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(body['message'] ?? 'Identity request failed.');
    }
    return EIdentityProfile.fromJson(body['data'] as Map<String, dynamic>);
  }
}

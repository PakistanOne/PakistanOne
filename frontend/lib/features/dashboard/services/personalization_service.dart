import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pakistanone/core/network/api_config.dart';
import 'package:pakistanone/core/utils/secure_storage_util.dart';
import 'package:pakistanone/features/dashboard/models/service_shortcut.dart';

class PersonalizationService {
  PersonalizationService._();
  static final instance = PersonalizationService._();

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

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

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final headers = await _headers();
    final uri = _uri(path);
    late http.Response response;
    if (method == 'GET') {
      response = await http.get(uri, headers: headers);
    } else if (method == 'DELETE') {
      response = await http.delete(uri, headers: headers);
    } else {
      response = await http.post(uri, headers: headers, body: jsonEncode(body));
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded['message']?.toString() ?? 'Request failed.');
    }
    return decoded;
  }

  Future<PersonalizationSnapshot> load() async {
    final json = await _request('GET', '/auth/personalization');
    return PersonalizationSnapshot.fromJson(
      (json['data'] as Map?)?.cast<String, dynamic>() ?? const {},
    );
  }

  Future<void> addToQuickAccess(ServiceShortcut shortcut) async {
    await _request(
      'POST',
      '/auth/personalization/recent',
      body: shortcut.toJson(),
    );
  }

  Future<void> removeFromQuickAccess(String key) async {
    await _request(
      'DELETE',
      '/auth/personalization/recent/${Uri.encodeComponent(key)}',
    );
  }

  Future<void> save(ServiceShortcut shortcut) async {
    await _request(
      'POST',
      '/auth/personalization/saved',
      body: shortcut.toJson(),
    );
  }

  Future<void> removeSaved(String key) async {
    await _request(
      'DELETE',
      '/auth/personalization/saved/${Uri.encodeComponent(key)}',
    );
  }

  Future<void> submitServiceRequest(Map<String, dynamic> request) async {
    await _request('POST', '/auth/service-requests', body: request);
  }
}

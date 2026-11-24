import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pakistanone/core/network/api_config.dart';
import 'package:pakistanone/core/utils/secure_storage_util.dart';

class FinanceApi {
  Future<dynamic> request(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final token = await SecureStorageUtil.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Please sign in again.');
    }
    final uri = Uri.parse('${ApiConfig.baseUrl}/auth/finance$path');
    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
    final request = http.Request(method, uri)
      ..headers.addAll(headers)
      ..body = body == null ? '' : jsonEncode(body);
    final client = http.Client();
    try {
      final sent = await client
          .send(request)
          .timeout(Duration(seconds: path.startsWith('/payment-places') ? 55 : 30));
      final result = await http.Response.fromStream(sent);
      dynamic decoded;
      try {
        decoded = jsonDecode(result.body);
      } on FormatException {
        throw Exception(result.statusCode == 404
            ? 'Payment service route was not found. Restart the updated backend and try again.'
            : 'The server returned an unexpected response. Check the backend connection and try again.');
      }
      if (decoded is! Map<String, dynamic>) {
        throw Exception('The server returned an unexpected response. Please try again.');
      }
      if (result.statusCode < 200 || result.statusCode >= 300) {
        throw Exception(
          decoded['message']?.toString() ?? 'Could not update your finances.',
        );
      }
      return decoded['data'];
    } finally {
      client.close();
    }
  }

  Future<Map<String, dynamic>> load() async =>
      (await request('GET', '/')) as Map<String, dynamic>;
  Future<Map<String, dynamic>> paymentPlaces(
    double latitude,
    double longitude,
  ) async {
    final query = Uri(
      queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
      },
    ).query;
    return (await request('GET', '/payment-places?$query')) as Map<String, dynamic>;
  }

  Future<void> addBill(Map<String, dynamic> data) async =>
      request('POST', '/bills', data);
  Future<void> updateBill(String id, Map<String, dynamic> data) async =>
      request('PATCH', '/bills/$id', data);
  Future<void> markPaid(String id, num amount) async =>
      request('POST', '/bills/$id/paid', {'amount': amount});
  Future<void> removeBill(String id) async => request('DELETE', '/bills/$id');
  Future<void> addEntry(Map<String, dynamic> data) async =>
      request('POST', '/entries', data);
  Future<void> removeEntry(String id) async =>
      request('DELETE', '/entries/$id');
  Future<void> setBudget(String category, num limit) async => request(
    'PUT',
    '/budgets/${Uri.encodeComponent(category)}',
    {'limit': limit},
  );
  Future<void> removeBudget(String category) async =>
      request('DELETE', '/budgets/${Uri.encodeComponent(category)}');
  Future<void> addGoal(String name, num target) async =>
      request('POST', '/goals', {'name': name, 'target': target});
  Future<void> contribute(String id, num amount) async =>
      request('POST', '/goals/$id/contribute', {'amount': amount});
  Future<void> removeGoal(String id) async => request('DELETE', '/goals/$id');
}


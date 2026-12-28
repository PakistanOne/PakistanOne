import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pakistanone/core/network/api_config.dart';
import 'package:pakistanone/core/utils/secure_storage_util.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:pakistanone/core/localization/app_localizations.dart';

class GovernmentApiService {
  Future<Map<String, dynamic>> officeFeedback(
    String officeId,
    String serviceId,
  ) async {
    final response = await http
        .get(
          _uri('/offices/$officeId/feedback', {'serviceId': serviceId}),
          headers: await _headers(),
        )
        .timeout(const Duration(milliseconds: ApiConfig.receiveTimeout));
    return await _data(response) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> submitOfficeFeedback(
    String officeId,
    Map<String, dynamic> data,
  ) async {
    final response = await http
        .post(
          _uri('/offices/$officeId/feedback'),
          headers: await _headers(authenticated: true),
          body: jsonEncode(data),
        )
        .timeout(const Duration(milliseconds: ApiConfig.receiveTimeout));
    return await _data(response) as Map<String, dynamic>;
  }

  Uri _uri(String path, [Map<String, String>? query]) => Uri.parse(
    '${ApiConfig.gatewayUrl}/government$path',
  ).replace(queryParameters: query);

  Future<Map<String, String>> _headers({bool authenticated = false}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept-Language': AppLocaleState.languageCode,
    };
    if (authenticated) {
      final token = await SecureStorageUtil.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Please sign in again.');
      }
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> _data(http.Response response) async {
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        decoded['message']?.toString() ?? 'Government service request failed.',
      );
    }
    return decoded['data'];
  }

  Future<List<GovernmentServiceItem>> listServices({
    String? category,
    String? search,
  }) async {
    final query = <String, String>{
      if (category?.isNotEmpty == true) 'category': category!,
      if (search?.isNotEmpty == true) 'search': search!,
    };
    final response = await http
        .get(
          _uri('/services', query.isEmpty ? null : query),
          headers: await _headers(),
        )
        .timeout(const Duration(milliseconds: ApiConfig.receiveTimeout));
    final data = await _data(response) as List;
    return data
        .whereType<Map<String, dynamic>>()
        .map(GovernmentServiceItem.fromJson)
        .toList();
  }

  Future<GovernmentServiceItem> getService(String serviceId) async {
    final response = await http
        .get(_uri('/services/$serviceId'), headers: await _headers())
        .timeout(const Duration(milliseconds: ApiConfig.receiveTimeout));
    return GovernmentServiceItem.fromJson(
      await _data(response) as Map<String, dynamic>,
    );
  }

  Future<List<GovernmentOfficeItem>> nearbyOffices({
    required String serviceId,
    required double latitude,
    required double longitude,
  }) async {
    final response = await http
        .get(
          _uri('/offices/nearby', {
            'serviceId': serviceId,
            'lat': latitude.toString(),
            'lng': longitude.toString(),
          }),
          headers: await _headers(),
        )
        .timeout(const Duration(milliseconds: ApiConfig.receiveTimeout));
    final data = await _data(response) as List;
    return data
        .whereType<Map<String, dynamic>>()
        .map(GovernmentOfficeItem.fromJson)
        .toList();
  }

  Future<({double confidence, GovernmentServiceItem? service})> askAssistant(
    String message,
  ) async {
    final response = await http
        .post(
          _uri('/assistant/query'),
          headers: await _headers(),
          body: jsonEncode({
            'message': message,
            'language': AppLocaleState.languageCode,
          }),
        )
        .timeout(const Duration(milliseconds: ApiConfig.receiveTimeout));
    final data = await _data(response) as Map<String, dynamic>;
    if (data['matched'] != true) {
      return (confidence: 0.0, service: null);
    }
    return (
      confidence: (data['confidence'] as num?)?.toDouble() ?? 0,
      service: GovernmentServiceItem.fromJson(
        data['service'] as Map<String, dynamic>,
      ),
    );
  }

  Future<GovernmentApplicationItem> submitApplication(String serviceId) async {
    final response = await http
        .post(
          _uri('/applications'),
          headers: await _headers(authenticated: true),
          body: jsonEncode({
            'serviceId': serviceId,
            'submittedData': {'channel': 'mobile-app'},
          }),
        )
        .timeout(const Duration(milliseconds: ApiConfig.receiveTimeout));
    return GovernmentApplicationItem.fromJson(
      await _data(response) as Map<String, dynamic>,
    );
  }

  Future<GovernmentApplicationRequirements> getApplicationRequirements(
    String serviceId,
  ) async {
    final response = await http
        .get(
          _uri('/services/$serviceId/application-requirements'),
          headers: await _headers(),
        )
        .timeout(const Duration(milliseconds: ApiConfig.receiveTimeout));
    return GovernmentApplicationRequirements.fromJson(
      await _data(response) as Map<String, dynamic>,
    );
  }

  Future<GovernmentApplicationItem> prepareApplication({
    required String serviceId,
    required List<String> documentIds,
    required String identityConsentId,
    required Map<String, dynamic> answers,
    String? officeId,
  }) async {
    final response = await http
        .post(
          _uri('/applications/prepare'),
          headers: await _headers(authenticated: true),
          body: jsonEncode({
            'serviceId': serviceId,
            if (officeId?.isNotEmpty == true) 'officeId': officeId,
            'submittedData': answers,
            'documentIds': documentIds,
            'identityConsentId': identityConsentId,
            'declarationAccepted': true,
          }),
        )
        .timeout(const Duration(milliseconds: ApiConfig.receiveTimeout));
    return GovernmentApplicationItem.fromJson(
      await _data(response) as Map<String, dynamic>,
    );
  }

  Future<List<GovernmentApplicationItem>> getApplications() async {
    final response = await http
        .get(
          _uri('/applications'),
          headers: await _headers(authenticated: true),
        )
        .timeout(const Duration(milliseconds: ApiConfig.receiveTimeout));
    final data = await _data(response) as List;
    return data
        .whereType<Map<String, dynamic>>()
        .map(GovernmentApplicationItem.fromJson)
        .toList();
  }
}

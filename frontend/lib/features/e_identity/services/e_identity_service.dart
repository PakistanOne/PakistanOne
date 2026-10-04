import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:pakistanone/core/network/api_config.dart';
import 'package:pakistanone/core/utils/secure_storage_util.dart';
import 'package:pakistanone/features/e_identity/models/e_identity_profile.dart';
import 'package:pakistanone/features/e_identity/models/identity_document.dart';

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

  Uri get _documentsUrl =>
      Uri.parse('${ApiConfig.gatewayUrl}/identity/documents');

  Future<List<IdentityDocumentItem>> getDocuments() async {
    final response = await http
        .get(_documentsUrl, headers: await _headers())
        .timeout(const Duration(milliseconds: ApiConfig.receiveTimeout));
    final data = _dataFrom(response) as List;
    return data
        .whereType<Map<String, dynamic>>()
        .map(IdentityDocumentItem.fromJson)
        .toList();
  }

  Future<IdentityDocumentItem> uploadDocument({
    required String type,
    required String displayName,
    required List<String> filePaths,
    required Map<String, dynamic> extractedData,
  }) async {
    final request = http.MultipartRequest('POST', _documentsUrl);
    final headers = await _headers();
    headers.remove('Content-Type');
    request.headers.addAll(headers);
    request.fields['type'] = type;
    request.fields['displayName'] = displayName;
    request.fields['extractedData'] = jsonEncode(extractedData);
    for (final path in filePaths) {
      final file = File(path);
      if (!await file.exists()) {
        throw Exception(
          'The selected file is no longer available. Please select it again.',
        );
      }
      request.files.add(
        await http.MultipartFile.fromPath(
          'files',
          path,
          filename: path.split(RegExp(r'[\\/]')).last,
          contentType: _documentMediaType(path),
        ),
      );
    }
    final streamed = await request.send().timeout(const Duration(minutes: 2));
    final response = await http.Response.fromStream(streamed);
    return IdentityDocumentItem.fromJson(
      _dataFrom(response) as Map<String, dynamic>,
    );
  }

  MediaType _documentMediaType(String path) {
    final extension = path.split('.').last.toLowerCase();
    return switch (extension) {
      'jpg' || 'jpeg' => MediaType('image', 'jpeg'),
      'png' => MediaType('image', 'png'),
      'pdf' => MediaType('application', 'pdf'),
      _ => MediaType('application', 'octet-stream'),
    };
  }

  Future<void> extendDocument(String id) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.gatewayUrl}/identity/documents/$id/extend'),
      headers: await _headers(),
    );
    _dataFrom(response);
  }

  Future<void> deleteDocument(String id) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.gatewayUrl}/identity/documents/$id'),
      headers: await _headers(),
    );
    if (response.statusCode != 204) _dataFrom(response);
  }

  Future<DocumentConsentItem> createDocumentConsent({
    required String serviceId,
    required List<String> documentIds,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.gatewayUrl}/identity/documents/consent'),
      headers: await _headers(),
      body: jsonEncode({
        'serviceId': serviceId,
        'purpose': 'Prepare government application',
        'documentIds': documentIds,
      }),
    );
    final data = _dataFrom(response) as Map<String, dynamic>;
    return DocumentConsentItem(
      id: data['id']?.toString() ?? '',
      expiresAt: DateTime.tryParse(data['expiresAt']?.toString() ?? ''),
    );
  }

  Future<List<IdentityNotificationItem>> getDocumentNotifications() async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.gatewayUrl}/identity/notifications'),
          headers: await _headers(),
        )
        .timeout(const Duration(milliseconds: ApiConfig.receiveTimeout));
    final data = _dataFrom(response) as List;
    return data
        .whereType<Map<String, dynamic>>()
        .map(IdentityNotificationItem.fromJson)
        .toList();
  }

  Future<void> markDocumentNotificationRead(String id) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.gatewayUrl}/identity/notifications/$id/read'),
      headers: await _headers(),
    );
    _dataFrom(response);
  }

  dynamic _dataFrom(http.Response response) {
    final decoded = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded['message'] ?? 'Identity request failed.');
    }
    return decoded['data'];
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:pakistanone/core/network/api_config.dart';
import 'package:pakistanone/core/utils/secure_storage_util.dart';
import 'package:pakistanone/features/alerts/models/community_alert.dart';

class AlertsApiException implements Exception {
  const AlertsApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
}

class AlertsPage {
  const AlertsPage(
    this.alerts,
    this.nextCursor, {
    required this.publicFallback,
  });

  final List<CommunityAlert> alerts;
  final String? nextCursor;
  final bool publicFallback;
}

class AlertsApi {
  const AlertsApi();

  Map<String, String> _viewer(LatLng? viewer) => {
    if (viewer != null) ...{
      'viewerLat': '${viewer.latitude}',
      'viewerLng': '${viewer.longitude}',
    },
  };

  Future<AlertsPage> nearby({
    LatLng? viewer,
    String? bounds,
    String? category,
    String query = '',
    String? cursor,
    bool feed = false,
    bool map = false,
    bool includeOwn = false,
    LatLng? center,
  }) async {
    final json = await request(
      feed
          ? '/announcements'
          : map
          ? '/map'
          : '/nearby',
      {
        ..._viewer(viewer),
        if (includeOwn) 'includeOwn': 'true',
        if (bounds != null) 'bounds': bounds,
        if (category != null) 'category': category,
        if (center != null) ...{
          'centerLat': '${center.latitude}',
          'centerLng': '${center.longitude}',
        },
        if (query.trim().isNotEmpty) 'q': query.trim(),
        if (cursor != null) 'cursor': cursor,
      },
    );
    return AlertsPage(
      (json['data'] as List<dynamic>)
          .map((item) => CommunityAlert.fromJson(item as Map<String, dynamic>))
          .toList(),
      json['nextCursor'] as String?,
      publicFallback: json['area'] == 'public-fallback',
    );
  }

  Future<CommunityAlert> detail(AlertDetailsArguments args) async {
    final json = await alertRequest(args);
    return CommunityAlert.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> alertRequest(
    AlertDetailsArguments args, {
    String suffix = '',
    Map<String, String> params = const {},
    Map<String, dynamic>? body,
    String method = 'GET',
  }) => request(
    '/announcements/${Uri.encodeComponent(args.id)}$suffix',
    {
      ..._viewer(args.viewer),
      if (args.ownSubmission) 'scope': 'mine',
      if (args.review) 'scope': 'review',
      ...params,
    },
    body: body,
    method: method,
  );

  Future<Map<String, dynamic>> request(
    String path,
    Map<String, String> params, {
    Map<String, dynamic>? body,
    String method = 'GET',
    Map<String, String> headers = const {},
  }) => gatewayRequest(
    '/api/alerts$path',
    params,
    body: body,
    method: method,
    headers: headers,
  );

  Future<Map<String, dynamic>> gatewayRequest(
    String path,
    Map<String, String> params, {
    Map<String, dynamic>? body,
    String method = 'GET',
    Map<String, String> headers = const {},
  }) async {
    final token = await SecureStorageUtil.getToken();
    if (token == null || token.isEmpty) {
      throw const AlertsApiException('Sign in again to access alerts.');
    }
    final uri = Uri.parse(
      '${ApiConfig.gatewayUrl}$path',
    ).replace(queryParameters: params);
    final request = http.Request(method, uri)
      ..headers.addAll({
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        ...headers,
      });
    if (body != null) request.body = jsonEncode(body);
    return _send(
      request,
      const Duration(milliseconds: ApiConfig.receiveTimeout),
    );
  }

  Future<Map<String, dynamic>> submit(
    Map<String, dynamic> payload,
    List<XFile> evidence,
    String key,
  ) async {
    final token = await SecureStorageUtil.getToken();
    if (token == null || token.isEmpty) {
      throw const AlertsApiException('Sign in again to submit your draft.');
    }
    final uri = Uri.parse('${ApiConfig.baseUrl}/alerts/announcements');
    final http.BaseRequest request;
    if (evidence.isEmpty) {
      request = http.Request('POST', uri)
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode(payload);
    } else {
      final multipart = http.MultipartRequest('POST', uri)
        ..fields['payload'] = jsonEncode(payload);
      for (final file in evidence) {
        try {
          final size = await validateEvidence(file);
          multipart.files.add(
            http.MultipartFile(
              'attachments',
              file.openRead(),
              size,
              filename: file.name,
              contentType: MediaType.parse(evidenceMime(file)!),
            ),
          );
        } on AlertsApiException {
          rethrow;
        } catch (_) {
          throw const AlertsApiException(
            'An attachment could not be opened. Remove it and choose it again.',
          );
        }
      }
      request = multipart;
    }
    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Idempotency-Key': key,
    });
    try {
      final result = await _send(request, const Duration(minutes: 5));
      return result['data'] as Map<String, dynamic>;
    } on AlertsApiException {
      rethrow;
    } catch (_) {
      throw const AlertsApiException(
        'Submission could not be confirmed. Your draft is still here. Try again.',
      );
    }
  }

  Future<Map<String, dynamic>> _send(
    http.BaseRequest request,
    Duration timeout,
  ) async {
    final client = http.Client();
    late final http.Response response;
    try {
      response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
    } finally {
      client.close();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (response.statusCode == 503) {
        final code = _errorCode(response.body);
        if (code == 'MEDIA_UNAVAILABLE') {
          throw const AlertsApiException(
            'Attachment storage is unavailable. Retry or remove the attachments to submit without them.',
          );
        }
        if (code == 'AUTH_UNAVAILABLE') {
          throw const AlertsApiException(
            'The sign-in service is temporarily unavailable. Try again.',
          );
        }
      }
      throw AlertsApiException(switch (response.statusCode) {
        401 => 'Sign in again to access alerts.',
        403 =>
          request.method == 'GET'
              ? 'You don’t have access to this alert or action.'
              : 'This action isn’t available for your account.',
        404 => 'This record is no longer available.',
        409 => 'This action is currently unavailable.',
        400 => 'Check the fields and attachment formats.',
        413 => 'An attachment is too large. Choose a file up to 20 MiB.',
        _ => 'Alerts are temporarily unavailable. Try again.',
      }, statusCode: response.statusCode);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}

String? _errorCode(String body) {
  try {
    final value = jsonDecode(body);
    if (value is Map<String, dynamic> && value['code'] is String) {
      return value['code'] as String;
    }
  } on FormatException {
    return null;
  }
  return null;
}

String? evidenceMime(XFile file) =>
    switch (file.name.split('.').last.toLowerCase()) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      'mp4' => 'video/mp4',
      'mov' => 'video/quicktime',
      _ => null,
    };

Future<int> validateEvidence(XFile file) async {
  if (evidenceMime(file) == null) {
    throw const AlertsApiException(
      'Choose a JPEG, PNG, WebP, MP4, or MOV file.',
    );
  }
  final size = await file.length();
  if (size <= 0 || size > 20 * 1024 * 1024) {
    throw const AlertsApiException('Choose a non-empty file up to 20 MiB.');
  }
  return size;
}

String alertsError(Object? error) => error is AlertsApiException
    ? error.message
    : 'Alerts are temporarily unavailable. Try again.';

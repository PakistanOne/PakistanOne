import '../../../core/network/api_config.dart';
import 'dart:convert';

import 'package:http/http.dart' as http;

class NearbyInstitutesService {
  static const String _baseUrl =
      ApiConfig.gatewayUrl;

  static Future<List<Map<String, dynamic>>>
      getNearbyInstitutes({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/api/institutes/nearby',
    ).replace(
      queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
      },
    );

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception(
        'Backend returned status ${response.statusCode}',
      );
    }

    final decodedBody = jsonDecode(response.body);

    // Supports a direct JSON array.
    if (decodedBody is List) {
      return decodedBody
          .whereType<Map<String, dynamic>>()
          .toList();
    }

    // Also supports an object containing the array.
    if (decodedBody is Map<String, dynamic>) {
      final possibleList =
          decodedBody['institutes'] ??
          decodedBody['nearbyInstitutes'] ??
          decodedBody['data'];

      if (possibleList is List) {
        return possibleList
            .whereType<Map<String, dynamic>>()
            .toList();
      }
    }

    throw const FormatException(
      'Nearby institutes response has an unexpected format.',
    );
  }
}

import '../../../core/network/api_config.dart';
import 'dart:convert';

import 'package:http/http.dart' as http;

class BestUniversityService {
  static const String _baseUrl =
      ApiConfig.gatewayUrl;

  static Future<Map<String, dynamic>>
      findBestUniversities({
    required double matricPercentage,
    required double intermediatePercentage,
    required double entryTestPercentage,
    required String desiredProgram,
    required double semesterBudget,
    required String preferredCity,
    required bool resultAwaiting,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/api/institutes/best-option',
    );

    final response = await http
        .post(
          uri,
          headers: const {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'matricPercentage': matricPercentage,
            'intermediatePercentage':
                intermediatePercentage,
            'entryTestPercentage':
                entryTestPercentage,
            'desiredProgram': desiredProgram,

            // These names are required by the backend.
            'budget': semesterBudget,
            'city': preferredCity,

            // Also included for future compatibility.
            'semesterBudget': semesterBudget,
            'preferredCity': preferredCity,

            'resultAwaiting': resultAwaiting,
          }),
        )
        .timeout(
          const Duration(seconds: 25),
        );

    dynamic decodedBody;

    try {
      decodedBody = jsonDecode(response.body);
    } catch (_) {
      throw const FormatException(
        'The server returned an invalid response. Please try again.',
      );
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      String message =
          'Unable to find university recommendations.';

      if (decodedBody is Map<String, dynamic>) {
        message =
            decodedBody['message']?.toString() ??
            decodedBody['error']?.toString() ??
            message;
      }

      throw Exception(message);
    }

    if (decodedBody is! Map<String, dynamic>) {
      throw const FormatException(
        'Unexpected response format from the recommendation service.',
      );
    }

    return decodedBody;
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_config.dart';
import '../../../core/localization/app_localizations.dart';

class EducationChatService {
  /// Sends the user's question to the Education AI backend
  /// and returns the AI-generated answer.
  static Future<String> askQuestion(String question) async {
    final cleanedQuestion = question.trim();

    if (cleanedQuestion.isEmpty) {
      throw Exception('Please enter a question.');
    }

    final uri = Uri.parse('${ApiConfig.gatewayUrl}/api/education/ai/ask');

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept-Language': AppLocaleState.languageCode,
            },
            body: jsonEncode({
              'question': cleanedQuestion,
              'language': AppLocaleState.languageCode,
            }),
          )
          .timeout(const Duration(seconds: 40));

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && data['success'] == true) {
        final answer = data['answer'];

        if (answer is String && answer.trim().isNotEmpty) {
          return answer.trim();
        }

        throw Exception('The Education Assistant returned an empty answer.');
      }

      final message = data['message'];

      if (message is String && message.trim().isNotEmpty) {
        throw Exception(message);
      }

      throw Exception('Unable to get an answer from the Education Assistant.');
    } on FormatException {
      throw Exception('The Education Assistant returned an invalid response.');
    } on http.ClientException {
      throw Exception('Unable to connect to the Education Assistant.');
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }

      throw Exception(
        'Something went wrong while contacting the Education Assistant.',
      );
    }
  }
}

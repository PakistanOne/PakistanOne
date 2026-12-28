import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pakistanone/core/network/api_config.dart';
import 'package:pakistanone/core/utils/secure_storage_util.dart';
import 'package:pakistanone/shared/widgets/assistant_chat_view.dart';
import 'package:pakistanone/shared/widgets/floating_assistant_button.dart';
import 'package:pakistanone/core/localization/app_localizations.dart';

class ModuleAssistantButton extends StatelessWidget {
  const ModuleAssistantButton({
    super.key,
    required this.module,
    required this.title,
    required this.greeting,
    required this.hint,
  });

  final String module;
  final String title;
  final String greeting;
  final String hint;

  Future<String> _ask(String question) async {
    final token = await SecureStorageUtil.getToken();
    if (token == null || token.isEmpty) {
      throw const AssistantChatException('Sign in again to continue.');
    }
    final response = await http
        .post(
          Uri.parse('${ApiConfig.gatewayUrl}/api/$module/assistant'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
            'Accept-Language': AppLocaleState.languageCode,
          },
          body: jsonEncode({
            'question': question,
            'language': AppLocaleState.languageCode,
          }),
        )
        .timeout(const Duration(seconds: 45));
    final data = jsonDecode(response.body);
    if (data is Map<String, dynamic>) {
      final answer = data['answer'];
      if (response.statusCode == 200 && answer is String && answer.isNotEmpty) {
        return answer;
      }
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        throw AssistantChatException(message);
      }
    }
    throw const AssistantChatException(
      'The assistant is temporarily unavailable.',
    );
  }

  @override
  Widget build(BuildContext context) => FloatingAssistantButton(
    label: title,
    onPressed: () {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AssistantChatView(
            title: title,
            greeting: greeting,
            hint: hint,
            ask: _ask,
            maxLength: 1500,
          ),
        ),
      );
    },
  );
}

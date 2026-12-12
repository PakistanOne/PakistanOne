import 'package:flutter/material.dart';
import 'package:pakistanone/shared/widgets/assistant_chat_view.dart';

import '../services/health_service.dart';

class HealthAssistantScreen extends StatelessWidget {
  const HealthAssistantScreen({super.key, this.askQuestion});

  final Future<Map<String, dynamic>> Function(String)? askQuestion;

  Future<String> _ask(String question) async {
    final response = await (askQuestion ?? HealthService.askAssistant)(
      question,
    );
    final answer = response['answer']?.toString().trim() ?? '';
    final disclaimer = response['disclaimer']?.toString().trim() ?? '';
    final sources = (response['sources'] as List? ?? const [])
        .whereType<Map>()
        .map((source) => source['name']?.toString().trim() ?? '')
        .where((name) => name.isNotEmpty);
    return [
      answer,
      if (disclaimer.isNotEmpty) disclaimer,
      if (sources.isNotEmpty)
        'PakistanOne records used:\n${sources.map((name) => '• $name').join('\n')}',
    ].join('\n\n');
  }

  @override
  Widget build(BuildContext context) => AssistantChatView(
    title: 'AI Health Assistant',
    greeting:
        'Ask me about hospitals, clinics, medicines, or general health '
        'information. For diagnosis or treatment, consult a doctor.',
    hint: 'Ask a health question...',
    ask: _ask,
    maxLength: 1500,
  );
}

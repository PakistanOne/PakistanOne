import 'package:flutter/material.dart';
import 'package:pakistanone/shared/widgets/assistant_chat_view.dart';

import '../services/education_chat_service.dart';

class EducationChatScreen extends StatelessWidget {
  const EducationChatScreen({super.key});

  @override
  Widget build(BuildContext context) => const AssistantChatView(
    title: 'Education AI Assistant',
    greeting:
        'Hi! I am the PakistanOne Education Assistant. '
        'Ask me anything related to education.',
    hint: 'Ask an education question...',
    ask: EducationChatService.askQuestion,
  );
}

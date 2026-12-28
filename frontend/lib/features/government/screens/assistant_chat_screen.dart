import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:pakistanone/features/government/screens/service_detail_screen.dart';
import 'package:pakistanone/features/government/services/government_api_service.dart';
import 'package:pakistanone/features/government/widgets/government_widgets.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class AssistantChatScreen extends StatefulWidget {
  const AssistantChatScreen({super.key});
  @override
  State<AssistantChatScreen> createState() => _AssistantChatScreenState();
}

class _AssistantChatScreenState extends State<AssistantChatScreen> {
  final _controller = TextEditingController();
  final _messages = <_ChatMessage>[
    const _ChatMessage(
      text:
          'Tell me what you need in English, Urdu, or Roman Urdu. For example: “mera cnic kho gaya hai”.',
      isUser: false,
    ),
  ];
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final message = _controller.text.trim();
    if (message.isEmpty || _sending) return;
    setState(() {
      _messages.add(_ChatMessage(text: message, isUser: true));
      _sending = true;
    });
    _controller.clear();
    try {
      final result = await GovernmentApiService().askAssistant(message);
      if (!mounted) return;
      setState(
        () => _messages.add(
          _ChatMessage(
            text: result.service == null
                ? 'I can currently help only with the government services available in PakistanOne. That request is outside this module, but more services may be added in the future. Try asking about a CNIC, passport, licence, tax status, certificate, domicile, or degree attestation.'
                : 'This looks like ${result.service!.title}.',
            isUser: false,
            service: result.service,
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(
          () => _messages.add(
            _ChatMessage(
              text: error.toString().replaceFirst('Exception: ', ''),
              isUser: false,
              isError: true,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const AppText('Service Assistant')),
    body: Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            itemCount: _messages.length,
            itemBuilder: (context, index) => _Bubble(message: _messages[index]),
          ),
        ),
        if (_sending) const LinearProgressIndicator(minHeight: 2),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 500,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'What service do you need?'.tr(context),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: governmentBorder(context),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _sending ? null : _send,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _ChatMessage {
  final String text;
  final bool isUser;
  final bool isError;
  final GovernmentServiceItem? service;
  const _ChatMessage({
    required this.text,
    required this.isUser,
    this.isError = false,
    this.service,
  });
}

class _Bubble extends StatelessWidget {
  final _ChatMessage message;
  const _Bubble({required this.message});
  @override
  Widget build(BuildContext context) => Align(
    alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * .82,
      ),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: message.isUser
            ? AppColors.primary
            : message.isError
            ? AppColors.error.withValues(alpha: .09)
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18).copyWith(
          bottomRight: message.isUser ? const Radius.circular(5) : null,
          bottomLeft: !message.isUser ? const Radius.circular(5) : null,
        ),
        border: message.isUser
            ? null
            : Border.all(color: governmentBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            message.text,
            style: TextStyle(
              height: 1.4,
              color: message.isUser
                  ? Colors.white
                  : message.isError
                  ? AppColors.error
                  : null,
            ),
          ),
          if (message.service != null) ...[
            const SizedBox(height: 10),
            Material(
              color: governmentTint(context),
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ServiceDetailScreen(service: message.service!),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(11),
                  child: Row(
                    children: [
                      Icon(
                        governmentIconFor(message.service!.category),
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: AppText(
                          message.service!.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

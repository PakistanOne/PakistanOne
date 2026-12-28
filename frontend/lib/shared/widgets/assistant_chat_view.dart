import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class AssistantChatException implements Exception {
  const AssistantChatException(this.message);

  final String message;
}

class AssistantChatView extends StatefulWidget {
  const AssistantChatView({
    super.key,
    required this.title,
    required this.greeting,
    required this.hint,
    required this.ask,
    this.maxLength,
  });

  final String title;
  final String greeting;
  final String hint;
  final Future<String> Function(String) ask;
  final int? maxLength;

  @override
  State<AssistantChatView> createState() => _AssistantChatViewState();
}

class _AssistantChatViewState extends State<AssistantChatView> {
  final TextEditingController _messageController = TextEditingController();

  final ScrollController _scrollController = ScrollController();

  late final List<_ChatMessage> _messages = [
    _ChatMessage(text: widget.greeting, isUser: false),
  ];

  bool _isLoading = false;

  Future<void> _sendMessage() async {
    final question = _messageController.text.trim();

    if (question.isEmpty || _isLoading) {
      return;
    }

    setState(() {
      _messages.add(_ChatMessage(text: question, isUser: true));

      _isLoading = true;
    });

    _messageController.clear();

    _scrollToBottom();

    try {
      final answer = await widget.ask(question);

      if (!mounted) {
        return;
      }

      setState(() {
        _messages.add(_ChatMessage(text: answer, isUser: false));

        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      // Keep the failed question available so the user can retry without
      // typing it again.
      _messageController.text = question;
      _messageController.selection = TextSelection.collapsed(
        offset: question.length,
      );

      setState(() {
        _messages.add(_ChatMessage(text: _errorMessage(error), isUser: false));

        _isLoading = false;
      });
    }

    _scrollToBottom();
  }

  String _errorMessage(Object error) {
    if (error is AssistantChatException) return error.message;
    if (error is Exception) {
      final message = error.toString().replaceFirst('Exception: ', '').trim();
      if (message.isNotEmpty) return message;
    }
    return 'The assistant is temporarily unavailable. Please try again.';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const CircleAvatar(
              radius: 18,
              child: Icon(Icons.smart_toy_outlined, size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppText(widget.title, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length + (_isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isLoading && index == _messages.length) {
                    return const _TypingBubble();
                  }

                  return _MessageBubble(message: _messages[index]);
                },
              ),
            ),

            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                border: Border(top: BorderSide(color: theme.dividerColor)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      enabled: !_isLoading,
                      minLines: 1,
                      maxLines: 5,
                      inputFormatters: [
                        if (widget.maxLength case final limit?)
                          LengthLimitingTextInputFormatter(limit),
                      ],
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        hintText: widget.hint.tr(context),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  IconButton.filled(
                    onPressed: _isLoading ? null : _sendMessage,
                    icon: const Icon(Icons.send_rounded),
                    tooltip: 'Send'.tr(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;

  const _ChatMessage({required this.text, required this.isUser});
}

class _MessageBubble extends StatelessWidget {
  final _ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bubbleColor = message.isUser
        ? theme.colorScheme.primary
        : theme.colorScheme.surfaceContainerHighest;

    final textColor = message.isUser
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurfaceVariant;

    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: AppText(
          message.text,
          style: TextStyle(color: textColor, fontSize: 15, height: 1.4),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            AppText('Thinking...'),
          ],
        ),
      ),
    );
  }
}

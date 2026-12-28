import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/services/safety_api.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class AlertsSupportScreen extends StatefulWidget {
  const AlertsSupportScreen({super.key, this.alertId, this.sendFeedback});
  final String? alertId;
  final Future<void> Function(int, String)? sendFeedback;

  @override
  State<AlertsSupportScreen> createState() => _AlertsSupportScreenState();
}

class _AlertsSupportScreenState extends State<AlertsSupportScreen> {
  final _feedback = TextEditingController();
  int _rating = 5;
  bool _sending = false;
  String? _message;

  @override
  void dispose() {
    _feedback.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _message = null;
    });
    try {
      final text = _feedback.text.trim();
      if (widget.sendFeedback case final send?) {
        await send(_rating, text);
      } else {
        await const SafetyApi().write('/feedback', 'POST', {
          'rating': _rating,
          if (text.isNotEmpty) 'text': text,
        });
      }
      if (mounted) {
        _feedback.clear();
        setState(() => _message = 'Feedback submitted.');
      }
    } catch (error) {
      if (mounted) setState(() => _message = alertsError(error));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: AppText(
        widget.alertId == null ? 'Help & Support' : 'Announcement Feedback',
      ),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (widget.alertId == null) ...[
          for (final (question, answer) in const [
            (
              'How do I post an alert?',
              'Open Create, add the details, and submit for admin review. My Activity shows the review status.',
            ),
            (
              'How does SOS work?',
              'Set up two to five trusted contacts and start a private session. Accepted contacts can check their in-app inbox. Use the dialer or SMS composer when needed.',
            ),
            (
              'What works without GPS?',
              'Browse approved public alerts from the list. App location can be turned off in Alerts Settings.',
            ),
            (
              'Can I hide my history?',
              'Alerts Settings can hide earlier interactions from My Activity. Your submissions are still available in My posts.',
            ),
          ])
            ExpansionTile(
              title: AppText(question),
              children: [ListTile(title: AppText(answer))],
            ),
          const SizedBox(height: 16),
        ],
        AppText('Send feedback', style: Theme.of(context).textTheme.titleLarge),
        DropdownButtonFormField<int>(
          initialValue: _rating,
          decoration: InputDecoration(labelText: 'Rating'.tr(context)),
          items: [
            for (var i = 1; i <= 5; i++)
              DropdownMenuItem(value: i, child: AppText('$i / 5')),
          ],
          onChanged: _sending
              ? null
              : (value) => setState(() => _rating = value ?? 5),
        ),
        TextField(
          controller: _feedback,
          enabled: !_sending,
          maxLength: 1000,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(labelText: 'Comments (optional)'.tr(context)),
        ),
        if (_message != null) AppText(_message!),
        FilledButton(
          onPressed: _sending ? null : _send,
          child: AppText(_sending ? 'Sending…' : 'Submit feedback'),
        ),
      ],
    ),
  );
}

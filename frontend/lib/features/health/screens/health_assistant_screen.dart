import 'package:flutter/material.dart';
import '../services/health_service.dart';
import '../widgets/health_ui.dart';

class HealthAssistantScreen extends StatefulWidget {
  final Future<Map<String, dynamic>> Function(String)? askQuestion;
  const HealthAssistantScreen({super.key, this.askQuestion});
  @override
  State<HealthAssistantScreen> createState() => _HealthAssistantScreenState();
}

class _HealthAssistantScreenState extends State<HealthAssistantScreen> {
  final _question = TextEditingController();
  bool _busy = false;
  String? _error;
  Map<String, dynamic>? _response;
  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    if (_busy || _question.text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _response = null;
    });
    try {
      final result = await (widget.askQuestion ?? HealthService.askAssistant)(
        _question.text.trim(),
      );
      if (mounted) setState(() => _response = result);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sources = _response?['sources'] as List? ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('AI Health Assistant')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const HealthPanel(
                title: 'Ask about PakistanOne Health',
                icon: Icons.chat_bubble_outline,
                children: [
                  Text(
                    'Ask about a hospital, clinic or medicine in our records, or general health information. Educational information only; consult a doctor for diagnosis or treatment.',
                  ),
                ],
              ),
              TextField(
                controller: _question,
                maxLength: 1500,
                minLines: 2,
                maxLines: 5,
                enabled: !_busy,
                decoration: const InputDecoration(
                  labelText: 'Your question',
                  hintText: 'What services are listed for Ayub Hospital?',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : _ask,
                child: Text(
                  _busy ? 'Checking health information…' : 'Ask assistant',
                ),
              ),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (_response != null) ...[
                const SizedBox(height: 20),
                SelectableText(_response!['answer']?.toString() ?? ''),
                const SizedBox(height: 16),
                Text(
                  _response!['disclaimer']?.toString() ?? '',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (sources.isNotEmpty)
                  HealthPanel(
                    title: 'Database records used as context',
                    icon: Icons.source_outlined,
                    children: sources
                        .whereType<Map>()
                        .map(
                          (source) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(source['name']?.toString() ?? ''),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

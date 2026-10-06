import 'package:flutter/material.dart';
import '../models/government_models.dart';
import '../services/government_api_service.dart';

class OfficeFeedbackScreen extends StatefulWidget {
  final GovernmentOfficeItem office;
  final GovernmentServiceItem service;
  const OfficeFeedbackScreen({
    super.key,
    required this.office,
    required this.service,
  });
  @override
  State<OfficeFeedbackScreen> createState() => _OfficeFeedbackScreenState();
}

class _OfficeFeedbackScreenState extends State<OfficeFeedbackScreen> {
  final _comment = TextEditingController();
  bool _visited = false, _saving = false;
  String _available = 'unsure', _location = 'unsure', _correction = '';
  String? _error;
  Map<String, dynamic>? _summary;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final summary = await GovernmentApiService().officeFeedback(
        widget.office.id,
        widget.service.id,
      );
      if (mounted) setState(() => _summary = summary);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Exception: ', ''),
        );
      }
    }
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final summary = await GovernmentApiService()
          .submitOfficeFeedback(widget.office.id, {
            'serviceId': widget.service.id,
            'visited': _visited,
            'serviceAvailable': _visited ? _available : 'unsure',
            'locationCorrect': _visited ? _location : 'unsure',
            'correctionType': _correction,
            'comment': _comment.text.trim(),
          });
      if (!mounted) return;
      setState(() => _summary = summary);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Feedback saved. Suggested corrections will be reviewed.',
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _answer(String label, String value, ValueChanged<String> change) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: DropdownButtonFormField<String>(
          initialValue: value,
          decoration: InputDecoration(labelText: label),
          items: const [
            DropdownMenuItem(value: 'yes', child: Text('Yes')),
            DropdownMenuItem(value: 'no', child: Text('No')),
            DropdownMenuItem(value: 'unsure', child: Text('Not sure')),
          ],
          onChanged: _saving
              ? null
              : (value) {
                  if (value != null) setState(() => change(value));
                },
        ),
      );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Office feedback')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(widget.office.name, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('Service: ${widget.service.title}'),
        const SizedBox(height: 16),
        if (_summary != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '${_summary!['reports']} visitor reports: ${_summary!['available']} available, '
                '${_summary!['unavailable']} unavailable, ${_summary!['unsure']} unsure.\n'
                'Availability: ${_summary!['availabilityPercent'] == null ? 'Not enough responses' : '${_summary!['availabilityPercent']}% of yes/no responses'}.\n'
                'These are visitor experiences, not official confirmation.',
              ),
            ),
          ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('I visited this office'),
          value: _visited,
          onChanged: _saving
              ? null
              : (value) => setState(() => _visited = value),
        ),
        if (_visited) ...[
          _answer(
            'Was this service offered here?',
            _available,
            (value) => _available = value,
          ),
          const Text(
            'Answer about service availability, even if your application was not completed.',
          ),
          const SizedBox(height: 16),
          _answer(
            'Was the map location correct?',
            _location,
            (value) => _location = value,
          ),
        ],
        DropdownButtonFormField<String>(
          initialValue: _correction,
          decoration: const InputDecoration(
            labelText: 'Suggest a correction (optional)',
          ),
          items: const [
            DropdownMenuItem(value: '', child: Text('No correction')),
            DropdownMenuItem(
              value: 'address',
              child: Text('Address or map location'),
            ),
            DropdownMenuItem(value: 'hours', child: Text('Opening hours')),
            DropdownMenuItem(value: 'contact', child: Text('Contact details')),
            DropdownMenuItem(value: 'service', child: Text('Services offered')),
            DropdownMenuItem(value: 'other', child: Text('Other')),
          ],
          onChanged: _saving
              ? null
              : (value) => setState(() => _correction = value ?? ''),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _comment,
          maxLength: 1000,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Details',
            hintText:
                'Describe the correction. Do not include CNIC or private document details.',
          ),
        ),
        const Text(
          'Signing in is required. A new submission updates your previous report for this office and service.',
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Save feedback'),
        ),
      ],
    ),
  );
}

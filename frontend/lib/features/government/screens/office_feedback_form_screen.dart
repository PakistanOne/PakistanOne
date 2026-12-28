import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:pakistanone/features/government/services/government_api_service.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class OfficeFeedbackFormScreen extends StatefulWidget {
  final GovernmentOfficeItem office;
  final GovernmentServiceItem service;

  const OfficeFeedbackFormScreen({
    super.key,
    required this.office,
    required this.service,
  });

  @override
  State<OfficeFeedbackFormScreen> createState() =>
      _OfficeFeedbackFormScreenState();
}

class _OfficeFeedbackFormScreenState extends State<OfficeFeedbackFormScreen> {
  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _website = TextEditingController();
  final _services = TextEditingController();
  final _location = TextEditingController();
  final _accessibility = TextEditingController();
  final _other = TextEditingController();
  final Map<String, _DayHours> _hours = {
    for (final day in _days) day: _DayHours(),
  };

  bool _visited = false;
  bool _saving = false;
  String _available = 'unsure';
  String _locationCorrect = 'unsure';
  String? _error;
  Map<String, dynamic>? _summary;

  Iterable<TextEditingController> get _controllers => [
    _name,
    _address,
    _phone,
    _website,
    _services,
    _location,
    _accessibility,
    _other,
  ];

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    try {
      final summary = await GovernmentApiService().officeFeedback(
        widget.office.id,
        widget.service.id,
      );
      if (mounted) setState(() => _summary = summary);
    } catch (_) {
      // The correction form remains usable if the public summary is unavailable.
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  String _time(TimeOfDay value) =>
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime(String day, {required bool opening}) async {
    final row = _hours[day]!;
    final selected = await showTimePicker(
      context: context,
      initialTime: opening
          ? row.open ?? const TimeOfDay(hour: 9, minute: 0)
          : row.close ?? const TimeOfDay(hour: 17, minute: 0),
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (opening) {
        row.open = selected;
      } else {
        row.close = selected;
      }
    });
  }

  String? _validateHours() {
    for (final entry in _hours.entries) {
      final value = entry.value;
      if (!value.enabled || value.closed) continue;
      if (value.open == null || value.close == null) {
        return 'Choose both opening and closing time for ${entry.key}.';
      }
      final opening = value.open!.hour * 60 + value.open!.minute;
      final closing = value.close!.hour * 60 + value.close!.minute;
      if (closing <= opening) {
        return '${entry.key} closing time must be after opening time.';
      }
    }
    return null;
  }

  Map<String, dynamic> _corrections() {
    String value(TextEditingController controller) => controller.text.trim();
    final openingHours = <Map<String, dynamic>>[
      for (final entry in _hours.entries)
        if (entry.value.enabled)
          {
            'day': entry.key,
            'closed': entry.value.closed,
            if (!entry.value.closed) 'open': _time(entry.value.open!),
            if (!entry.value.closed) 'close': _time(entry.value.close!),
          },
    ];
    return {
      if (value(_name).isNotEmpty) 'name': value(_name),
      if (value(_address).isNotEmpty) 'address': value(_address),
      if (value(_phone).isNotEmpty) 'phone': value(_phone),
      if (value(_website).isNotEmpty) 'website': value(_website),
      if (value(_services).isNotEmpty) 'servicesOffered': value(_services),
      if (value(_location).isNotEmpty) 'locationDetails': value(_location),
      if (value(_accessibility).isNotEmpty)
        'accessibility': value(_accessibility),
      if (value(_other).isNotEmpty) 'other': value(_other),
      if (openingHours.isNotEmpty) 'openingHours': openingHours,
    };
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final hoursError = _validateHours();
    if (hoursError != null) {
      setState(() => _error = hoursError);
      return;
    }
    final corrections = _corrections();
    if (!_visited && corrections.isEmpty) {
      setState(
        () => _error =
            'Fill at least one correction field or mark that you visited.',
      );
      return;
    }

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
            'locationCorrect': _visited ? _locationCorrect : 'unsure',
            'corrections': corrections,
          });
      if (!mounted) return;
      setState(() => _summary = summary);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText('Thank you. Your update was submitted.'),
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

  InputDecoration _decoration(String label, String hint) => InputDecoration(
    labelText: label.tr(context),
    hintText: hint.tr(context),
    alignLabelWithHint: true,
    border: const OutlineInputBorder(),
  );

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      decoration: _decoration(label, hint),
    ),
  );

  Widget _answer(String label, String value, ValueChanged<String> change) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: DropdownButtonFormField<String>(
          initialValue: value,
          decoration: InputDecoration(
            labelText: label.tr(context),
            border: const OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: 'yes', child: AppText('Yes')),
            DropdownMenuItem(value: 'no', child: AppText('No')),
            DropdownMenuItem(value: 'unsure', child: AppText('Not sure')),
          ],
          onChanged: _saving
              ? null
              : (next) {
                  if (next != null) setState(() => change(next));
                },
        ),
      );

  Widget _hoursEditor() => Card(
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      leading: const Icon(Icons.schedule_rounded),
      title: const AppText('Correct opening hours'),
      subtitle: const AppText('Optional — add only the days you know'),
      children: [
        for (final day in _days) _dayEditor(day),
        const SizedBox(height: 8),
      ],
    ),
  );

  Widget _dayEditor(String day) {
    final value = _hours[day]!;
    return Column(
      children: [
        CheckboxListTile(
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          title: AppText(day),
          subtitle: !value.enabled
              ? const AppText('No suggestion')
              : value.closed
              ? const AppText('Closed')
              : AppText(
                  value.open == null || value.close == null
                      ? 'Choose opening and closing time'
                      : '${value.open!.format(context)} – ${value.close!.format(context)}',
                ),
          value: value.enabled,
          onChanged: _saving
              ? null
              : (enabled) => setState(() => value.enabled = enabled == true),
        ),
        if (value.enabled)
          Padding(
            padding: const EdgeInsets.fromLTRB(48, 0, 16, 12),
            child: Row(
              children: [
                FilterChip(
                  label: const AppText('Closed'),
                  selected: value.closed,
                  onSelected: _saving
                      ? null
                      : (closed) => setState(() => value.closed = closed),
                ),
                if (!value.closed) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickTime(day, opening: true),
                      child: AppText(value.open?.format(context) ?? 'Opens'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickTime(day, opening: false),
                      child: AppText(value.close?.format(context) ?? 'Closes'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        const Divider(height: 1),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const AppText('Feedback & suggest an edit')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppText(
            widget.office.name,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          AppText('Service: ${widget.service.title}'),
          if (_summary != null && (_summary!['reports'] as num? ?? 0) > 0) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: AppText(
                  '${_summary!['reports']} visitor reports · '
                  '${_summary!['available']} found the service available',
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const AppText('I visited this office'),
            subtitle: const AppText('Optional visitor experience'),
            value: _visited,
            onChanged: _saving
                ? null
                : (visited) => setState(() => _visited = visited),
          ),
          if (_visited) ...[
            _answer(
              'Was this service offered here?',
              _available,
              (answer) => _available = answer,
            ),
            _answer(
              'Was the map location correct?',
              _locationCorrect,
              (answer) => _locationCorrect = answer,
            ),
          ],
          const SizedBox(height: 8),
          AppText(
            'Suggest edits',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const AppText('Every field is optional. Fill only what you know.'),
          const SizedBox(height: 16),
          _field(
            controller: _name,
            label: 'Office name',
            hint: 'Enter the correct office name',
          ),
          _field(
            controller: _address,
            label: 'Address',
            hint: 'Street, area, city',
            maxLines: 2,
          ),
          _field(
            controller: _phone,
            label: 'Phone number',
            hint: '+92 992 123456',
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+()\-\s]')),
              LengthLimitingTextInputFormatter(24),
            ],
            validator: (input) {
              final phone = input?.trim() ?? '';
              if (phone.isEmpty) return null;
              final digits = phone.replaceAll(RegExp(r'\D'), '');
              return digits.length >= 7 && digits.length <= 15
                  ? null
                  : 'Enter a valid phone number.';
            },
          ),
          _field(
            controller: _website,
            label: 'Official website',
            hint: 'https://example.gov.pk',
            keyboardType: TextInputType.url,
            validator: (input) {
              final website = input?.trim() ?? '';
              if (website.isEmpty) return null;
              final uri = Uri.tryParse(website);
              return uri != null &&
                      (uri.scheme == 'https' || uri.scheme == 'http') &&
                      uri.host.isNotEmpty
                  ? null
                  : 'Enter a complete website beginning with https://';
            },
          ),
          _field(
            controller: _services,
            label: 'Services offered',
            hint: 'List the services available at this office',
            maxLines: 2,
          ),
          _hoursEditor(),
          const SizedBox(height: 14),
          _field(
            controller: _location,
            label: 'Map or entrance details',
            hint: 'Explain the correct pin or entrance location',
            maxLines: 2,
          ),
          _field(
            controller: _accessibility,
            label: 'Accessibility information',
            hint: 'Wheelchair access, lift, accessible parking…',
            maxLines: 2,
          ),
          _field(
            controller: _other,
            label: 'Other information',
            hint: 'Add any other useful correction',
            maxLines: 3,
          ),
          const AppText(
            'Do not include CNIC numbers or private document information.',
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: AppText(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.send_rounded),
            label: AppText(_saving ? 'Submitting…' : 'Submit feedback'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    ),
  );
}

class _DayHours {
  bool enabled = false;
  bool closed = false;
  TimeOfDay? open;
  TimeOfDay? close;
}

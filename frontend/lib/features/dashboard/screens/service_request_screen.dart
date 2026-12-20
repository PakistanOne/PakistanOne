import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/dashboard/services/personalization_service.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class ServiceRequestScreen extends StatefulWidget {
  const ServiceRequestScreen({super.key});

  @override
  State<ServiceRequestScreen> createState() => _ServiceRequestScreenState();
}

class _ServiceRequestScreenState extends State<ServiceRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  final _notes = TextEditingController();
  String _category = 'Government';
  String _audience = 'Everyone';
  String _priority = 'Important';
  bool _mayContact = false;
  bool _submitting = false;
  final Set<String> _features = {};

  static const _featureOptions = [
    'Online application',
    'Nearby locations',
    'Document guidance',
    'Status tracking',
    'Payments',
    'Notifications',
    'AI guidance',
  ];

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String label, String hint, IconData icon) =>
      InputDecoration(
        labelText: label.tr(context),
        hintText: hint.tr(context),
        prefixIcon: Icon(icon),
        alignLabelWithHint: true,
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).dividerColor),
        ),
      );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await PersonalizationService.instance.submitServiceRequest({
        'title': _title.text,
        'category': _category,
        'description': _description.text,
        'audience': _audience,
        'features': _features.toList(),
        'priority': _priority,
        'location': _location.text,
        'notes': _notes.text,
        'mayContact': _mayContact,
      });
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_rounded,
            color: AppColors.primaryGreen,
            size: 44,
          ),
          title: const AppText('Idea submitted'),
          content: const AppText(
            'Thank you for helping shape PakistanOne. Your request is now saved for our team to review.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const AppText('Done'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const AppText('Suggest a Service')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF075E45), Color(0xFF0B9768)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 27,
                    backgroundColor: Colors.white24,
                    child: Icon(
                      Icons.lightbulb_outline_rounded,
                      color: Colors.white,
                      size: 29,
                    ),
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          'What should we build next?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 5),
                        AppText(
                          'Tell us which service would make everyday life easier.',
                          style: TextStyle(color: Colors.white70, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _FormSectionTitle(
              'Your service idea',
              'Fields marked with * are required.',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: _decoration(
                'Service name *',
                'e.g. Passport renewal tracking',
                Icons.apps_rounded,
              ),
              validator: (value) => value == null || value.trim().length < 3
                  ? 'Please enter a service name.'
                  : null,
            ),
            const SizedBox(height: 13),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: _decoration(
                'Category *',
                'Choose a category',
                Icons.category_outlined,
              ),
              items:
                  [
                        'Government',
                        'Education',
                        'Health',
                        'Transport',
                        'Bills & Finance',
                        'Daily Life',
                        'Safety',
                        'Other',
                      ]
                      .map(
                        (item) =>
                            DropdownMenuItem(value: item, child: AppText(item)),
                      )
                      .toList(),
              onChanged: (value) =>
                  setState(() => _category = value ?? _category),
            ),
            const SizedBox(height: 13),
            TextFormField(
              controller: _description,
              minLines: 4,
              maxLines: 7,
              textCapitalization: TextCapitalization.sentences,
              decoration: _decoration(
                'What should it help with? *',
                'Describe the problem and what you would like to do in the app.',
                Icons.notes_rounded,
              ),
              validator: (value) => value == null || value.trim().length < 10
                  ? 'Please add at least a short description.'
                  : null,
            ),
            const SizedBox(height: 22),
            const _FormSectionTitle(
              'Who and where',
              'This helps us understand the need.',
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _audience,
              decoration: _decoration(
                'Who would use it?',
                'Choose an audience',
                Icons.groups_2_outlined,
              ),
              items:
                  [
                        'Everyone',
                        'Students',
                        'Families',
                        'Senior citizens',
                        'Businesses',
                        'Travellers',
                      ]
                      .map(
                        (item) =>
                            DropdownMenuItem(value: item, child: AppText(item)),
                      )
                      .toList(),
              onChanged: (value) =>
                  setState(() => _audience = value ?? _audience),
            ),
            const SizedBox(height: 13),
            TextFormField(
              controller: _location,
              decoration: _decoration(
                'City or region',
                'Optional',
                Icons.location_on_outlined,
              ),
            ),
            const SizedBox(height: 22),
            const _FormSectionTitle(
              'Useful features',
              'Select any that would matter to you.',
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _featureOptions
                  .map(
                    (feature) => FilterChip(
                      label: AppText(feature),
                      selected: _features.contains(feature),
                      onSelected: (selected) => setState(
                        () => selected
                            ? _features.add(feature)
                            : _features.remove(feature),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              initialValue: _priority,
              decoration: _decoration(
                'How important is it?',
                'Choose priority',
                Icons.flag_outlined,
              ),
              items: ['Nice to have', 'Important', 'Urgent']
                  .map(
                    (item) =>
                        DropdownMenuItem(value: item, child: AppText(item)),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => _priority = value ?? _priority),
            ),
            const SizedBox(height: 13),
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 5,
              decoration: _decoration(
                'Anything else?',
                'Optional details or an example',
                Icons.add_comment_outlined,
              ),
            ),
            const SizedBox(height: 10),
            SwitchListTile.adaptive(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              value: _mayContact,
              activeThumbColor: AppColors.primaryGreen,
              title: const AppText(
                'You may contact me about this idea',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const AppText(
                'We will use the email already linked to your account.',
              ),
              onChanged: (value) => setState(() => _mayContact = value),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: scheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: _submitting ? null : _submit,
              icon: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
              label: AppText(
                _submitting ? 'Submitting...' : 'Submit service idea',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormSectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const _FormSectionTitle(this.title, this.subtitle);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppText(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 3),
      AppText(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}

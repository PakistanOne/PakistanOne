import 'package:flutter/material.dart';
import 'package:pakistanone/features/alerts/screens/blood_requests_screen.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/core/utils/snackbar_util.dart';
import 'package:pakistanone/features/e_identity/models/e_identity_profile.dart';
import 'package:pakistanone/features/e_identity/services/e_identity_service.dart';
import 'package:pakistanone/features/e_identity/screens/document_vault_screen.dart';
import 'package:pakistanone/shared/widgets/custom_text_field.dart';
import 'package:pakistanone/shared/widgets/primary_button.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class EIdentityScreen extends StatefulWidget {
  const EIdentityScreen({super.key});

  @override
  State<EIdentityScreen> createState() => _EIdentityScreenState();
}

class _EIdentityScreenState extends State<EIdentityScreen> {
  final _service = EIdentityService();
  EIdentityProfile? _profile;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await _service.getProfile();
      if (mounted) setState(() => _profile = profile);
    } catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EIdentityFormScreen(initial: _profile)),
    );
    if (saved == true) _load();
  }

  void _openVault() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const DocumentVaultScreen()),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const AppText('E-Identity'),
      actions: [
        IconButton(
          tooltip: 'Blood donor settings'.tr(context),
          icon: const Icon(Icons.bloodtype_outlined),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const BloodDonorSettingsScreen(),
            ),
          ),
        ),
      ],
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? _MessageState(message: _error!, onPressed: _load)
        : _profile == null
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.badge_outlined,
                    size: 58,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(height: 16),
                  const AppText(
                    'Create your identity profile or add documents to your secure vault.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(text: 'Create profile', onPressed: _openForm),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _openVault,
                    icon: const Icon(Icons.folder_copy_outlined),
                    label: const AppText('Open document vault'),
                  ),
                ],
              ),
            ),
          )
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _IdentityHeader(profile: _profile!),
                const SizedBox(height: 18),
                _SectionCard(
                  title: 'Personal information',
                  values: {
                    'Full name': _profile!.value(
                      _profile!.personalInfo,
                      'fullName',
                    ),
                    'Date of birth': _profile!.value(
                      _profile!.personalInfo,
                      'dateOfBirth',
                    ),
                    'Gender': _profile!.value(_profile!.personalInfo, 'gender'),
                    'Nationality': _profile!.value(
                      _profile!.personalInfo,
                      'nationality',
                    ),
                    'Father name': _profile!.value(
                      _profile!.personalInfo,
                      'fatherName',
                    ),
                  },
                ),
                _SectionCard(
                  title: 'National identity',
                  values: {
                    'CNIC': _profile!.value(_profile!.nationalIdentity, 'cnic'),
                    'Issue date': _profile!.value(
                      _profile!.nationalIdentity,
                      'issueDate',
                    ),
                    'Expiry date': _profile!.value(
                      _profile!.nationalIdentity,
                      'expiryDate',
                    ),
                  },
                ),
                _SectionCard(
                  title: 'Contact information',
                  values: {
                    'Phone': _profile!.value(_profile!.contactInfo, 'phone'),
                    'Email': _profile!.value(_profile!.contactInfo, 'email'),
                    'Address': _profile!.value(
                      _profile!.contactInfo,
                      'address',
                    ),
                    'City': _profile!.value(_profile!.contactInfo, 'city'),
                    'District': _profile!.value(
                      _profile!.contactInfo,
                      'district',
                    ),
                    'Province': _profile!.value(
                      _profile!.contactInfo,
                      'province',
                    ),
                  },
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _openVault,
                  icon: const Icon(Icons.folder_copy_outlined),
                  label: const AppText('Document Vault'),
                ),
                const SizedBox(height: 10),
                PrimaryButton(text: 'Edit identity', onPressed: _openForm),
              ],
            ),
          ),
  );
}

class EIdentityFormScreen extends StatefulWidget {
  final EIdentityProfile? initial;
  const EIdentityFormScreen({super.key, this.initial});

  @override
  State<EIdentityFormScreen> createState() => _EIdentityFormScreenState();
}

class _EIdentityFormScreenState extends State<EIdentityFormScreen> {
  final _key = GlobalKey<FormState>();
  final _service = EIdentityService();
  final Map<String, TextEditingController> _fields = {};
  bool _saving = false;

  static const _sections = {
    'Personal information': {
      'fullName': 'Full name',
      'dateOfBirth': 'Date of birth (YYYY-MM-DD)',
      'gender': 'Gender',
      'nationality': 'Nationality',
      'fatherName': 'Father name',
    },
    'National identity': {
      'cnic': 'CNIC',
      'issueDate': 'Issue date (YYYY-MM-DD)',
      'expiryDate': 'Expiry date (YYYY-MM-DD)',
    },
    'Contact information': {
      'phone': 'Phone',
      'email': 'Email',
      'address': 'Address',
      'city': 'City',
      'district': 'District',
      'province': 'Province',
    },
  };

  @override
  void initState() {
    super.initState();
    final profile = widget.initial ?? EIdentityProfile.empty();
    for (final key in _sections.values.expand((section) => section.keys)) {
      final section = _sectionFor(profile, key);
      _fields[key] = TextEditingController(text: profile.value(section, key));
    }
  }

  Map<String, dynamic> _sectionFor(EIdentityProfile profile, String key) {
    if (_sections['Personal information']!.containsKey(key)) {
      return profile.personalInfo;
    }
    if (_sections['National identity']!.containsKey(key)) {
      return profile.nationalIdentity;
    }
    return profile.contactInfo;
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> _values(String title) => {
    for (final key in _sections[title]!.keys) key: _fields[key]!.text.trim(),
  };

  Future<void> _save() async {
    if (_key.currentState?.validate() != true) return;
    setState(() => _saving = true);
    final profile = EIdentityProfile(
      personalInfo: _values('Personal information'),
      nationalIdentity: _values('National identity'),
      contactInfo: _values('Contact information'),
    );
    try {
      if (widget.initial == null) {
        await _service.createProfile(profile);
      } else {
        await _service.updateProfile(profile);
      }
      if (!mounted) return;
      SnackbarUtil.showSuccess(context, 'Identity profile saved.');
      Navigator.pop(context, true);
    } catch (error) {
      if (mounted) SnackbarUtil.showError(context, _message(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: AppText(
        widget.initial == null ? 'Create E-Identity' : 'Edit E-Identity',
      ),
    ),
    body: Form(
      key: _key,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final section in _sections.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 10),
              child: AppText(
                section.key,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            for (final field in section.value.entries) ...[
              CustomTextField(
                label: field.value,
                hintText: field.value,
                controller: _fields[field.key]!,
                keyboardType: field.key == 'email'
                    ? TextInputType.emailAddress
                    : field.key == 'phone'
                    ? TextInputType.phone
                    : TextInputType.text,
                validator: field.key == 'fullName'
                    ? (value) => value == null || value.trim().isEmpty
                          ? 'Full name is required'
                          : null
                    : null,
              ),
              const SizedBox(height: 12),
            ],
          ],
          const SizedBox(height: 8),
          PrimaryButton(
            text: widget.initial == null ? 'Create profile' : 'Save changes',
            isLoading: _saving,
            onPressed: _save,
          ),
          const SizedBox(height: 24),
        ],
      ),
    ),
  );
}

class _IdentityHeader extends StatelessWidget {
  final EIdentityProfile profile;
  const _IdentityHeader({required this.profile});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.primaryGreen,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        const CircleAvatar(
          radius: 28,
          backgroundColor: Colors.white,
          child: Icon(Icons.badge_outlined, color: AppColors.primaryGreen),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                profile.value(profile.personalInfo, 'fullName'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              AppText(
                profile.value(profile.nationalIdentity, 'cnic'),
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Map<String, String> values;
  const _SectionCard({required this.title, required this.values});

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 14),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const Divider(height: 22),
          for (final value in values.entries)
            if (value.value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 105,
                      child: AppText(
                        value.key,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                    Expanded(child: AppText(value.value)),
                  ],
                ),
              ),
        ],
      ),
    ),
  );
}

class _MessageState extends StatelessWidget {
  final String message;
  final VoidCallback onPressed;
  const _MessageState({required this.message, required this.onPressed});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.badge_outlined,
            size: 58,
            color: AppColors.primaryGreen,
          ),
          const SizedBox(height: 16),
          AppText(message, textAlign: TextAlign.center),
          const SizedBox(height: 18),
          FilledButton(onPressed: onPressed, child: const AppText('Try again')),
        ],
      ),
    ),
  );
}

String _message(Object error) =>
    error.toString().replaceFirst('Exception: ', '');

import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/e_identity/models/identity_document.dart';
import 'package:pakistanone/features/e_identity/screens/document_vault_screen.dart';
import 'package:pakistanone/features/e_identity/services/e_identity_service.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:pakistanone/features/government/screens/application_tracking_screen.dart';
import 'package:pakistanone/features/government/services/government_api_service.dart';
import 'package:pakistanone/features/government/widgets/government_widgets.dart';

class GovernmentApplicationScreen extends StatefulWidget {
  final GovernmentServiceItem service;
  final GovernmentApiService? governmentApi;
  final EIdentityService? identityApi;
  const GovernmentApplicationScreen({
    super.key,
    required this.service,
    this.governmentApi,
    this.identityApi,
  });

  @override
  State<GovernmentApplicationScreen> createState() =>
      _GovernmentApplicationScreenState();
}

class _GovernmentApplicationScreenState
    extends State<GovernmentApplicationScreen> {
  late final _government = widget.governmentApi ?? GovernmentApiService();
  late final _identity = widget.identityApi ?? EIdentityService();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String> _answers = {};
  GovernmentApplicationRequirements? _requirements;
  List<IdentityDocumentItem> _vault = const [];
  final Map<String, String> _selectedDocuments = {};
  int _step = 0;
  bool _loading = true;
  bool _submitting = false;
  bool _eligible = false;
  bool _consent = false;
  bool _declaration = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final values = await Future.wait([
        _government.getApplicationRequirements(widget.service.id),
        _identity.getDocuments(),
      ]);
      final requirements = values[0] as GovernmentApplicationRequirements;
      if (!mounted) return;
      for (final field in requirements.fields) {
        _controllers.putIfAbsent(field.key, () => TextEditingController());
        if (field.options.isNotEmpty) {
          _answers.putIfAbsent(field.key, () => field.options.first);
        }
      }
      if (mounted) {
        setState(() {
          _requirements = requirements;
          _vault = values[1] as List<IdentityDocumentItem>;
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  IdentityDocumentItem? _documentFor(String type) {
    final selected = _selectedDocuments[type];
    IdentityDocumentItem? match;
    for (final document in _vault) {
      if (document.type != type || document.isExpired) continue;
      if (selected != null) {
        if (document.id == selected) return document;
      } else {
        if (match != null) return null;
        match = document;
      }
    }
    return match;
  }

  bool get _documentsReady =>
      _requirements?.documents.every(
        (required) => _documentFor(required.type) != null,
      ) ==
      true;

  Future<void> _addDocument(GovernmentDocumentRequirement required) async {
    final matching = _vault
        .where((doc) => doc.type == required.type && !doc.isExpired)
        .toList();
    if (matching.isNotEmpty) {
      final selected = await showModalBottomSheet<Object>(
        context: context,
        builder: (sheet) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(title: AppText('Choose ${required.label}')),
              for (final doc in matching)
                ListTile(
                  title: AppText(doc.displayName),
                  onTap: () => Navigator.pop(sheet, doc),
                ),
              ListTile(
                leading: const Icon(Icons.upload_file_outlined),
                title: AppText('Upload a new ${required.label}'),
                onTap: () => Navigator.pop(sheet, true),
              ),
            ],
          ),
        ),
      );
      if (!mounted) return;
      if (selected is IdentityDocumentItem) {
        _selectDocument(selected);
      } else if (selected == true) {
        await _uploadDocument(required);
      }
      return;
    }
    await _uploadDocument(required);
  }

  void _selectDocument(IdentityDocumentItem document) {
    setState(() {
      _selectedDocuments[document.type] = document.id;
      _consent = false;
    });
  }

  Future<void> _uploadDocument(GovernmentDocumentRequirement required) async {
    final document = await Navigator.push<IdentityDocumentItem>(
      context,
      MaterialPageRoute(
        builder: (_) => AddVaultDocumentScreen(
          initialType: required.type,
          initialLabel: required.label,
        ),
      ),
    );
    if (!mounted || document == null || document.type != required.type) return;
    setState(
      () =>
          _vault = [document, ..._vault.where((doc) => doc.id != document.id)],
    );
    _selectDocument(document);
  }

  void _continue() {
    if (_step == 0 && !_eligible) {
      _snack('Confirm that you meet the eligibility requirements.');
      return;
    }
    if (_step == 1 && (!_documentsReady || !_consent)) {
      _snack('Add every required document and allow its use.');
      return;
    }
    if (_step == 2) {
      for (final field in _requirements!.fields.where(
        (field) => field.options.isEmpty,
      )) {
        final value = _controllers[field.key]!.text.trim();
        if (value.isEmpty) {
          _snack('${field.label} is required.');
          return;
        }
        _answers[field.key] = value;
      }
    }
    if (_step < 3) setState(() => _step++);
  }

  Future<void> _prepare() async {
    if (!_declaration) {
      _snack('Accept the declaration before continuing.');
      return;
    }
    setState(() => _submitting = true);
    try {
      final documents = _requirements!.documents
          .map((required) => _documentFor(required.type)!)
          .toList();
      final consent = await _identity.createDocumentConsent(
        serviceId: widget.service.id,
        documentIds: documents.map((document) => document.id).toList(),
      );
      final application = await _government.prepareApplication(
        serviceId: widget.service.id,
        documentIds: documents.map((document) => document.id).toList(),
        identityConsentId: consent.id,
        answers: {..._answers, 'channel': 'mobile-app'},
      );
      if (!mounted) return;
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ApplicationTrackingScreen(initialApplication: application),
        ),
      );
    } catch (error) {
      if (mounted) _snack(_message(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const AppText('Prepare application')),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: TextButton(onPressed: _load, child: AppText(_error!)),
          )
        : Stepper(
            currentStep: _step,
            onStepTapped: (value) {
              if (value < _step) setState(() => _step = value);
            },
            controlsBuilder: (_, details) => Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _submitting
                          ? null
                          : (_step == 3 ? _prepare : _continue),
                      child: _submitting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : AppText(
                              _step == 3 ? 'Prepare application' : 'Continue',
                            ),
                    ),
                  ),
                  if (_step > 0) ...[
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: () => setState(() => _step--),
                      child: const AppText('Back'),
                    ),
                  ],
                ],
              ),
            ),
            steps: [
              Step(
                title: const AppText('Eligibility'),
                isActive: _step >= 0,
                state: _step > 0 ? StepState.complete : StepState.indexed,
                content: _eligibilityStep(),
              ),
              Step(
                title: const AppText('Documents'),
                isActive: _step >= 1,
                state: _step > 1 && _documentsReady
                    ? StepState.complete
                    : StepState.indexed,
                content: _documentsStep(),
              ),
              Step(
                title: const AppText('Application details'),
                isActive: _step >= 2,
                state: _step > 2 ? StepState.complete : StepState.indexed,
                content: _detailsStep(),
              ),
              Step(
                title: const AppText('Review'),
                isActive: _step >= 3,
                content: _reviewStep(),
              ),
            ],
          ),
  );

  Widget _eligibilityStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppText(
        widget.service.shortDescription,
        style: TextStyle(color: governmentMutedText(context)),
      ),
      const SizedBox(height: 12),
      for (final item in widget.service.eligibility)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 19,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(child: AppText(item)),
            ],
          ),
        ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: _eligible,
        onChanged: (value) => setState(() => _eligible = value == true),
        title: const AppText('I meet these eligibility requirements.'),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    ],
  );

  Widget _documentsStep() => Column(
    children: [
      const AppText(
        'Add each document here. It is saved securely in E-Identity, then selected for this application. Government gets temporary access only after you give permission.',
      ),
      const SizedBox(height: 12),
      for (final required in _requirements!.documents)
        Builder(
          builder: (_) {
            final document = _documentFor(required.type);
            return Card(
              child: ListTile(
                leading: Icon(
                  document == null
                      ? Icons.upload_file_outlined
                      : Icons.verified_outlined,
                  color: document == null
                      ? governmentMutedText(context)
                      : AppColors.primary,
                ),
                title: AppText(required.label),
                subtitle: AppText(
                  document == null
                      ? 'Choose or upload the requested document'
                      : '${document.displayName} • ${document.type == 'cnic' ? document.maskedValue('cnic') : 'Available'}',
                ),
                trailing: TextButton(
                  onPressed: () => _addDocument(required),
                  child: AppText(document == null ? 'Add' : 'Change'),
                ),
              ),
            );
          },
        ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: _consent,
        onChanged: (value) => setState(() => _consent = value == true),
        title: AppText(
          'Allow ${widget.service.title} to use these documents for this application.',
        ),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    ],
  );

  Widget _detailsStep() {
    if (_requirements!.fields.isEmpty) {
      return const AppText(
        'No additional application information is required at this stage.',
      );
    }
    return Column(
      children: [
        for (final field in _requirements!.fields) ...[
          if (field.options.isNotEmpty)
            DropdownButtonFormField<String>(
              initialValue: _answers[field.key],
              decoration: InputDecoration(
                labelText: field.label,
                border: const OutlineInputBorder(),
              ),
              items: field.options
                  .map(
                    (option) =>
                        DropdownMenuItem(value: option, child: AppText(option)),
                  )
                  .toList(),
              onChanged: (value) => _answers[field.key] = value ?? '',
            )
          else
            TextFormField(
              controller: _controllers[field.key],
              decoration: InputDecoration(
                labelText: field.label,
                hintText: field.placeholder,
                border: const OutlineInputBorder(),
              ),
            ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _reviewStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppText(
        widget.service.title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 10),
      AppText(
        '${_requirements!.documents.length} required document${_requirements!.documents.length == 1 ? '' : 's'} ready in E-Identity.',
      ),
      if (_answers.isNotEmpty) ...[
        const SizedBox(height: 12),
        for (final answer in _answers.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: AppText('${_labelFor(answer.key)}: ${answer.value}'),
          ),
      ],
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: governmentTint(context),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const AppText(
          'This creates an Application Prepared record. It does not claim submission to the government authority.',
        ),
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: _declaration,
        onChanged: (value) => setState(() => _declaration = value == true),
        title: const AppText(
          'I confirm that the information and selected documents are correct.',
        ),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    ],
  );

  String _labelFor(String key) {
    for (final field in _requirements!.fields) {
      if (field.key == key) return field.label;
    }
    return key;
  }

  void _snack(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: AppText(message)));
}

String _message(Object error) =>
    error.toString().replaceFirst('Exception: ', '');

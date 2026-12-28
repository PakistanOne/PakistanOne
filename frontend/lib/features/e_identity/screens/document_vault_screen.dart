import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/e_identity/models/identity_document.dart';
import 'package:pakistanone/features/e_identity/services/e_identity_service.dart';

class DocumentVaultScreen extends StatefulWidget {
  final String? requiredType;
  final String? requiredLabel;
  const DocumentVaultScreen({super.key, this.requiredType, this.requiredLabel});

  @override
  State<DocumentVaultScreen> createState() => _DocumentVaultScreenState();
}

class _DocumentVaultScreenState extends State<DocumentVaultScreen> {
  final _service = EIdentityService();
  List<IdentityDocumentItem> _documents = const [];
  List<IdentityNotificationItem> _notifications = const [];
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
      final results = await Future.wait([
        _service.getDocuments(),
        _service.getDocumentNotifications(),
      ]);
      if (mounted) {
        setState(() {
          _documents = results[0] as List<IdentityDocumentItem>;
          _notifications = results[1] as List<IdentityNotificationItem>;
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _add([String? type, String? label]) async {
    final saved = await Navigator.push<IdentityDocumentItem>(
      context,
      MaterialPageRoute(
        builder: (_) => AddVaultDocumentScreen(
          initialType: type ?? widget.requiredType,
          initialLabel: label ?? widget.requiredLabel,
        ),
      ),
    );
    if (saved != null) {
      await _load();
      if (widget.requiredType != null &&
          saved.type == widget.requiredType &&
          mounted) {
        Navigator.pop(context, saved);
      }
    }
  }

  Future<void> _delete(IdentityDocumentItem document) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: AppText('Delete ${document.displayName}?'),
        content: const AppText(
          'The stored files and extracted information will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.deleteDocument(document.id);
      await _load();
    } catch (error) {
      if (mounted) _snack(_message(error));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const AppText('Document Vault')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _add(),
      icon: const Icon(Icons.add),
      label: const AppText('Add document'),
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: TextButton(onPressed: _load, child: AppText(_error!)),
          )
        : _documents.isEmpty && !_notifications.any((item) => item.isUnread)
        ? _EmptyVault(onAdd: () => _add())
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                for (final notification in _notifications.where(
                  (item) => item.isUnread,
                ))
                  _NotificationCard(
                    notification: notification,
                    onKeep: notification.documentId == null
                        ? null
                        : () async {
                            try {
                              await _service.extendDocument(
                                notification.documentId!,
                              );
                              await _service.markDocumentNotificationRead(
                                notification.id,
                              );
                              await _load();
                            } catch (error) {
                              if (mounted) _snack(_message(error));
                            }
                          },
                    onDismiss: () async {
                      await _service.markDocumentNotificationRead(
                        notification.id,
                      );
                      await _load();
                    },
                  ),
                if (_documents.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 28),
                    child: _EmptyVault(onAdd: () => _add()),
                  ),
                for (final document in _documents)
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: CircleAvatar(
                        backgroundColor: AppColors.lightGreenBackground,
                        child: Icon(
                          document.type == 'cnic'
                              ? Icons.badge_outlined
                              : Icons.description_outlined,
                          color: AppColors.primary,
                        ),
                      ),
                      title: AppText(
                        document.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: AppText(_retentionText(document)),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'extend') {
                            await _service.extendDocument(document.id);
                            await _load();
                          }
                          if (value == 'delete') await _delete(document);
                        },
                        itemBuilder: (_) => [
                          if (!document.isPermanent)
                            const PopupMenuItem(
                              value: 'extend',
                              child: AppText('Keep 90 more days'),
                            ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: AppText('Delete'),
                          ),
                        ],
                      ),
                      onTap: widget.requiredType == document.type
                          ? () => Navigator.pop(context, document)
                          : null,
                    ),
                  ),
              ],
            ),
          ),
  );

  String _retentionText(IdentityDocumentItem document) {
    if (document.isPermanent) return 'Saved in E-Identity until you remove it';
    final expires = document.retentionExpiresAt;
    if (expires == null) return 'Retention date unavailable';
    final days = expires.difference(DateTime.now()).inDays + 1;
    return days <= 0
        ? 'Expired — pending secure deletion'
        : 'Deletes in $days day${days == 1 ? '' : 's'} if not used';
  }

  void _snack(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: AppText(message)));
}

class _NotificationCard extends StatelessWidget {
  final IdentityNotificationItem notification;
  final Future<void> Function()? onKeep;
  final Future<void> Function() onDismiss;

  const _NotificationCard({
    required this.notification,
    required this.onKeep,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) => Card(
    color: AppColors.lightGreenBackground,
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.notifications_active_outlined,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppText(
                  notification.title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AppText(notification.message),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: onDismiss, child: const AppText('Dismiss')),
              if (onKeep != null)
                FilledButton(
                  onPressed: onKeep,
                  child: const AppText('Keep 90 days'),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class AddVaultDocumentScreen extends StatefulWidget {
  final String? initialType;
  final String? initialLabel;
  const AddVaultDocumentScreen({
    super.key,
    this.initialType,
    this.initialLabel,
  });

  @override
  State<AddVaultDocumentScreen> createState() => _AddVaultDocumentScreenState();
}

class _AddVaultDocumentScreenState extends State<AddVaultDocumentScreen> {
  final _service = EIdentityService();
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _displayName = TextEditingController();
  final Map<String, TextEditingController> _fields = {};
  final List<String> _paths = [];
  late String _type;
  bool _saving = false;
  bool _reading = false;

  static const _types = {
    'cnic': 'CNIC',
    'passport': 'Passport',
    'learner-permit': 'Learner permit',
    'driving-license': 'Driving licence',
    'medical-certificate': 'Medical certificate',
    'affidavit': 'Affidavit',
    'passport-photo': 'Passport-size photograph',
    'birth-proof': 'Birth evidence',
    'education-certificate': 'Education certificate',
    'degree': 'Degree',
    'transcript': 'Transcript',
    'other': 'Other document',
  };

  @override
  void initState() {
    super.initState();
    _type = widget.initialType ?? 'cnic';
    _displayName.text = widget.initialLabel ?? _types[_type] ?? 'Document';
    for (final key in [
      'fullName',
      'fatherName',
      'cnic',
      'documentNumber',
      'dateOfBirth',
      'issueDate',
      'expiryDate',
    ]) {
      _fields[key] = TextEditingController();
    }
  }

  @override
  void dispose() {
    _displayName.dispose();
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _camera() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 78,
      maxWidth: 1800,
      maxHeight: 1800,
    );
    if (file != null) {
      setState(() => _paths.add(file.path));
      await _readImage(file.path);
    }
  }

  Future<void> _files() async {
    final source = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const AppText('Choose an image'),
              onTap: () => Navigator.pop(context, 'image'),
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: const AppText('Choose a PDF'),
              onTap: () => Navigator.pop(context, 'pdf'),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    if (source == 'image') {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 78,
        maxWidth: 1800,
        maxHeight: 1800,
      );
      if (file != null) {
        setState(() => _paths.add(file.path));
        await _readImage(file.path);
      }
      return;
    }
    final result = await FilePicker.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    final paths =
        result?.paths.whereType<String>().take(2 - _paths.length).toList() ??
        const [];
    if (paths.isEmpty) return;
    setState(() => _paths.addAll(paths));
  }

  Future<void> _readImage(String path) async {
    setState(() => _reading = true);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final recognized = await recognizer.processImage(
        InputImage.fromFilePath(path),
      );
      final text = recognized.text;
      final lines = recognized.blocks
          .expand((block) => block.lines)
          .map((line) => line.text.trim())
          .where((line) => line.isNotEmpty)
          .toList();
      final cnic = RegExp(
        r'\b\d{5}[- ]?\d{7}[- ]?\d\b',
      ).firstMatch(text)?.group(0)?.replaceAll(' ', '-');
      if (cnic != null && _fields['cnic']!.text.isEmpty) {
        _fields['cnic']!.text = cnic;
      }
      final dates = RegExp(
        r'\b\d{2}[./-]\d{2}[./-]\d{4}\b',
      ).allMatches(text).map((match) => match.group(0)!).toList();
      if (dates.isNotEmpty && _fields['dateOfBirth']!.text.isEmpty) {
        _fields['dateOfBirth']!.text = dates[0];
      }
      if (dates.length > 1 && _fields['issueDate']!.text.isEmpty) {
        _fields['issueDate']!.text = dates[1];
      }
      if (dates.length > 2 && _fields['expiryDate']!.text.isEmpty) {
        _fields['expiryDate']!.text = dates[2];
      }
      if (_type == 'cnic') {
        final fullName = _nameAfterLabel(
          lines,
          RegExp(r'^name\s*[:\-]?\s*(.*)$', caseSensitive: false),
        );
        final fatherName = _nameAfterLabel(
          lines,
          RegExp(
            r"^(?:father(?:'s)?|husband(?:'s)?)\s*name\s*[:\-]?\s*(.*)$",
            caseSensitive: false,
          ),
        );
        if (fullName != null && _fields['fullName']!.text.isEmpty) {
          _fields['fullName']!.text = fullName;
        }
        if (fatherName != null && _fields['fatherName']!.text.isEmpty) {
          _fields['fatherName']!.text = fatherName;
        }
      }
    } finally {
      await recognizer.close();
      if (mounted) setState(() => _reading = false);
    }
  }

  String? _nameAfterLabel(List<String> lines, RegExp label) {
    for (var index = 0; index < lines.length; index++) {
      final match = label.firstMatch(lines[index]);
      if (match == null) continue;
      final inline = _cleanOcrName(match.group(1) ?? '');
      if (inline != null) return inline;
      for (
        var next = index + 1;
        next < lines.length && next <= index + 2;
        next++
      ) {
        final candidate = _cleanOcrName(lines[next]);
        if (candidate != null) return candidate;
      }
    }
    return null;
  }

  String? _cleanOcrName(String value) {
    final candidate = value
        .replaceAll(RegExp(r"[^A-Za-z .'-]"), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (candidate.length < 3 || RegExp(r'\d').hasMatch(value)) return null;
    if (RegExp(
      r'^(name|father|husband|gender|country|identity|number|date|islamic|republic|pakistan|signature|card)$',
      caseSensitive: false,
    ).hasMatch(candidate)) {
      return null;
    }
    return candidate;
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() != true) return;
    if (_paths.isEmpty) {
      _snack('Add at least one image or PDF.');
      return;
    }
    setState(() => _saving = true);
    try {
      final extracted = <String, dynamic>{
        for (final entry in _fields.entries)
          if (entry.value.text.trim().isNotEmpty)
            entry.key: entry.value.text.trim(),
      };
      final document = await _service.uploadDocument(
        type: _type,
        displayName: _displayName.text.trim(),
        filePaths: _paths,
        extractedData: extracted,
      );
      if (mounted) Navigator.pop(context, document);
    } catch (error) {
      if (mounted) _snack(_message(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cnic = _type == 'cnic';
    final fieldKeys = cnic
        ? [
            'fullName',
            'fatherName',
            'cnic',
            'dateOfBirth',
            'issueDate',
            'expiryDate',
          ]
        : ['documentNumber', 'issueDate', 'expiryDate'];
    const labels = {
      'fullName': 'Full name',
      'fatherName': 'Father name',
      'cnic': 'CNIC number',
      'documentNumber': 'Document number',
      'dateOfBirth': 'Date of birth',
      'issueDate': 'Issue date',
      'expiryDate': 'Expiry date',
    };
    return Scaffold(
      appBar: AppBar(
        title: AppText(
          widget.initialLabel == null
              ? 'Add document'
              : 'Add ${widget.initialLabel}',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'Document type',
                border: OutlineInputBorder(),
              ),
              items:
                  {
                        ..._types,
                        if (!_types.containsKey(_type))
                          _type: widget.initialLabel ?? _type,
                      }.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: AppText(entry.value),
                        ),
                      )
                      .toList(),
              onChanged: widget.initialType != null
                  ? null
                  : (value) => setState(() {
                      _type = value!;
                      _displayName.text = _types[_type] ?? 'Document';
                    }),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _displayName,
              decoration: const InputDecoration(
                labelText: 'Document name',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Document name is required'
                  : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _paths.length >= 2 ? null : _camera,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const AppText('Camera'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _paths.length >= 2 ? null : _files,
                    icon: const Icon(Icons.upload_file_outlined),
                    label: const AppText('Gallery / PDF'),
                  ),
                ),
              ],
            ),
            if (_paths.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: AppText(
                  '${_paths.length} file${_paths.length == 1 ? '' : 's'} selected${_reading ? ' • reading text…' : ''}',
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _paths
                    .map(
                      (path) => InputChip(
                        avatar: Icon(
                          path.toLowerCase().endsWith('.pdf')
                              ? Icons.picture_as_pdf_outlined
                              : Icons.image_outlined,
                          size: 17,
                        ),
                        label: AppText(
                          path.split(RegExp(r'[\\/]')).last,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onDeleted: _saving
                            ? null
                            : () => setState(() => _paths.remove(path)),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 18),
            const AppText(
              'Review extracted information',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 6),
            const AppText(
              'OCR creates a draft only. Names may need correction if the card image is unclear.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            for (final key in fieldKeys) ...[
              TextFormField(
                controller: _fields[key],
                decoration: InputDecoration(
                  labelText: labels[key],
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            FilledButton.icon(
              onPressed: _saving || _reading ? null : _save,
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.lock_outline),
              label: const AppText('Save securely to E-Identity'),
            ),
          ],
        ),
      ),
    );
  }

  void _snack(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: AppText(message)));
}

class _EmptyVault extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyVault({required this.onAdd});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.folder_copy_outlined,
            size: 58,
            color: AppColors.primary,
          ),
          const SizedBox(height: 14),
          const AppText(
            'Your document vault is empty',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const AppText(
            'Add a CNIC or another document once, then reuse it with permission.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const AppText('Add document'),
          ),
        ],
      ),
    ),
  );
}

String _message(Object error) =>
    error.toString().replaceFirst('Exception: ', '');

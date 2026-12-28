import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:pakistanone/core/utils/secure_storage_util.dart';
import 'package:pakistanone/features/auth/providers/auth_provider.dart';
import 'package:provider/provider.dart';

import 'manage_jamaat_timings_screen.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

const _green = Color(0xFF006B3C);
const _pale = Color(0xFFEAF7F0);

class _ManagerApi {
  const _ManagerApi(this.base);
  final String base;

  Future<dynamic> request(
    String path, {
    String method = 'GET',
    Map<String, dynamic>? body,
    bool public = false,
  }) async {
    final token = public ? null : await SecureStorageUtil.getToken();
    if (!public && (token == null || token.isEmpty)) {
      throw Exception('Please sign in to continue.');
    }
    final client = http.Client();
    try {
      final response = await (() async {
        final request = http.Request(
          method,
          Uri.parse(
            '${base.replaceFirst(RegExp(r'/+$'), '')}/api/islamic/$path',
          ),
        );
        if (token != null) request.headers['Authorization'] = 'Bearer $token';
        if (body != null) {
          request.headers['Content-Type'] = 'application/json';
          request.body = jsonEncode(body);
        }
        return http.Response.fromStream(await client.send(request));
      })().timeout(const Duration(seconds: 15));
      final result = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode >= 300 || result['success'] != true) {
        throw Exception(result['message'] ?? 'Unable to complete the request.');
      }
      return result['data'];
    } finally {
      client.close();
    }
  }
}

Future<bool> confirmManagerUnregistration(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Unregister as a Manager?'),
        content: const AppText(
          'This removes your manager access for this mosque. Your saved schedule records will be kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('Unregister'),
          ),
        ],
      ),
    ) ??
    false;

Future<void> unregisterMosqueManager(String base, String managerId) async {
  await _ManagerApi(
    base,
  ).request('managers/${Uri.encodeComponent(managerId)}/me', method: 'DELETE');
}

String _error(Object? error) =>
    error.toString().replaceFirst('Exception: ', '');

String _status(Map data) => data['status'] == 'approved'
    ? 'Registered manager'
    : 'Complete registration';

class MosqueManagerRegistrationScreen extends StatefulWidget {
  const MosqueManagerRegistrationScreen({
    super.key,
    required this.mosqueId,
    required this.mosqueName,
    required this.apiGatewayUrl,
  });
  final String mosqueId, mosqueName, apiGatewayUrl;

  @override
  State<MosqueManagerRegistrationScreen> createState() => _RegistrationState();
}

class _RegistrationState extends State<MosqueManagerRegistrationScreen> {
  final _form = GlobalKey<FormState>();
  final _fields = {
    'name': TextEditingController(),
    'affiliation': TextEditingController(),
    'reason': TextEditingController(),
  };
  static const _roles = [
    'Imam / Khateeb',
    'Muezzin',
    'Mosque administrator',
    'Committee member / Trustee',
    'Caretaker / Khadim',
    'Mosque teacher',
    'Mosque student',
    'Volunteer',
    'Regular worshipper',
    'Other',
  ];
  static const _speech = MethodChannel('pakistanone/alerts_speech');
  String? _role;
  String _language = 'ur-PK';
  bool _dictating = false;
  bool? _nearby;

  Future<void> _dictate() async {
    FocusScope.of(context).unfocus();
    setState(() => _dictating = true);
    try {
      final words = await _speech.invokeMethod<String>('recognize', _language);
      if (!mounted || words == null || words.trim().isEmpty) return;
      final field = _fields['reason']!;
      final text = [
        field.text.trim(),
        words.trim(),
      ].where((part) => part.isNotEmpty).join(' ');
      if (text.length > 500) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: AppText(
              'Shorten your reason before adding more dictation.',
            ),
          ),
        );
        return;
      }
      field.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    } on PlatformException {
      if (mounted) _speechUnavailable();
    } on MissingPluginException {
      if (mounted) _speechUnavailable();
    } finally {
      if (mounted) setState(() => _dictating = false);
    }
  }

  void _speechUnavailable() => ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: AppText(
        'Speech recognition is unavailable. You can type your reason.',
      ),
    ),
  );

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    labelText: label.tr(context),
    prefixIcon: Icon(icon, color: _green),
    filled: true,
    fillColor: Theme.of(context).colorScheme.surface,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: _green.withValues(alpha: .24)),
    ),
  );
  bool _busy = false;
  bool _editing = false;
  String? _failure;
  late Future<dynamic> _registration = _api.request('$_path/me');
  _ManagerApi get _api => _ManagerApi(widget.apiGatewayUrl);
  String get _path =>
      'mosques/${Uri.encodeComponent(widget.mosqueId)}/managers';

  @override
  void initState() {
    super.initState();
    _fields['name']!.text = context.read<AuthProvider>().user?.fullName ?? '';
  }

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  void _editProfile(Map data) {
    for (final field in _fields.entries) {
      field.value.text =
          data[field.key]?.toString() ??
          (field.key == 'name'
              ? context.read<AuthProvider>().user?.fullName ?? ''
              : '');
    }
    setState(() {
      final savedRole = _fields['affiliation']!.text;
      _role = _roles.contains(savedRole) ? savedRole : 'Other';
      _nearby = data['livesNearby'] as bool?;
      _failure = null;
      _editing = true;
    });
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final editing = _editing;
      await _api.request(
        editing ? '$_path/me' : _path,
        method: editing ? 'PUT' : 'POST',
        body: {
          for (final field in _fields.entries)
            if (field.key != 'affiliation') field.key: field.value.text.trim(),
          'affiliation': _role == 'Other'
              ? _fields['affiliation']!.text.trim()
              : _role,
          'livesNearby': _nearby,
        },
      );
      if (!mounted) return;
      if (!editing) {
        Navigator.of(context).pop();
        return;
      }
      setState(() {
        _editing = false;
        _registration = _api.request('$_path/me');
      });
    } catch (error) {
      if (mounted) setState(() => _failure = _error(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _ManagerPage(
    title: 'Mosque manager',
    child: FutureBuilder<dynamic>(
      future: _registration,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _Retry(
            message: _error(snapshot.error),
            retry: () =>
                setState(() => _registration = _api.request('$_path/me')),
          );
        }
        final data = snapshot.data as Map?;
        final registered = data?['status'] == 'approved';
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: _pale,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 16),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                leading: const Icon(Icons.mosque_outlined, color: _green),
                title: AppText(
                  widget.mosqueName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: AppText(
                  data == null ? 'Manager registration' : _status(data),
                ),
              ),
            ),
            if (!registered || _editing)
              Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppText(
                      'Manager profile',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const AppText(
                      'Worshippers can see your name, mosque role, and reason for managing timings.',
                    ),
                    const SizedBox(height: 18),
                    _field('name', 'Full name', 80),
                    DropdownButtonFormField<String>(
                      initialValue: _role,
                      isExpanded: true,
                      decoration: _decoration(
                        'Role at the mosque',
                        Icons.badge_outlined,
                      ),
                      items: [
                        for (final role in _roles)
                          DropdownMenuItem(value: role, child: AppText(role)),
                      ],
                      onChanged: _busy
                          ? null
                          : (value) => setState(() => _role = value),
                      validator: (value) =>
                          value == null ? 'Choose your mosque role.' : null,
                    ),
                    const SizedBox(height: 14),
                    if (_role == 'Other')
                      _field('affiliation', 'Your role', 150),
                    _field(
                      'reason',
                      'Why do you want to manage timings?',
                      500,
                      hint:
                          'Tell worshippers how you can help keep the schedule accurate.',
                    ),
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _busy || _dictating ? null : _dictate,
                          icon: const Icon(Icons.mic_none_rounded),
                          label: AppText(
                            _dictating ? 'Listening…' : 'Dictate reason',
                          ),
                        ),
                        DropdownButton<String>(
                          value: _language,
                          items: const [
                            DropdownMenuItem(
                              value: 'ur-PK',
                              child: AppText('Urdu (اردو)'),
                            ),
                            DropdownMenuItem(
                              value: 'en-PK',
                              child: AppText('English'),
                            ),
                          ],
                          onChanged: _busy || _dictating
                              ? null
                              : (value) => setState(() => _language = value!),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<bool>(
                      initialValue: _nearby,
                      decoration: _decoration(
                        'Do you live nearby?',
                        Icons.place_outlined,
                      ),
                      items: const [
                        DropdownMenuItem(value: true, child: AppText('Yes')),
                        DropdownMenuItem(value: false, child: AppText('No')),
                      ],
                      onChanged: _busy ? null : (value) => _nearby = value,
                      validator: (value) =>
                          value == null ? 'Choose Yes or No.' : null,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _busy || _dictating ? null : _save,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: _green,
                      ),
                      child: AppText(
                        _editing ? 'Save profile' : 'Register as a Manager',
                      ),
                    ),
                    if (_editing)
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _editing = false;
                                _failure = null;
                              }),
                        child: const AppText('Cancel'),
                      ),
                  ],
                ),
              ),
            if (!_editing && data != null && data['name'] != null)
              _ManagerCard(data: data),
            if (!_editing && registered && data != null)
              FilledButton.icon(
                icon: const Icon(Icons.schedule),
                label: const AppText('Manage Jamaat timings'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ManageJamaatTimingsScreen(
                      mosqueId: widget.mosqueId,
                      mosqueName: widget.mosqueName,
                      managerId: data['_id'] as String,
                      apiGatewayUrl: widget.apiGatewayUrl,
                    ),
                  ),
                ),
              ),
            if (!_editing && registered && data != null)
              OutlinedButton.icon(
                onPressed: () => _editProfile(data),
                icon: const Icon(Icons.edit_outlined),
                label: const AppText('Edit manager profile'),
              ),
            if (_busy) const LinearProgressIndicator(),
            if (_failure != null)
              AppText(
                _failure!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        );
      },
    ),
  );

  Widget _field(String key, String label, int limit, {String? hint}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: _fields[key],
      enabled: !_busy,
      maxLength: limit,
      maxLines: key == 'reason' ? 3 : 1,
      decoration: _decoration(label, switch (key) {
        'name' => Icons.person_outline,
        'reason' => Icons.notes_rounded,
        _ => Icons.badge_outlined,
      }).copyWith(hintText: hint),
      validator: (value) =>
          value == null || value.trim().isEmpty ? 'Enter $label.' : null,
    ),
  );
}

class MosqueManagerDirectory extends StatefulWidget {
  const MosqueManagerDirectory({
    super.key,
    required this.apiGatewayUrl,
    this.mosqueId,
    this.mosqueName,
  });
  final String apiGatewayUrl;
  final String? mosqueId, mosqueName;

  @override
  State<MosqueManagerDirectory> createState() => _DirectoryState();
}

class _DirectoryState extends State<MosqueManagerDirectory> {
  bool _busy = false;
  _ManagerApi get _api => _ManagerApi(widget.apiGatewayUrl);
  bool get _public => widget.mosqueId != null;
  late Future<dynamic> _data = _load();

  Future<dynamic> _load() async {
    if (!_public) return _api.request('managers/me');
    final path = 'mosques/${Uri.encodeComponent(widget.mosqueId!)}/managers';
    final token = await SecureStorageUtil.getToken();
    final managers = await _api.request(
      path,
      public: token == null || token.isEmpty,
    );
    return {'registrations': managers};
  }

  void _refresh() => setState(() => _data = _load());

  Future<void> _mutate(Future<void> Function() update) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await update();
      if (mounted) _refresh();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(_error(error))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _rate(Map data) async {
    final rating = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: AppText('Rate ${data['name']}'),
        children: [
          for (var rating = 1; rating <= 5; rating++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, rating),
              child: AppText('$rating out of 5'),
            ),
        ],
      ),
    );
    if (rating != null && mounted) {
      await _mutate(() async {
        await _api.request(
          'managers/${data['_id']}/rating',
          method: 'PUT',
          body: {'rating': rating},
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) => _ManagerPage(
    title: _public ? 'Mosque managers and ratings' : 'My mosque roles',
    child: FutureBuilder<dynamic>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _Retry(message: _error(snapshot.error), retry: _refresh);
        }
        final list = snapshot.data['registrations'] as List;
        final ownName = context.watch<AuthProvider>().user?.fullName;
        return RefreshIndicator(
          onRefresh: () async {
            _refresh();
            try {
              await _data;
            } catch (_) {}
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              if (_public) ...[
                AppText(
                  widget.mosqueName ?? '',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const AppText(
                  'For each date, the public schedule comes from the highest-rated manager who submitted timings.',
                ),
              ],
              if (list.isEmpty)
                AppText(
                  _public
                      ? 'No managers registered yet.'
                      : 'No mosque registrations. Register from a mosque’s details page.',
                ),
              if (_busy) const LinearProgressIndicator(),
              for (final item in list.cast<Map>())
                _ManagerCard(
                  data: item,
                  subtitle: _public ? null : _status(item),
                  isMe: _public && item['isMe'] == true,
                  fallbackName: item['isMe'] == true ? ownName : null,
                  action: _public
                      ? item['isMe'] == true
                            ? OutlinedButton(
                                onPressed: _busy
                                    ? null
                                    : () async {
                                        final confirmed =
                                            await confirmManagerUnregistration(
                                              context,
                                            );
                                        if (mounted && confirmed) {
                                          await _mutate(
                                            () => unregisterMosqueManager(
                                              widget.apiGatewayUrl,
                                              item['_id'] as String,
                                            ),
                                          );
                                        }
                                      },
                                child: const AppText('Unregister as a Manager'),
                              )
                            : OutlinedButton.icon(
                                onPressed: _busy ? null : () => _rate(item),
                                icon: const Icon(Icons.star_outline),
                                label: const AppText('Rate manager'),
                              )
                      : item['mosque'] is Map
                      ? OutlinedButton(
                          onPressed: () async {
                            final mosque = item['mosque'] as Map;
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MosqueManagerRegistrationScreen(
                                  mosqueId: mosque['_id'] as String,
                                  mosqueName: mosque['name'] as String,
                                  apiGatewayUrl: widget.apiGatewayUrl,
                                ),
                              ),
                            );
                            if (mounted) _refresh();
                          },
                          child: const AppText('View my registration'),
                        )
                      : null,
                ),
            ],
          ),
        );
      },
    ),
  );
}

class _ManagerCard extends StatelessWidget {
  const _ManagerCard({
    required this.data,
    this.action,
    this.subtitle,
    this.isMe = false,
    this.fallbackName,
  });
  final Map data;
  final Widget? action;
  final String? subtitle, fallbackName;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final rating = ((data['averageRating'] as num?) ?? 0).toDouble();
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              '${data['name'] ?? fallbackName ?? 'Mosque manager'}${isMe ? ' (Me)' : ''}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var star = 1; star <= 5; star++)
                        Icon(
                          rating >= star
                              ? Icons.star_rounded
                              : rating >= star - 0.5
                              ? Icons.star_half_rounded
                              : Icons.star_border_rounded,
                          color: _green,
                          size: 18,
                        ),
                    ],
                  ),
                ),
                AppText(
                  '${rating.toStringAsFixed(1)} / 5 · ${data['ratingCount'] ?? 0} ratings',
                ),
              ],
            ),
            if (data['mosque'] is Map)
              AppText(data['mosque']['name'].toString()),
            if (subtitle != null) AppText(subtitle!),
            if (data['affiliation'] != null)
              AppText('Mosque role: ${data['affiliation']}'),
            if (data['livesNearby'] is bool)
              AppText(
                data['livesNearby'] == true
                    ? 'Lives nearby'
                    : 'Lives outside the area',
              ),
            if (data['reason'] != null) ...[
              const SizedBox(height: 6),
              AppText(data['reason'].toString()),
            ],
            if (action != null) ...[const SizedBox(height: 8), action!],
          ],
        ),
      ),
    );
  }
}

class _ManagerPage extends StatelessWidget {
  const _ManagerPage({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7FAF8),
    appBar: AppBar(
      title: AppText(title),
      backgroundColor: _green,
      foregroundColor: Colors.white,
    ),
    body: SafeArea(child: child),
  );
}

class _Retry extends StatelessWidget {
  const _Retry({required this.message, required this.retry});
  final String message;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(message, textAlign: TextAlign.center),
          TextButton(onPressed: retry, child: const AppText('Retry')),
        ],
      ),
    ),
  );
}

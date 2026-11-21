import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/services/safety_api.dart';
import 'package:pakistanone/features/alerts/widgets/emergency_directory.dart';

class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({super.key});

  @override
  State<EmergencyContactsScreen> createState() =>
      _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  static const _api = SafetyApi();
  late Future<SafetyData> _network = _api.data('/safety-network');
  late Future<SafetyData> _invitations = _api.get(
    '/safety-network/invitations',
  );
  List<SafetyData>? _draft;
  int _revision = 0;
  bool _saving = false;
  String? _error;

  void _reload() => setState(() {
    _network = _api.data('/safety-network');
    _invitations = _api.get('/safety-network/invitations');
  });

  Future<void> _editContact([int? index]) async {
    final initial = index == null ? <String, dynamic>{} : _draft![index];
    var name = initial['name'] as String? ?? '';
    var phone = initial['phone'] as String? ?? '';
    var account = initial['accountId'] as String? ?? '';
    final form = GlobalKey<FormState>();
    final entry = await showDialog<SafetyData>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          index == null ? 'Add trusted contact' : 'Edit trusted contact',
        ),
        content: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: name,
                  maxLength: 80,
                  decoration: const InputDecoration(labelText: 'Name'),
                  onChanged: (value) => name = value,
                  validator: (value) =>
                      value!.trim().isEmpty ? 'Enter a name.' : null,
                ),
                TextFormField(
                  initialValue: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'International phone',
                    hintText: '+92…',
                  ),
                  onChanged: (value) => phone = value,
                  validator: (value) =>
                      RegExp(
                        r'^\+[1-9]\d{7,14}$',
                      ).hasMatch(value!.replaceAll(RegExp(r'[ ()-]'), ''))
                      ? null
                      : 'Include the country code.',
                ),
                TextFormField(
                  initialValue: account,
                  decoration: const InputDecoration(
                    labelText: 'PakistanOne account ID (optional)',
                  ),
                  onChanged: (value) => account = value,
                  validator: (value) =>
                      value!.trim().isEmpty ||
                          RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(value.trim())
                      ? null
                      : 'Enter a valid account ID.',
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              Navigator.pop(context, <String, dynamic>{
                'name': name.trim(),
                'phone': phone.replaceAll(RegExp(r'[ ()-]'), ''),
                if (account.trim().isNotEmpty)
                  'accountId': account.trim().toLowerCase(),
              });
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    if (!mounted || entry == null) return;
    setState(() {
      if (index == null) {
        _draft!.add(entry);
      } else {
        _draft![index] = entry;
      }
    });
  }

  Future<void> _save() async {
    final entries = _draft!;
    final phones = entries.map((entry) => entry['phone']).toSet();
    final accounts = entries
        .map((entry) => entry['accountId'])
        .nonNulls
        .toList();
    if (phones.length != entries.length ||
        accounts.toSet().length != accounts.length) {
      setState(() => _error = 'Each phone and linked account must be unique.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _api.write('/safety-network', 'PUT', {
        'revision': _revision,
        'contacts': entries,
      });
      if (!mounted) return;
      setState(() => _draft = null);
      _reload();
    } catch (error) {
      if (mounted) {
        setState(
          () => _error =
              '${alertsError(error)} Reload the saved network if it changed elsewhere.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _link(SafetyData invitation, String status) async {
    setState(() => _saving = true);
    try {
      await _api.write(
        '/safety-network/invitations/${invitation['id']}',
        'PATCH',
        {'status': status},
      );
      if (mounted) _reload();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(alertsError(error))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Emergency Contacts'),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          onPressed: _saving ? null : _reload,
          tooltip: 'Refresh contacts',
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const EmergencyDirectory(),
        const SizedBox(height: 16),
        Text(
          'My Trusted Contacts',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        FutureBuilder<SafetyData>(
          future: _network,
          builder: (context, snapshot) {
            final data = snapshot.data;
            if (snapshot.connectionState != ConnectionState.done) {
              return const LinearProgressIndicator();
            }
            if (data == null) {
              return TextButton(
                onPressed: _reload,
                child: Text(alertsError(snapshot.error)),
              );
            }
            final contacts = safetyRows(data['contacts']);
            final draft = _draft;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (draft == null) ...[
                  if (contacts.isEmpty)
                    const ListTile(
                      title: Text('Set up two to five contacts to start SOS.'),
                    ),
                  for (final entry in contacts)
                    Card(
                      child: ListTile(
                        title: Text(entry['name'] as String),
                        subtitle: Text(
                          '${entry['phone']} · ${entry['linkStatus']}',
                        ),
                        trailing: ContactActions(entry['phone'] as String),
                      ),
                    ),
                  TextButton.icon(
                    onPressed: () => setState(() {
                      _revision = data['revision'] as int;
                      _draft = contacts
                          .map(
                            (entry) => <String, dynamic>{
                              'name': entry['name'],
                              'phone': entry['phone'],
                              if (entry['accountId'] != null)
                                'accountId': entry['accountId'],
                            },
                          )
                          .toList();
                      _error = null;
                    }),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Manage contacts'),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: data['accountId'] as String),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Account ID copied.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy my account ID'),
                  ),
                ] else ...[
                  for (final (index, entry) in draft.indexed)
                    ListTile(
                      title: Text(entry['name'] as String),
                      subtitle: Text(entry['phone'] as String),
                      onTap: _saving ? null : () => _editContact(index),
                      trailing: IconButton(
                        tooltip: 'Remove contact',
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: _saving
                            ? null
                            : () => setState(() => draft.removeAt(index)),
                      ),
                    ),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: _saving || draft.length >= 5
                            ? null
                            : _editContact,
                        child: const Text('Add contact'),
                      ),
                      FilledButton(
                        onPressed: _saving || draft.length < 2 ? null : _save,
                        child: const Text('Save network'),
                      ),
                      TextButton(
                        onPressed: _saving
                            ? null
                            : () => setState(() {
                                _draft = null;
                                _error = null;
                              }),
                        child: const Text('Cancel edits'),
                      ),
                    ],
                  ),
                  if (_error != null) Text(_error!),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Safety Network invitations',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        FutureBuilder<SafetyData>(
          future: _invitations,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const LinearProgressIndicator();
            }
            if (snapshot.hasError) {
              return TextButton(
                onPressed: _reload,
                child: Text(alertsError(snapshot.error)),
              );
            }
            final entries = safetyRows(snapshot.data!['data']);
            if (entries.isEmpty) {
              return const ListTile(title: Text('No invitations'));
            }
            return Column(
              children: [
                for (final entry in entries)
                  ListTile(
                    title: Text(
                      entry['status'] == 'linked'
                          ? 'Accepted contact'
                          : 'Invitation',
                    ),
                    subtitle: Text('Account ${entry['ownerId']}'),
                    trailing: TextButton(
                      onPressed: _saving
                          ? null
                          : () => _link(
                              entry,
                              entry['status'] == 'linked'
                                  ? 'revoked'
                                  : 'accepted',
                            ),
                      child: Text(
                        entry['status'] == 'linked' ? 'Revoke' : 'Accept',
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

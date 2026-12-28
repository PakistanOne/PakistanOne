import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/phone_contacts.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/services/safety_api.dart';
import 'package:pakistanone/features/alerts/widgets/emergency_directory.dart';

class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({super.key, this.api = const SafetyApi()});

  final SafetyApi api;

  @override
  State<EmergencyContactsScreen> createState() =>
      _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  SafetyApi get _api => widget.api;
  static const _contactRequestTimeout = Duration(seconds: 15);
  static final _phoneFormat = RegExp(r'^\+[1-9]\d{7,14}$');
  static final _localMobileFormat = RegExp(r'^03\d{9}$');
  late Future<SafetyData> _network = _api.data('/safety-network');
  bool _saving = false;

  void _reload() => setState(() {
    _network = _api.data('/safety-network');
  });

  Future<String?> _persist(
    SafetyData network,
    List<SafetyData> contacts,
  ) async {
    setState(() => _saving = true);
    try {
      final updated = await _api
          .write('/safety-network', 'PUT', {
            'revision': network['revision'],
            'contacts': contacts,
          })
          .timeout(_contactRequestTimeout);
      if (mounted) {
        setState(() {
          _network = Future.value(updated);
        });
      }
      return null;
    } catch (error) {
      // A write can reach the server even when its response fails.
      final SafetyData latest;
      try {
        latest = await _api
            .data('/safety-network')
            .timeout(_contactRequestTimeout);
      } catch (_) {
        return alertsError(error);
      }
      if (mounted) {
        setState(() {
          _network = Future.value(latest);
        });
      }
      final saved = safetyRows(latest['contacts']);
      if (listEquals(
        saved.map(_contactFields).toList(),
        contacts.map(_contactFields).toList(),
      )) {
        return null;
      }
      if (latest['revision'] != network['revision']) {
        return 'Your trusted contacts changed. Reopen this form and try again.';
      }
      return alertsError(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  (Object?, Object?, Object?) _contactFields(SafetyData contact) =>
      (contact['name'], contact['phone'], contact['accountId']);

  Future<void> _editContact(SafetyData network, [int? index]) async {
    final contacts = safetyRows(network['contacts']);
    final existing = index == null ? null : contacts[index];
    var name = existing?['name'] as String? ?? '';
    var phone = existing?['phone'] as String? ?? '';
    final form = GlobalKey<FormState>();
    String normalizePhone(String value) {
      final cleaned = value.trim().replaceAll(RegExp(r'[\s().-]'), '');
      final number = cleaned.startsWith('00') ? '+${cleaned.substring(2)}' : cleaned;
      return _localMobileFormat.hasMatch(number)
          ? '+92${number.substring(1)}'
          : number;
    }

    if (index == null && PhoneContacts.available) {
      try {
        final picked = await PhoneContacts.pick();
        if (!mounted || picked == null) return;
        name = picked.name.length <= 80 ? picked.name : picked.name.substring(0, 80);
        phone = normalizePhone(picked.phone);
        if (contacts.any((contact) => contact['phone'] == phone)) {
          _showError('This phone number is already saved.');
          return;
        }
        if (_phoneFormat.hasMatch(phone)) {
          final error = await _persist(network, [...contacts, {'name': name, 'phone': phone}]);
          if (mounted && error != null) _showError(error);
          return;
        }
      } on PlatformException catch (error) {
        if (!mounted) return;
        if (error.code == 'busy') return;
        _showError('The phone contact picker is unavailable.');
      } on MissingPluginException {
        if (!mounted) return;
        _showError('The phone contact picker is unavailable.');
      }
    }

    final entry = await showDialog<SafetyData>(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText(index == null ? 'Add trusted contact' : 'Edit contact'),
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
                    labelText: 'Phone number',
                    hintText: '0307 1234567',
                  ),
                  onChanged: (value) => phone = value,
                  validator: (value) {
                    final number = normalizePhone(value!);
                    if (!_phoneFormat.hasMatch(number)) {
                      return 'Enter a valid phone number, e.g. 0307 1234567.';
                    }
                    if (contacts.indexed.any(
                      (entry) =>
                          entry.$1 != index && entry.$2['phone'] == number,
                    )) {
                      return 'This phone number is already saved.';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!(form.currentState?.validate() ?? false)) return;
              Navigator.of(context).pop(<String, dynamic>{
                ...?existing,
                'name': name.trim(),
                'phone': normalizePhone(phone),
              });
            },
            child: AppText(index == null ? 'Add contact' : 'Done'),
          ),
        ],
      ),
    );
    if (!mounted || entry == null) return;
    final updated = [...contacts];
    if (index == null) {
      updated.add(entry);
    } else {
      updated[index] = entry;
    }
    final error = await _persist(network, updated);
    if (mounted && error != null) _showError(error);
  }

  Future<void> _removeContact(SafetyData network, int index) async {
    final contacts = safetyRows(network['contacts']);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Remove trusted contact?'),
        content: AppText(
          'Remove ${contacts[index]['name']} from your trusted contacts?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('Remove'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final error = await _persist(network, [...contacts]..removeAt(index));
    if (mounted && error != null) _showError(error);
  }

  void _showError(String error) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: AppText(error)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const AppText('Emergency Contacts'),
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
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
            image: const DecorationImage(
              image: AssetImage('assets/images/dashboard/pakistan_civic.png'),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
            ),
          ),
          child: const AppText(
            'Quick access to official helplines and your trusted contacts.',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
        const SizedBox(height: 16),
        const EmergencyDirectory(),
        const SizedBox(height: 16),
        FutureBuilder<SafetyData>(
          future: _network,
          builder: (context, snapshot) {
            final data = snapshot.data;
            final loading = snapshot.connectionState != ConnectionState.done;
            final contacts = safetyRows(data?['contacts']);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AppText(
                      'My Trusted Contacts',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextButton.icon(
                      onPressed:
                          _saving ||
                              loading ||
                              data == null ||
                              contacts.length >= 5
                          ? null
                          : () => _editContact(data),
                      icon: const Icon(Icons.add_circle_outline),
                      label: AppText(PhoneContacts.available
                          ? 'Choose from phone contacts'
                          : 'Add contact'),
                    ),
                  ],
                ),
                if (_saving) const AppText('Updating trusted contacts…'),
                if (loading || _saving) const LinearProgressIndicator(),
                if (snapshot.hasError)
                  ListTile(
                    title: const AppText('Could not load saved contacts.'),
                    subtitle: AppText(alertsError(snapshot.error)),
                    trailing: TextButton(
                      onPressed: _reload,
                      child: const AppText('Retry'),
                    ),
                  ),
                if (!loading && data != null) ...[
                  if (contacts.isEmpty) const AppText('No trusted contacts yet.'),
                  for (final (index, contact) in contacts.indexed)
                    Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            title: AppText(contact['name'] as String),
                            subtitle: AppText(contact['phone'] as String),
                            onTap: _saving
                                ? null
                                : () => _editContact(data, index),
                            trailing: IconButton(
                              tooltip: 'Remove contact',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: _saving
                                  ? null
                                  : () => _removeContact(data, index),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: ContactActions(contact['phone'] as String),
                          ),
                        ],
                      ),
                    ),
                  if (contacts.length < 2)
                    const AppText(
                      'Add at least two trusted contacts to start SOS.',
                    ),
                ],
              ],
            );
          },
        ),
      ],
    ),
  );
}

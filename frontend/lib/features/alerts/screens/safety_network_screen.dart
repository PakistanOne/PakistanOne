import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/phone_contacts.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/models/community_alert.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/services/safety_api.dart';
import 'package:pakistanone/features/alerts/widgets/alert_category.dart';

class SafetyNetworkScreen extends StatefulWidget {
  const SafetyNetworkScreen({super.key, this.openReviews = false});

  final bool openReviews;

  @override
  State<SafetyNetworkScreen> createState() => _SafetyNetworkScreenState();
}

class _SafetyNetworkScreenState extends State<SafetyNetworkScreen> {
  static const _api = SafetyApi();
  static const _path = '/verification-network';
  late bool _reviewing = widget.openReviews;
  late Future<SafetyData> _network = _api.data(_path);
  late Future<SafetyData> _inbox = _api.get('$_path/inbox');
  bool _saving = false;

  void _reload() => setState(() {
    if (_reviewing) {
      _inbox = _api.get('$_path/inbox');
    } else {
      _network = _api.data(_path);
    }
  });

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: AppText(text)));

  Future<void> _change(
    String path,
    String method, [
    SafetyData data = const {},
  ]) async {
    setState(() => _saving = true);
    try {
      final updated = await _api.write(path, method, data);
      if (mounted) {
        setState(() {
          _network = Future.value(updated);
        });
      }
    } catch (error) {
      if (mounted) _message(alertsError(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _add(SafetyData network) async {
    final form = GlobalKey<FormState>();
    var name = '', id = '';
    if (PhoneContacts.available) {
      try {
        final picked = await PhoneContacts.pick();
        if (!mounted || picked == null) return;
        name = picked.name.length <= 80 ? picked.name : picked.name.substring(0, 80);
      } on PlatformException {
        if (!mounted) return;
      }
    }
    final contact = await showDialog<SafetyData>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Add a verification contact'),
        content: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppText(
                  'Ask your contact to copy their PakistanOne ID from their Safety Network page.',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: name,
                  decoration: const InputDecoration(labelText: 'Contact name'),
                  textCapitalization: TextCapitalization.words,
                  maxLength: 80,
                  onChanged: (value) => name = value.trim(),
                  validator: (_) => name.isEmpty ? 'Enter a name.' : null,
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'PakistanOne account ID',
                  ),
                  autocorrect: false,
                  onChanged: (value) => id = value.trim().toLowerCase(),
                  validator: (_) {
                    if (!RegExp(r'^[a-f0-9]{24}$').hasMatch(id)) {
                      return 'Paste their 24-character ID.';
                    }
                    if (id == network['accountId']) {
                      return 'Use your contact’s ID.';
                    }
                    if (safetyRows(
                      network['members'],
                    ).any((member) => member['accountId'] == id)) {
                      return 'This contact is already in your network.';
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
              if (form.currentState?.validate() == true) {
                Navigator.pop(context, {'name': name, 'accountId': id});
              }
            },
            child: const AppText('Add contact'),
          ),
        ],
      ),
    );
    if (mounted && contact != null) {
      await _change('$_path/members', 'POST', contact);
    }
  }

  Future<void> _rename(SafetyData contact) async {
    var name = contact['name'] as String;
    final updated = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const AppText('Rename contact'),
        content: TextFormField(
          initialValue: name,
          maxLength: 80,
          onChanged: (value) => name = value.trim(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: const AppText('Cancel')),
          FilledButton(onPressed: () {
            if (name.isNotEmpty) Navigator.pop(dialog, name);
          }, child: const AppText('Save')),
        ],
      ),
    );
    if (!mounted || updated == null) return;
    await _change('$_path/members/${contact['accountId']}', 'PATCH', {'name': updated});
  }

  Future<void> _remove(SafetyData contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Remove verification contact?'),
        content: AppText(
          '${contact['name']} will stop seeing your alerts in their review list. Reviews they already submitted stay on the alert.',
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
    if (mounted && confirmed == true) {
      await _change('$_path/members/${contact['accountId']}', 'DELETE');
    }
  }

  Future<void> _openReview(SafetyData post) async {
    await Navigator.pushNamed(
      context,
      RouteNames.alertDetails,
      arguments: AlertDetailsArguments(post['id'] as String, review: true),
    );
    if (mounted) _reload();
  }

  Widget _card(Widget child) => Card(
    elevation: 0,
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: AppColors.primary.withValues(alpha: .18)),
      borderRadius: BorderRadius.circular(16),
    ),
    child: child,
  );

  List<Widget> _contacts(SafetyData network) {
    final members = safetyRows(network['members']);
    return [
      _card(
        ListTile(
          leading: const Icon(Icons.badge_outlined),
          title: const AppText('My PakistanOne ID'),
          subtitle: const AppText(
            'Share it with people who want you to review their alerts.',
          ),
          trailing: IconButton(
            tooltip: 'Copy my PakistanOne ID',
            icon: const Icon(Icons.copy_outlined),
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: network['accountId'] as String),
              );
              if (mounted) _message('PakistanOne ID copied.');
            },
          ),
        ),
      ),
      const SizedBox(height: 10),
      FilledButton.icon(
        onPressed: _saving || members.length >= 10 ? null : () => _add(network),
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const AppText('Add verification contact'),
      ),
      const SizedBox(height: 8),
      if (members.isEmpty)
        const ListTile(title: AppText('No verification contacts yet.')),
      for (final contact in members)
        _card(
          ListTile(
            leading: const Icon(Icons.person_outline, color: AppColors.primary),
            title: AppText(contact['name'] as String),
            trailing: PopupMenuButton<String>(
              enabled: !_saving,
              onSelected: (action) => action == 'rename' ? _rename(contact) : _remove(contact),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: AppText('Rename contact')),
                PopupMenuItem(value: 'remove', child: AppText('Remove contact')),
              ],
            ),
          ),
        ),
    ];
  }

  Future<SafetyData> _more(SafetyData current) async {
    final next = await _api.get('$_path/inbox', {
      'cursor': current['nextCursor'] as String,
    });
    return {
      ...next,
      'data': [...safetyRows(current['data']), ...safetyRows(next['data'])],
    };
  }

  List<Widget> _reviews(SafetyData current) {
    final rows = safetyRows(current['data']);
    return [
      if (rows.isEmpty)
        const ListTile(
          title: AppText('No alerts to review'),
          subtitle: AppText(
            'Alerts appear here when someone who added you publishes a post.',
          ),
        ),
      for (final post in rows)
        _card(
          ListTile(
            isThreeLine: true,
            leading: Icon(
              alertCategoryIcon(post['category'] as String),
              color: AppColors.primary,
            ),
            title: AppText(
              post['title'] as String,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: AppText(
              '${verificationLabels[post['myVote']] ?? 'Awaiting your review'}\n${post['description']}',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openReview(post),
          ),
        ),
      if (current['nextCursor'] != null)
        TextButton(
          onPressed: () => setState(() {
            _inbox = _more(current);
          }),
          child: const AppText('Load more alerts'),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const AppText('Safety Network'),
      centerTitle: true,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          onPressed: _saving ? null : _reload,
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: FutureBuilder<SafetyData>(
      future: _reviewing ? _inbox : _network,
      builder: (context, snapshot) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(
            ListTile(
              leading: const Icon(
                Icons.verified_user_outlined,
                color: AppColors.primary,
              ),
              title: const AppText(
                'Verify alerts with people you trust',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: AppText(
                _reviewing
                    ? 'Review alerts from people who added you to their network.'
                    : 'People you add can review your published alerts, including posts for Nearby Users.',
              ),
            ),
          ),
          const SizedBox(height: 14),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: AppText('My contacts')),
              ButtonSegment(value: true, label: AppText('Review alerts')),
            ],
            selected: {_reviewing},
            onSelectionChanged: _saving
                ? null
                : (selection) {
                    setState(() => _reviewing = selection.single);
                    _reload();
                  },
          ),
          const SizedBox(height: 12),
          if (_saving || snapshot.connectionState != ConnectionState.done)
            const LinearProgressIndicator(),
          if (snapshot.hasError &&
              snapshot.connectionState == ConnectionState.done)
            ListTile(
              title: AppText(alertsError(snapshot.error)),
              trailing: TextButton(
                onPressed: _reload,
                child: const AppText('Retry'),
              ),
            ),
          if (snapshot.connectionState == ConnectionState.done &&
              snapshot.data != null)
            ...(_reviewing
                ? _reviews(snapshot.data!)
                : _contacts(snapshot.data!)),
        ],
      ),
    ),
  );
}

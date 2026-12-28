import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pakistanone/features/auth/providers/auth_provider.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/services/safety_api.dart';
import 'package:pakistanone/features/alerts/widgets/emergency_directory.dart';

enum _Section {
  users('Users', '/api/auth/admin/users'),
  identity('CNIC', '/identity/cnic-review/pending'),
  posts('Pending review', '/api/alerts/admin/announcements/pending'),
  alerts('Manage alerts', '/api/alerts/admin/announcements', true),
  blood('Blood requests', '/api/alerts/admin/blood-requests', true),
  managers('Mosque managers', '/api/islamic/admin/mosque-managers', true),
  mosques('Mosque verification', '/api/islamic/admin/mosques'),
  suggestions('More Services', '/api/auth/admin/service-requests'),
  reports('Manage reports', '/api/alerts/admin/reports', true),
  activity('System Activity', '/api/alerts/admin/activity');

  const _Section(this.label, this.path, [this.canRemove = false]);
  final String label, path;
  final bool canRemove;
}

class AlertsAdminScreen extends StatefulWidget {
  const AlertsAdminScreen({super.key, this.api = const AlertsApi()});

  final AlertsApi api;

  @override
  State<AlertsAdminScreen> createState() => _AlertsAdminScreenState();
}

class _AlertsAdminScreenState extends State<AlertsAdminScreen>
    with WidgetsBindingObserver {
  AlertsApi get _api => widget.api;
  _Section _section = _Section.alerts;
  String _bloodScope = 'active';
  static const _visibleSections = [
    _Section.alerts, _Section.posts, _Section.reports, _Section.blood,
    _Section.managers, _Section.mosques, _Section.suggestions,
  ];
  String _source = 'interactions';
  String _reportStatus = 'all';
  late Future<bool> _allowed = _checkRole();
  late Future<SafetyData> _page = _load();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        ModalRoute.of(context)?.isCurrent == true && !_busy) {
      _refresh();
    }
  }

  void _refresh() => setState(() => _page = _load());

  Future<bool> _checkRole() async =>
      (await _api.gatewayRequest('/api/auth/internal/session', {}))['role'] ==
      'admin';

  Future<SafetyData> _load([String? cursor]) =>
      _api.gatewayRequest(_section.path, {
        if (cursor != null) 'cursor': cursor,
        if (_section == _Section.blood) 'scope': _bloodScope,
        if (_section == _Section.activity) 'source': _source,
        if (_section == _Section.reports) 'status': _reportStatus,
      });

  Future<SafetyData> _more(SafetyData current) async {
    final next = await _load(current['nextCursor'] as String);
    return {
      ...next,
      'data': [...safetyRows(current['data']), ...safetyRows(next['data'])],
    };
  }

  Future<void> _openEvidence(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && uri.scheme == 'https') {
      await openSafetyLink(context, uri);
    }
  }

  Future<void> _announcementEvidence(String id) async {
    try {
      final response = await _api.request(
        '/admin/announcements/$id/evidence',
        {},
      );
      if (!mounted) return;
      final evidence = safetyRows(response['data']);
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const AppText('Announcement evidence'),
          content: evidence.isEmpty
              ? const AppText('No attachments')
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (index, file) in evidence.indexed)
                      TextButton(
                        onPressed: () => _openEvidence(file['url'] as String),
                        child: AppText('Open ${file['type']} ${index + 1}'),
                      ),
                  ],
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const AppText('Close'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(alertsError(error))));
      }
    }
  }

  Future<void> _decision(SafetyData row, String status) async {
    final section = _section;
    final id = row['id'] as String;
    final requiresNote =
        section == _Section.reports ||
        (section == _Section.posts && status == 'rejected');
    var note = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText('Confirm decision: $status'),
        content: requiresNote
            ? TextField(
                maxLength: 500,
                decoration: const InputDecoration(labelText: 'Reason'),
                onChanged: (value) => note = value,
              )
            : null,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!requiresNote || note.trim().isNotEmpty) {
                Navigator.pop(context, true);
              }
            },
            child: const AppText('Confirm'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final path = switch (section) {
      _Section.identity => '/identity/cnic-review/$id',
      _Section.posts => '/api/alerts/admin/announcements/$id/review',
      _Section.reports => '/api/alerts/admin/reports/$id',
      _ => throw StateError('No decision for this section'),
    };
    setState(() => _busy = true);
    try {
      await _api.gatewayRequest(
        path,
        {},
        method: 'PATCH',
        body: {
          'status': status,
          if (requiresNote)
            (section == _Section.reports ? 'note' : 'reason'): note.trim(),
        },
      );
      if (mounted) setState(() => _page = _load());
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(alertsError(error))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(String id, String title) async {
    final section = _section;
    final explanation = switch (section) {
      _Section.alerts =>
        'The alert will be archived and removed from public discovery.',
      _Section.blood =>
        'The request will be closed, hidden, and stop accepting offers.',
      _Section.reports =>
        'The report will be removed from the queue and the reporter’s activity.',
      _Section.managers =>
        'The registration will be deactivated and can no longer publish Jamaat times.',
      _ => throw StateError('This section does not support removal'),
    };
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText('Remove $title?'),
        content: AppText(explanation),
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
    if (!mounted || confirmed != true || _busy) return;
    setState(() => _busy = true);
    try {
      await _api.gatewayRequest(
        '${section.path}/${Uri.encodeComponent(id)}',
        {},
        method: 'DELETE',
      );
      if (!mounted) return;
      setState(() => _page = _load());
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: AppText('Record removed.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(alertsError(error))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reviewMosque(String id, String name, bool verify) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: AppText(verify ? 'Verify $name?' : 'Reject $name?'),
        content: AppText(
          verify
              ? 'The mosque will appear on the public map.'
              : 'The mosque will stay off the public map.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const AppText('Confirm'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || _busy) return;
    setState(() => _busy = true);
    try {
      await _api.gatewayRequest(
        '/api/islamic/admin/mosques/${Uri.encodeComponent(id)}',
        {},
        method: 'PATCH',
        body: {'status': verify ? 'verified' : 'rejected'},
      );
      if (mounted) {
        setState(() => _page = _load());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(verify ? 'Mosque verified.' : 'Mosque rejected.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(alertsError(error))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteBloodHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const AppText('Delete all blood request history?'),
        content: const AppText('This hides every closed or expired request and its details across the app. Active requests are kept.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const AppText('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const AppText('Delete history')),
        ],
      ),
    );
    if (!mounted || confirmed != true || _busy) return;
    setState(() => _busy = true);
    try {
      final results = await _api.gatewayRequest(
        '/api/alerts/admin/blood-requests/history', {}, method: 'DELETE',
      );
      if (!mounted) return;
      setState(() => _page = _load());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText('${results['data']?['removed'] ?? 0} requests removed.')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText(alertsError(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showDetails(SafetyData row, String title) {
    final fields = _section == _Section.suggestions
        ? const {
            'category': 'Category',
            'priority': 'Priority',
            'status': 'Status',
            'description': 'Suggestion',
            'audience': 'Audience',
            'features': 'Requested features',
            'location': 'Location',
            'notes': 'Notes',
            'createdAt': 'Submitted',
          }
        : const {
            'category': 'Category',
            'kind': 'Type',
            'status': 'Status',
            'description': 'Details',
            'createdAt': 'Submitted',
            'publishedAt': 'Published',
          };
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: AppText(title),
        scrollable: true,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final field in fields.entries)
              if (row[field.key] != null &&
                  row[field.key].toString().trim().isNotEmpty &&
                  row[field.key].toString() != '[]')
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppText(
                    '${field.value}\n${row[field.key] is List ? (row[field.key] as List).join(', ') : row[field.key]}',
                  ),
                ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const AppText('Close'),
          ),
        ],
      ),
    );
  }

  Widget _row(SafetyData row) {
    final id = row['id'] as String? ?? '';
    final (title, subtitle) = switch (_section) {
      _Section.users => (
        '${row['fullName'] ?? 'Account'}',
        '${row['role']} · $id',
      ),
      _Section.identity => ('CNIC review', 'Account ${row['userId']}'),
      _Section.posts => ('${row['title']}', '${row['description']}'),
      _Section.alerts => (
        '${row['title']}',
        '${row['category']} · ${row['status']}',
      ),
      _Section.blood => (
        '${row['group']} · ${row['hospital']}',
        '${row['city']} · ${row['status']}',
      ),
      _Section.managers => (
        '${row['name'] ?? 'Mosque manager'}',
        '${row['mosque']?['name'] ?? 'Mosque'} · ${row['status']}',
      ),
      _Section.mosques => (
        '${row['name'] ?? 'Mosque'}',
        '${row['address'] ?? ''}\n${row['location']?['coordinates'] ?? ''}',
      ),
      _Section.suggestions => (
        '${row['title'] ?? 'Service suggestion'}',
        '${row['category']} · ${row['priority']} · ${row['status']}',
      ),
      _Section.reports => (
        '${row['reason']} · ${row['status']}',
        '${row['announcement']?['title'] ?? row['announcementId']}\n${row['text'] ?? ''}',
      ),
      _Section.activity => (
        '${row['kind']}',
        '${row['createdAt'] ?? ''}\n${row['decision'] ?? row['audit'] ?? ''}',
      ),
    };
    final options = switch (_section) {
      _Section.identity => const ['approved', 'rejected'],
      _Section.posts => const ['published', 'rejected'],
      _Section.reports when row['status'] == 'pending' => const [
        'upheld',
        'dismissed',
      ],
      _ => const <String>[],
    };
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(title: AppText(title), subtitle: AppText(subtitle.trim())),
          if (row['riskSignals'] case final List<dynamic> values
              when values.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppText(values.join(' · ')),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Wrap(
              children: [
                if (_section == _Section.identity)
                  for (final (index, url)
                      in (row['evidence'] as List<dynamic>? ?? const [])
                          .indexed)
                    TextButton(
                      onPressed: () => _openEvidence(url as String),
                      child: AppText('Open evidence ${index + 1}'),
                    ),
                if (_section == _Section.posts &&
                    (row['attachmentCount'] as int? ?? 0) > 0)
                  TextButton(
                    onPressed: () => _announcementEvidence(id),
                    child: const AppText('View evidence'),
                  ),
                for (final option in options)
                  TextButton(
                    onPressed: _busy ? null : () => _decision(row, option),
                    child: AppText(option),
                  ),
                if (_section == _Section.alerts ||
                    _section == _Section.suggestions)
                  TextButton.icon(
                    onPressed: () => _showDetails(row, title),
                    icon: const Icon(Icons.visibility_outlined),
                    label: const AppText('View details'),
                  ),
                if (_section == _Section.mosques) ...[
                  FilledButton.tonal(
                    onPressed: _busy || id.isEmpty
                        ? null
                        : () => _reviewMosque(id, title, true),
                    child: const AppText('Verify'),
                  ),
                  TextButton(
                    onPressed: _busy || id.isEmpty
                        ? null
                        : () => _reviewMosque(id, title, false),
                    child: const AppText('Reject'),
                  ),
                ],
                if (_section.canRemove)
                  TextButton.icon(
                    onPressed: _busy || id.isEmpty
                        ? null
                        : () => _remove(id, title),
                    icon: const Icon(Icons.delete_outline),
                    label: AppText(_section == _Section.managers ? 'Remove mosque manager' : 'Delete'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      title: const AppText('Administration'),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          tooltip: 'Refresh records',
          icon: const Icon(Icons.refresh),
          onPressed: _busy ? null : _refresh,
        ),
        IconButton(
          tooltip: 'Sign out',
          icon: const Icon(Icons.logout),
          onPressed: () async {
            await context.read<AuthProvider>().logout();
            if (context.mounted) {
              Navigator.of(context).pushNamedAndRemoveUntil(RouteNames.login, (_) => false);
            }
          },
        ),
      ],
    ),
    body: FutureBuilder<bool>(
      future: _allowed,
      builder: (context, access) {
        if (access.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (access.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(() => _allowed = _checkRole()),
              child: AppText(alertsError(access.error)),
            ),
          );
        }
        if (access.data != true) {
          return const Center(child: AppText('Administrator access is required.'));
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: DropdownButtonFormField<_Section>(
                initialValue: _section,
                decoration: const InputDecoration(labelText: 'Review area'),
                items: [
                  for (final section in _visibleSections)
                    DropdownMenuItem(
                      value: section,
                      child: AppText(section.label),
                    ),
                ],
                onChanged: _busy
                    ? null
                    : (value) => setState(() {
                        _section = value ?? _Section.alerts;
                        _page = _load();
                      }),
              ),
            ),
            if (_section == _Section.blood)
              Wrap(
                spacing: 12,
                children: [
                  ChoiceChip(
                    label: const AppText('Active'),
                    selected: _bloodScope == 'active',
                    onSelected: _busy ? null : (_) => setState(() {
                      _bloodScope = 'active';
                      _page = _load();
                    }),
                  ),
                  ChoiceChip(
                    label: const AppText('History'),
                    selected: _bloodScope == 'history',
                    onSelected: _busy ? null : (_) => setState(() {
                      _bloodScope = 'history';
                      _page = _load();
                    }),
                  ),
                  if (_bloodScope == 'history')
                    TextButton(
                      onPressed: _busy ? null : _deleteBloodHistory,
                      child: const AppText('Delete complete history'),
                    ),
                ],
              ),
            if (_section == _Section.activity || _section == _Section.reports)
              DropdownButton<String>(
                value: _section == _Section.activity ? _source : _reportStatus,
                items: [
                  for (final value
                      in _section == _Section.activity
                          ? ['interactions', 'announcements']
                          : ['all', 'pending', 'upheld', 'dismissed'])
                    DropdownMenuItem(
                      value: value,
                      child: AppText(value == 'all' ? 'All reports' : value),
                    ),
                ],
                onChanged: _busy
                    ? null
                    : (value) {
                        if (value == null) return;
                        setState(() {
                          if (_section == _Section.activity) {
                            _source = value;
                          } else {
                            _reportStatus = value;
                          }
                          _page = _load();
                        });
                      },
              ),
            Expanded(
              child: FutureBuilder<SafetyData>(
                future: _page,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final data = snapshot.data;
                  if (data == null) {
                    return Center(
                      child: TextButton(
                        onPressed: () => setState(() => _page = _load()),
                        child: AppText(alertsError(snapshot.error)),
                      ),
                    );
                  }
                  final rows = safetyRows(data['data']);
                  if (rows.isEmpty) {
                    return Center(
                      child: AppText(
                        _section == _Section.posts
                            ? 'No announcements are awaiting review.'
                            : 'No records in this view.',
                      ),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      for (final row in rows) _row(row),
                      if (data['nextCursor'] != null)
                        TextButton(
                          onPressed: () => setState(() => _page = _more(data)),
                          child: const AppText('Load more'),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    ),
  );
}

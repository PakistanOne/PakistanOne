import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/services/safety_api.dart';
import 'package:pakistanone/features/alerts/widgets/emergency_directory.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

enum _Section {
  users('Users', '/api/auth/admin/users'),
  identity('CNIC', '/identity/cnic-review/pending'),
  posts('Announcements', '/api/alerts/admin/announcements/pending'),
  reports('Reports', '/api/alerts/admin/reports'),
  activity('System Activity', '/api/alerts/admin/activity');

  const _Section(this.label, this.path);
  final String label, path;
}

class AlertsAdminScreen extends StatefulWidget {
  const AlertsAdminScreen({super.key});

  @override
  State<AlertsAdminScreen> createState() => _AlertsAdminScreenState();
}

class _AlertsAdminScreenState extends State<AlertsAdminScreen> {
  static const _api = AlertsApi();
  _Section _section = _Section.users;
  String _source = 'interactions';
  String _reportStatus = 'pending';
  late Future<bool> _allowed = _checkRole();
  late Future<SafetyData> _page = _load();
  bool _busy = false;

  Future<bool> _checkRole() async =>
      (await _api.gatewayRequest('/api/auth/internal/session', {}))['role'] ==
      'admin';

  Future<SafetyData> _load([String? cursor]) =>
      _api.gatewayRequest(_section.path, {
        if (cursor != null) 'cursor': cursor,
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
                decoration: InputDecoration(labelText: 'Reason'.tr(context)),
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

  Widget _row(SafetyData row) {
    final id = row['id'] as String? ?? '';
    final (title, subtitle) = switch (_section) {
      _Section.users => (
        '${row['fullName'] ?? 'Account'}',
        '${row['role']} · $id',
      ),
      _Section.identity => ('CNIC review', 'Account ${row['userId']}'),
      _Section.posts => ('${row['title']}', '${row['description']}'),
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
      title: const AppText('Alerts Admin'),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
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
          return const Center(
            child: AppText('Administrator access is required.'),
          );
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: DropdownButtonFormField<_Section>(
                initialValue: _section,
                decoration: InputDecoration(labelText: 'Review area'.tr(context)),
                items: [
                  for (final section in _Section.values)
                    DropdownMenuItem(
                      value: section,
                      child: AppText(section.label),
                    ),
                ],
                onChanged: _busy
                    ? null
                    : (value) => setState(() {
                        _section = value ?? _Section.users;
                        _page = _load();
                      }),
              ),
            ),
            if (_section == _Section.activity || _section == _Section.reports)
              DropdownButton<String>(
                value: _section == _Section.activity ? _source : _reportStatus,
                items: [
                  for (final value
                      in _section == _Section.activity
                          ? ['interactions', 'announcements']
                          : ['pending', 'upheld', 'dismissed'])
                    DropdownMenuItem(value: value, child: AppText(value)),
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
                    return const Center(
                      child: AppText('No records in this view.'),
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

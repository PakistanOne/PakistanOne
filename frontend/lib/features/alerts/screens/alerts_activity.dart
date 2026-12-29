import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/alerts/models/community_alert.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';

class AlertsActivity extends StatefulWidget {
  const AlertsActivity({super.key, this.viewer});
  final LatLng? viewer;

  @override
  State<AlertsActivity> createState() => _AlertsActivityState();
}

class _AlertsActivityState extends State<AlertsActivity>
    with WidgetsBindingObserver {
  final _api = const AlertsApi();
  bool _mine = true;
  bool _deleting = false;
  String? _status;
  late Future<Map<String, dynamic>> _items = _fetch();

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
        ModalRoute.of(context)?.isCurrent == true) {
      _select(_mine);
    }
  }

  Future<Map<String, dynamic>> _fetch([String? cursor]) =>
      _api.request(_mine ? '/announcements/mine' : '/activity/mine', {
        if (_mine && _status != null) 'status': _status!,
        if (cursor != null) 'cursor': cursor,
      });

  Future<Map<String, dynamic>> _more(Map<String, dynamic> current) async {
    final next = await _fetch(current['nextCursor'] as String);
    return {
      ...next,
      'data': [...current['data'] as List, ...next['data'] as List],
    };
  }

  void _select(bool mine) => setState(() {
    _mine = mine;
    _items = _fetch();
  });

  Future<void> _deletePost(String id) async {
    if (_deleting) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const AppText('Delete announcement'),
        content: const AppText(
          'This announcement will be removed from Alerts & Safety.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const AppText('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || _deleting) return;
    setState(() => _deleting = true);
    try {
      await _api.request(
        '/announcements/${Uri.encodeComponent(id)}',
        {},
        method: 'DELETE',
      );
      if (mounted) _select(_mine);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(alertsError(error))));
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = colors.primary;
    final tint = accent.withValues(alpha: .10);
    final outline = accent.withValues(alpha: .24);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<bool>(
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? tint
                    : colors.surface,
              ),
              foregroundColor: WidgetStatePropertyAll(accent),
              side: WidgetStatePropertyAll(BorderSide(color: outline)),
              textStyle: const WidgetStatePropertyAll(
                TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            segments: const [
              ButtonSegment(
                value: true,
                icon: Icon(Icons.article_outlined),
                label: AppText('My posts'),
              ),
              ButtonSegment(
                value: false,
                icon: Icon(Icons.forum_outlined),
                label: AppText('My responses'),
              ),
            ],
            showSelectedIcon: false,
            selected: {_mine},
            onSelectionChanged: (selected) => _select(selected.single),
          ),
        ),
        if (_mine)
          SizedBox(
            height: 50,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              children: [
                for (final status in <String?>[
                  null,
                  'pending',
                  'published',
                  'resolved',
                  'rejected',
                  'archived',
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: AppText(status ?? 'All'),
                      shape: const StadiumBorder(),
                      side: BorderSide(color: outline),
                      showCheckmark: false,
                      selectedColor: accent,
                      backgroundColor: colors.surface,
                      labelStyle: TextStyle(
                        color: _status == status ? colors.onPrimary : accent,
                        fontWeight: FontWeight.w600,
                      ),
                      selected: _status == status,
                      onSelected: (_) => setState(() {
                        _status = status;
                        _items = _fetch();
                      }),
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: FutureBuilder<Map<String, dynamic>>(
            future: _items,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: () => _select(_mine),
                    child: AppText(alertsError(snapshot.error)),
                  ),
                );
              }
              final rows =
                  (snapshot.data?['data'] as List<dynamic>? ?? const [])
                      .cast<Map<String, dynamic>>();
              if (rows.isEmpty) {
                return const Center(child: AppText('No activity yet.'));
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
                children: [
                  for (final row in rows)
                    Card(
                      elevation: 0,
                      color: colors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: outline),
                      ),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: tint,
                          foregroundColor: accent,
                          child: Icon(
                            _mine
                                ? Icons.article_outlined
                                : Icons.forum_outlined,
                          ),
                        ),
                        title: AppText(
                          (row[_mine ? 'title' : 'kind'] as String?) ??
                              'Alert activity',
                        ),
                        subtitle: switch (row['status']) {
                          final String status => AppText(
                            status,
                            style: TextStyle(color: accent),
                          ),
                          _ => null,
                        },
                        trailing: switch ((
                          _mine,
                          row['id'],
                          row['announcementId'],
                        )) {
                          (true, final String id, _) => IconButton(
                            onPressed: _deleting ? null : () => _deletePost(id),
                            tooltip: 'Delete announcement',
                            icon: Icon(
                              Icons.delete_outline,
                              color: colors.error,
                            ),
                          ),
                          (false, _, final String _) => const Icon(
                            Icons.chevron_right,
                          ),
                          _ => null,
                        },
                        onTap: switch (row[_mine ? 'id' : 'announcementId']) {
                          final String id => () async {
                            await Navigator.pushNamed(
                              context,
                              RouteNames.alertDetails,
                              arguments: AlertDetailsArguments(
                                id,
                                viewer: widget.viewer,
                                ownSubmission: _mine,
                              ),
                            );
                            if (mounted) _select(_mine);
                          },
                          _ => null,
                        },
                      ),
                    ),
                  if (snapshot.data?['nextCursor'] != null)
                    TextButton(
                      onPressed: () =>
                          setState(() => _items = _more(snapshot.data!)),
                      child: const AppText('Load more'),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

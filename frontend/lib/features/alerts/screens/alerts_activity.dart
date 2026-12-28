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

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: AppText('My posts')),
            ButtonSegment(value: false, label: AppText('My responses')),
          ],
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
            final rows = (snapshot.data?['data'] as List<dynamic>? ?? const [])
                .cast<Map<String, dynamic>>();
            if (rows.isEmpty) {
              return const Center(child: AppText('No activity yet.'));
            }
            return ListView(
              children: [
                for (final row in rows)
                  ListTile(
                    leading: const Icon(Icons.history),
                    title: AppText(
                      (row[_mine ? 'title' : 'kind'] as String?) ??
                          'Alert activity',
                    ),
                    subtitle: switch (row['status']) {
                      final String status => AppText(status),
                      _ => null,
                    },
                    trailing: (_mine || row['announcementId'] != null)
                        ? const Icon(Icons.chevron_right)
                        : null,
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

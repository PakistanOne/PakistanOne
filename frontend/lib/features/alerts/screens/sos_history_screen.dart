import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/screens/emergency_sos_screen.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/services/safety_api.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class SosHistoryScreen extends StatefulWidget {
  const SosHistoryScreen({super.key});

  @override
  State<SosHistoryScreen> createState() => _SosHistoryScreenState();
}

class _SosHistoryScreenState extends State<SosHistoryScreen> {
  static const _api = SafetyApi();
  bool _inbox = false;
  String? _status;
  late Future<SafetyData> _items = _load();

  Future<SafetyData> _load([String? cursor]) =>
      _api.get(_inbox ? '/sos/inbox' : '/sos/history', {
        if (!_inbox && _status != null) 'status': _status!,
        if (cursor != null) 'cursor': cursor,
      });

  void _refresh() => setState(() => _items = _load());

  Future<SafetyData> _more(SafetyData previous) async {
    final next = await _load(previous['nextCursor'] as String);
    return {
      ...next,
      'data': [...safetyRows(previous['data']), ...safetyRows(next['data'])],
    };
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: AppText(_inbox ? 'SOS Inbox' : 'SOS History'),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          onPressed: _refresh,
          tooltip: 'Refresh sessions'.tr(context),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: AppText('My history')),
              ButtonSegment(value: true, label: AppText('Inbox')),
            ],
            selected: {_inbox},
            onSelectionChanged: (selected) => setState(() {
              _inbox = selected.single;
              _items = _load();
            }),
          ),
        ),
        if (!_inbox)
          SizedBox(
            height: 50,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              children: [
                for (final label in [
                  'All',
                  'Active',
                  'Completed',
                  'Cancelled',
                  'Expired',
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: AppText(label),
                      selected:
                          _status ==
                          (label == 'All' ? null : label.toLowerCase()),
                      onSelected: (_) => setState(() {
                        _status = label == 'All' ? null : label.toLowerCase();
                        _items = _load();
                      }),
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: FutureBuilder<SafetyData>(
            future: _items,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: _refresh,
                    child: AppText(alertsError(snapshot.error)),
                  ),
                );
              }
              final current = snapshot.data!;
              final rows = safetyRows(current['data']);
              if (rows.isEmpty) {
                return Center(
                  child: AppText(
                    _inbox ? 'No active SOS messages' : 'No SOS sessions',
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  for (final item in rows)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.sos),
                        title: AppText(
                          _inbox ? 'Trusted contact SOS' : 'Emergency SOS',
                        ),
                        subtitle: AppText(
                          '${item['status']} · ${_time(context, item['startedAt'])}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          await Navigator.push<void>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EmergencySosScreen(
                                sessionId: item['id'] as String,
                                recipient: _inbox,
                              ),
                            ),
                          );
                          if (mounted) _refresh();
                        },
                      ),
                    ),
                  if (current['nextCursor'] != null)
                    TextButton(
                      onPressed: () => setState(() => _items = _more(current)),
                      child: const AppText('Load more'),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );

  String _time(BuildContext context, Object? value) {
    final local = DateTime.tryParse(value as String? ?? '')?.toLocal();
    if (local == null) return '';
    final formats = MaterialLocalizations.of(context);
    return '${formats.formatMediumDate(local)} · ${formats.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
  }
}

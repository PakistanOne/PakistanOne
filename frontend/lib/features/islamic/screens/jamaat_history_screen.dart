import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pakistanone/features/islamic/services/jamaat_time_rules.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class JamaatHistoryScreen extends StatefulWidget {
  const JamaatHistoryScreen({
    super.key,
    required this.mosqueName,
    required this.endpoint,
  });

  final String mosqueName;
  final Uri endpoint;

  @override
  State<JamaatHistoryScreen> createState() => _JamaatHistoryScreenState();
}

class _JamaatHistoryScreenState extends State<JamaatHistoryScreen> {
  static const _green = Color(0xFF006B3C);
  final _client = http.Client();
  final _rows = <Map<String, dynamic>>[];
  String? _nextBefore, _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  Future<void> _load({bool more = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await _client
          .get(
            more
                ? widget.endpoint.replace(
                    queryParameters: {'before': _nextBefore!},
                  )
                : widget.endpoint,
          )
          .timeout(const Duration(seconds: 15));
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        throw Exception(body['message'] ?? 'Could not load Jamaat history.');
      }
      final rows = (body['data'] as List<dynamic>).cast<Map<String, dynamic>>();
      if (!mounted) return;
      setState(() {
        if (!more) _rows.clear();
        _rows.addAll(rows);
        _nextBefore = body['nextBefore'] as String?;
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is FormatException
              ? 'Could not load Jamaat history.'
              : error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _time(Object? value) {
    final minutes = value is String
        ? JamaatTimeRules.parseMinutes(value)
        : null;
    if (minutes == null) return 'Unavailable';
    return MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60));
  }

  Widget _day(Map<String, dynamic> row) {
    final date = row['date'] as String;
    final parsed = DateTime.tryParse(date);
    final timings = row['timings'] as Map<String, dynamic>;
    final localizations = MaterialLocalizations.of(context);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFDDE9E2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              parsed == null ? date : localizations.formatFullDate(parsed),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            for (final prayer in const {
              'fajr': 'Fajr',
              'dhuhr': 'Dhuhr',
              'asr': 'Asr',
              'maghrib': 'Maghrib',
              'isha': 'Isha',
            }.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(child: AppText(prayer.value)),
                    AppText(_time(timings[prayer.key])),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const AppText('Jamaat Timing History'),
      backgroundColor: _green,
      foregroundColor: Colors.white,
    ),
    body: RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          AppText(
            widget.mosqueName,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const AppText('Past, current and upcoming schedules · Pakistan time'),
          const SizedBox(height: 14),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            ListTile(
              title: AppText(_error!),
              trailing: TextButton(
                onPressed: () =>
                    _load(more: _rows.isNotEmpty && _nextBefore != null),
                child: const AppText('Retry'),
              ),
            ),
          if (!_loading && _error == null && _rows.isEmpty)
            const AppText('No Jamaat schedules are available for this mosque.'),
          for (final row in _rows) _day(row),
          if (_nextBefore != null && _error == null)
            TextButton(
              onPressed: _loading ? null : () => _load(more: true),
              child: const AppText('Load older timings'),
            ),
        ],
      ),
    ),
  );
}

import 'dart:async';
import 'dart:convert';
import '../services/jamaat_time_rules.dart';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pakistanone/core/utils/secure_storage_util.dart';

class ManageJamaatTimingsScreen extends StatefulWidget {
  const ManageJamaatTimingsScreen({
    super.key,
    required this.mosqueId,
    required this.managerId,
    required this.mosqueName,
    required this.apiGatewayUrl,
  });

  final String mosqueId;
  final String managerId;
  final String mosqueName;
  final String apiGatewayUrl;

  @override
  State<ManageJamaatTimingsScreen> createState() =>
      _ManageJamaatTimingsScreenState();
}

class _ManageJamaatTimingsScreenState extends State<ManageJamaatTimingsScreen> {
  static const green = Color(0xFF006B3C);
  static const dark = Color(0xFF17352A);
  static const pale = Color(0xFFEAF7F0);
  static const prayers = <String, String>{
    'fajr': 'Fajr',
    'dhuhr': 'Dhuhr',
    'asr': 'Asr',
    'maghrib': 'Maghrib',
    'isha': 'Isha',
  };

  final http.Client _client = http.Client();
  final Map<String, TimeOfDay> _times = {};
  final Map<String, TimeOfDay> _existingTimes = {};
  bool _loadingTimes = true;
  int _loadRequest = 0;
  static DateTime _pakistanNow() =>
      DateTime.now().toUtc().add(const Duration(hours: 5));
  DateTime _date = DateUtils.dateOnly(_pakistanNow());
  bool _saving = false;
  String? _error;
  String? _success;

  @override
  void initState() {
    super.initState();
    _loadExistingTimes();
  }

  bool _isLocked(String prayer) {
    final now = _pakistanNow();
    if (_date.isBefore(DateUtils.dateOnly(now))) return true;
    final existing = _existingTimes[prayer];
    return DateUtils.isSameDay(_date, now) &&
        JamaatTimeRules.lockedToday(
          prayer,
          existing == null ? null : existing.hour * 60 + existing.minute,
          now.hour * 60 + now.minute,
        );
  }

  // Use the same documented display endpoint as details and the map.
  // Never copy the trusted manager's past values into this manager's PUT.
  Future<void> _loadExistingTimes() async {
    final request = ++_loadRequest;
    final date = _apiDate;
    setState(() {
      _loadingTimes = true;
      _existingTimes.clear();
      _error = null;
    });
    try {
      final base = widget.apiGatewayUrl.replaceFirst(RegExp(r'/+$'), '');
      final response = await _client
          .get(
            Uri.parse(
              '$base/api/islamic/mosques/'
              '${Uri.encodeComponent(widget.mosqueId)}/jamaat-timings/display',
            ).replace(queryParameters: {'date': date}),
          )
          .timeout(const Duration(seconds: 15));
      if (!mounted || request != _loadRequest) return;
      if (response.statusCode == 404) return;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Unable to check existing Jamaat timings. Select the date again to retry.',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map ||
          decoded['success'] == false ||
          decoded['data'] is! Map) {
        throw Exception('Existing Jamaat timings were not returned correctly.');
      }
      final data = decoded['data'] as Map;
      for (final prayer in prayers.keys) {
        final value = data[prayer];
        if (value is! String) continue;
        final match = RegExp(
          r'^([01]\d|2[0-3]):([0-5]\d)$',
        ).firstMatch(value.trim());
        if (match != null) {
          _existingTimes[prayer] = TimeOfDay(
            hour: int.parse(match[1]!),
            minute: int.parse(match[2]!),
          );
        }
      }
    } catch (error) {
      if (mounted && request == _loadRequest) {
        setState(
          () => _error = error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted && request == _loadRequest) {
        setState(() => _loadingTimes = false);
      }
    }
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  String _two(int value) => value.toString().padLeft(2, '0');
  String get _apiDate =>
      '${_date.year.toString().padLeft(4, '0')}-'
      '${_two(_date.month)}-${_two(_date.day)}';
  String _apiTime(TimeOfDay value) =>
      '${_two(value.hour)}:${_two(value.minute)}';

  Widget _pickerTheme(BuildContext context, Widget? child) => Theme(
    data: Theme.of(
      context,
    ).copyWith(colorScheme: ColorScheme.fromSeed(seedColor: green)),
    child: child!,
  );

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      builder: _pickerTheme,
    );
    if (!mounted || selected == null) return;
    setState(() {
      _date = DateUtils.dateOnly(selected);
      _times.clear();
      _error = null;
      _success = null;
    });
    await _loadExistingTimes();
  }

  Future<void> _chooseTime(String prayer) async {
    if (_loadingTimes || _isLocked(prayer)) return;
    final selected = await showTimePicker(
      context: context,
      initialTime:
          _times[prayer] ??
          (JamaatTimeRules.correctingInvalidPeriod(
                prayer,
                _existingTimes[prayer] == null
                    ? null
                    : _existingTimes[prayer]!.hour * 60 +
                          _existingTimes[prayer]!.minute,
              )
              ? null
              : _existingTimes[prayer]) ??
          TimeOfDay(
            hour: JamaatTimeRules.defaultMinutes[prayer]! ~/ 60,
            minute: JamaatTimeRules.defaultMinutes[prayer]! % 60,
          ),
      builder: _pickerTheme,
    );
    if (!mounted || selected == null) return;
    setState(() {
      _times[prayer] = selected;
      _error = null;
      _success = null;
    });
  }

  String? _backendMessage(Map<String, dynamic>? body) {
    final message = body?['message'];
    return message is String && message.trim().isNotEmpty ? message : null;
  }

  Future<void> _save() async {
    if (_saving || _loadingTimes) return;
    final now = _pakistanNow();
    final today = DateUtils.dateOnly(now);
    if (_date.isBefore(today)) {
      setState(() => _error = 'Past dates cannot be edited.');
      return;
    }
    final isToday = DateUtils.isSameDay(_date, now);
    final missing = prayers.keys.where((key) => !_times.containsKey(key));
    if (!isToday && missing.isNotEmpty) {
      setState(() {
        _error =
            'Please select a time for ${missing.map((key) => prayers[key]).join(', ')}.';
        _success = null;
      });
      return;
    }
    if (widget.managerId.trim().isEmpty || widget.mosqueId.trim().isEmpty) {
      setState(() {
        _error =
            'Manager access is missing. Return to the manager screen and try again.';
        _success = null;
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
      _success = null;
    });
    try {
      final token = await SecureStorageUtil.getToken();
      if (token == null || token.trim().isEmpty) {
        throw Exception('Please sign in to save Jamaat timings.');
      }
      if (!mounted) return;
      // Recheck just before PUT: a prayer may have passed while editing.
      if (isToday) {
        await _loadExistingTimes();
        if (!mounted) return;
        if (_error != null) return;
      }
      final saveNow = _pakistanNow();
      if (_date.isBefore(DateUtils.dateOnly(saveNow))) {
        throw Exception(
          'The selected date has passed. Please select today again.',
        );
      }
      final savingToday = DateUtils.isSameDay(_date, saveNow);
      final editableTimes = <String, String>{};
      for (final entry in _times.entries) {
        final existing = _existingTimes[entry.key];
        final minutes = entry.value.hour * 60 + entry.value.minute;
        final existingMinutes = existing == null
            ? null
            : existing.hour * 60 + existing.minute;
        if (!JamaatTimeRules.validPeriod(entry.key, minutes)) {
          throw Exception(
            entry.key == 'fajr'
                ? 'Fajr Jamaat must be in AM. Choose the mosque’s morning time.'
                : 'Dhuhr Jamaat must be in PM. Check AM/PM in the time picker.',
          );
        }
        if (savingToday &&
            JamaatTimeRules.lockedToday(
              entry.key,
              existingMinutes,
              saveNow.hour * 60 + saveNow.minute,
            )) {
          continue;
        }
        if (savingToday &&
            !JamaatTimeRules.canSaveToday(
              entry.key,
              minutes,
              existingMinutes,
              saveNow.hour * 60 + saveNow.minute,
            )) {
          throw Exception(
            '${prayers[entry.key]} has passed today. Keep its saved time, or select a future date to change it.',
          );
        }
        editableTimes[entry.key] = _apiTime(entry.value);
      }
      if (editableTimes.isEmpty) {
        throw Exception(
          'Select an upcoming Jamaat time or correct an invalid AM/PM value.',
        );
      }
      final base = widget.apiGatewayUrl.replaceFirst(RegExp(r'/+$'), '');
      final uri = Uri.parse(
        '$base/api/islamic/mosques/'
        '${Uri.encodeComponent(widget.mosqueId)}/jamaat-timings',
      );
      final response = await _client
          .put(
            uri,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'managerId': widget.managerId,
              'date': _apiDate,
              // Omitted fields must retain their existing backend values.
              ...editableTimes,
            }),
          )
          .timeout(const Duration(seconds: 15));

      Map<String, dynamic>? body;
      if (response.body.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) body = decoded;
        } on FormatException {
          // Status still determines the outcome for non-JSON responses.
        }
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          _backendMessage(body) ??
              (response.statusCode == 401
                  ? 'Please sign in again to save Jamaat timings.'
                  : response.statusCode == 403
                  ? 'You do not have permission to manage this mosque.'
                  : 'Unable to save Jamaat timings. Please try again.'),
        );
      }
      if (body?['success'] == false) {
        throw Exception(
          _backendMessage(body) ?? 'Unable to save Jamaat timings.',
        );
      }
      if (!mounted) return;
      setState(() {
        _success =
            _backendMessage(body) ?? 'Jamaat timings saved successfully.';
      });
      Navigator.of(context).pop(true);
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _error = 'The request timed out. Please try saving again.';
      });
    } on http.ClientException {
      if (!mounted) return;
      setState(() {
        _error =
            'Unable to connect. Check your internet connection and try again.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _notice(String message, {required bool error}) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: error ? const Color(0xFFFFF1F0) : pale,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          error ? Icons.error_outline_rounded : Icons.check_circle_rounded,
          size: 18,
          color: error ? Colors.redAccent : green,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(fontSize: 12, height: 1.4),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7FAF8),
    appBar: AppBar(
      backgroundColor: green,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      toolbarHeight: 58,
      title: const Text(
        'Manage Jamaat Timings',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: pale,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD7EADF)),
            ),
            child: Column(
              children: [
                const Icon(Icons.mosque_rounded, color: green, size: 32),
                const SizedBox(height: 8),
                Text(
                  widget.mosqueName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: dark,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Choose the date and the five Jamaat timings.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: dark, fontSize: 11.5, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFDDE9E2)),
            ),
            child: Column(
              children: [
                ListTile(
                  enabled: !_saving,
                  onTap: _saving ? null : _chooseDate,
                  leading: const Icon(
                    Icons.calendar_month_rounded,
                    color: green,
                  ),
                  title: const Text(
                    'Date',
                    style: TextStyle(
                      color: dark,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    MaterialLocalizations.of(context).formatMediumDate(_date),
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(
                    Icons.edit_calendar_outlined,
                    size: 20,
                    color: green,
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                for (final entry in prayers.entries)
                  ListTile(
                    enabled:
                        !_saving && !_loadingTimes && !_isLocked(entry.key),
                    onTap: _saving || _loadingTimes || _isLocked(entry.key)
                        ? null
                        : () => _chooseTime(entry.key),
                    leading: const Icon(
                      Icons.schedule_rounded,
                      color: green,
                      size: 21,
                    ),
                    title: Text(
                      entry.value,
                      style: const TextStyle(
                        color: dark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          (_isLocked(entry.key)
                                      ? _existingTimes[entry.key]
                                      : _times[entry.key] ??
                                            _existingTimes[entry.key])
                                  ?.format(context) ??
                              'Select time',
                          style: const TextStyle(
                            color: green,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: green,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (_error != null) _notice(_error!, error: true),
          if (_success != null) _notice(_success!, error: false),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _saving || _loadingTimes ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
                disabledBackgroundColor: green.withValues(alpha: 0.55),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined, size: 20),
              label: Text(
                _saving ? 'Saving...' : 'Save Jamaat Timings',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

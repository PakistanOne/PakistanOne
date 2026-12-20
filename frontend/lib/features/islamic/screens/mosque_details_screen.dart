import 'manage_jamaat_timings_screen.dart';
import 'dart:convert';
import 'package:pakistanone/features/islamic/services/jamaat_reminder_service.dart';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pakistanone/core/utils/secure_storage_util.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pakistanone/features/islamic/screens/mosque_manager_registration_screen.dart';
import 'package:pakistanone/features/islamic/screens/jamaat_history_screen.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class MosqueDetailsScreen extends StatefulWidget {
  const MosqueDetailsScreen({
    super.key,
    required this.mosqueId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.apiGatewayUrl,
    this.distance,
  });

  final String mosqueId, name, address, apiGatewayUrl;
  final double latitude, longitude;
  final String? distance;

  @override
  State<MosqueDetailsScreen> createState() => _MosqueDetailsScreenState();
}

class _MosqueDetailsScreenState extends State<MosqueDetailsScreen> {
  static const green = Color(0xFF006B3C);
  static const dark = Color(0xFF17352A);
  static const pale = Color(0xFFEAF7F0);
  final _client = http.Client();
  Map<String, dynamic> _timings = {};
  Map<String, dynamic>? _source;
  String? _timingError, _subscriptionError, _managerError;
  bool _loading = true, _subscriptionLoading = true;
  bool _enabled = false, _saving = false;
  Map<String, dynamic>? _registration;
  bool _managerLoading = true;
  int _managerRequest = 0;
  bool _remindersReady = false;
  bool _automatic = true;
  String _date = '';
  int _timingRequest = 0;

  @override
  void initState() {
    super.initState();
    _loadTimings();
    _loadSubscription();
    _loadManagerRegistration();
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  Uri _uri(String suffix) => Uri.parse(
    '${widget.apiGatewayUrl}/api/islamic/mosques/'
    '${Uri.encodeComponent(widget.mosqueId)}/$suffix',
  );

  Future<Map<String, String>> _authHeaders() async {
    final token = await SecureStorageUtil.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Please sign in to use this feature.');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Map<String, dynamic> _decode(http.Response response) {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'The service returned an unexpected response. Try again.',
      );
    }
    if (body is! Map<String, dynamic>) {
      throw Exception('The service returned an unexpected response.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        response.statusCode == 401
            ? 'Please sign in again to use this feature.'
            : body['message']?.toString() ?? 'Request failed. Try again.',
      );
    }
    return body;
  }

  String _message(Object error) =>
      error.toString().replaceFirst('Exception: ', '');

  Future<void> _loadTimings() async {
    if (!mounted) return;
    final request = ++_timingRequest;
    setState(() {
      _loading = true;
      _timingError = null;
      _timings = {};
      _source = null;
    });
    // This module serves Pakistan mosques; request the Pakistan calendar date.
    final now = DateTime.now().toUtc().add(const Duration(hours: 5));
    _date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    try {
      final response = await _client
          .get(
            _uri(
              'jamaat-timings/display',
            ).replace(queryParameters: {'date': _date}),
          )
          .timeout(const Duration(seconds: 15));
      if (!mounted || request != _timingRequest) return;
      if (response.statusCode == 404) {
        setState(
          () => _timingError =
              'No Jamaat timings have been entered for today. You can still view earlier schedules in Timing History.',
        );
      } else {
        final body = _decode(response);
        if (body['data'] is! Map<String, dynamic>) {
          throw Exception('Jamaat timings were not returned correctly.');
        }
        setState(() {
          _timings = body['data'] as Map<String, dynamic>;
          _source = body['trustedManager'] is Map<String, dynamic>
              ? body['trustedManager'] as Map<String, dynamic>
              : null;
        });
      }
    } catch (error) {
      if (mounted && request == _timingRequest) {
        setState(() => _timingError = _message(error));
      }
    } finally {
      if (mounted && request == _timingRequest) {
        setState(() => _loading = false);
      }
    }
  }

  void _readSubscription(Map<String, dynamic> body) {
    final data = body['data'];
    if (data is! Map<String, dynamic> || data['isEnabled'] is! bool) {
      throw Exception('Reminder preferences were not returned correctly.');
    }
    _enabled = data['isEnabled'] == true;
  }

  Future<void> _loadSubscription() async {
    setState(() {
      _subscriptionLoading = true;
      _subscriptionError = null;
    });
    try {
      final headers = await _authHeaders();
      final response = await _client
          .get(_uri('silent-reminder'), headers: headers)
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      _readSubscription(_decode(response));
      if (_enabled) {
        _remindersReady = await JamaatReminderService.ready(widget.mosqueId);
        _automatic = await JamaatReminderService.automatic(widget.mosqueId);
      } else {
        await JamaatReminderService.disable(widget.mosqueId);
        _remindersReady = false;
      }
    } catch (error) {
      if (mounted) _subscriptionError = _message(error);
    } finally {
      if (mounted) setState(() => _subscriptionLoading = false);
    }
  }

  Future<void> _chooseSilentMode(bool automatic) async {
    if (_saving || _subscriptionLoading || _automatic == automatic) return;
    if (!_enabled || !_remindersReady) {
      setState(() => _automatic = automatic);
      return;
    }
    setState(() => _saving = true);
    try {
      await JamaatReminderService.setAutomatic(widget.mosqueId, automatic);
      if (!mounted) return;
      setState(() => _automatic = automatic);
      _showMessage(
        automatic
            ? 'Automatic silent mode enabled for this mosque.'
            : 'Manual mode enabled. Tap the notification to turn on silent.',
      );
    } catch (error) {
      if (mounted) _showMessage(_message(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _toggleSubscription({bool disable = false}) async {
    if (_saving) return;
    setState(() => _saving = true);
    final turnOff = disable || (_enabled && _remindersReady);
    try {
      final headers = await _authHeaders();
      final uri = _uri('silent-reminder');
      if (turnOff) {
        // Cancel this phone's alarms even if the network is unavailable.
        await JamaatReminderService.disable(widget.mosqueId);
        if (mounted) setState(() => _remindersReady = false);
        final response = await _client
            .delete(uri, headers: headers)
            .timeout(const Duration(seconds: 15));
        if (!mounted) return;
        _readSubscription(_decode(response));
      } else {
        if (!JamaatReminderService.supported) {
          throw Exception('Phone silent reminders are available on Android.');
        }
        if (!mounted) return;
        final proceed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const AppText('Enable Jamaat reminders'),
            content: AppText(
              _automatic
                  ? 'Allow notifications, Do Not Disturb access, and Alarms & reminders. Your phone will automatically become silent 5 minutes before Jamaat and return to its previous sound setting 10 minutes later. You can restore sound early from the notification.'
                  : 'Allow notifications, Do Not Disturb access, and Alarms & reminders. You will get a reminder 5 minutes before Jamaat. Tap Turn on silent in the notification; your previous sound setting returns 10 minutes later.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const AppText('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const AppText('Continue'),
              ),
            ],
          ),
        );
        if (proceed != true) return;
        await JamaatReminderService.permissions();
        final response = await _client
            .put(
              uri,
              headers: headers,
              body: jsonEncode({
                'notifyBeforeMinutes': 5,
                'restoreAfterMinutes': 10,
              }),
            )
            .timeout(const Duration(seconds: 15));
        if (!mounted) return;
        _readSubscription(_decode(response));
        await JamaatReminderService.enable(
          widget.mosqueId,
          widget.name,
          widget.apiGatewayUrl,
          automatic: _automatic,
        );
        if (!mounted) return;
        _remindersReady = await JamaatReminderService.ready(widget.mosqueId);
      }
      if (!mounted) return;
      _subscriptionError = null;
      _showMessage(
        turnOff
            ? 'Jamaat notifications disabled.'
            : _automatic
            ? 'Your phone will now become silent automatically before this mosqueâ€™s Jamaat.'
            : 'You will now receive Jamaat notifications for this mosque.',
      );
    } catch (error) {
      if (mounted) _showMessage(_message(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? get _activeManagerId {
    final registration = _registration;
    if (registration == null ||
        registration['isActive'] != true ||
        registration['status'] != 'approved') {
      return null;
    }
    return registration['_id'] as String?;
  }

  Future<void> _loadManagerRegistration() async {
    final request = ++_managerRequest;
    setState(() {
      _managerLoading = true;
      _managerError = null;
    });
    try {
      final token = await SecureStorageUtil.getToken();
      Map<String, dynamic>? registration;
      if (token != null && token.trim().isNotEmpty) {
        final response = await _client
            .get(
              _uri('managers/me'),
              headers: {'Authorization': 'Bearer $token'},
            )
            .timeout(const Duration(seconds: 15));
        final body = _decode(response);
        if (response.statusCode != 200 || body['success'] != true) {
          throw Exception(body['message'] ?? 'Could not check manager access.');
        }
        registration = body['data'] as Map<String, dynamic>?;
      }
      if (mounted && request == _managerRequest) {
        setState(() => _registration = registration);
      }
    } catch (error) {
      if (mounted && request == _managerRequest) {
        setState(() => _managerError = 'Could not check manager access.');
      }
    } finally {
      if (mounted && request == _managerRequest) {
        setState(() => _managerLoading = false);
      }
    }
  }

  Future<void> _openManagerRegistration() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MosqueManagerRegistrationScreen(
          mosqueId: widget.mosqueId,
          mosqueName: widget.name,
          apiGatewayUrl: widget.apiGatewayUrl,
        ),
      ),
    );
    if (mounted) await _loadManagerRegistration();
  }

  Future<void> _openManagerSchedule(String managerId) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => ManageJamaatTimingsScreen(
          mosqueId: widget.mosqueId,
          mosqueName: widget.name,
          managerId: managerId,
          apiGatewayUrl: widget.apiGatewayUrl,
        ),
      ),
    );
    if (!mounted) return;
    await Future.wait([_loadTimings(), _loadManagerRegistration()]);
    if (mounted && _enabled && _remindersReady) {
      await JamaatReminderService.refresh();
    }
  }

  Widget _managerControls() {
    final managerId = _activeManagerId;
    if (_managerLoading) {
      return _card([const LinearProgressIndicator()]);
    }
    if (_managerError != null) {
      return _card([
        _text(_managerError!),
        TextButton(
          onPressed: _loadManagerRegistration,
          child: const AppText('Retry'),
        ),
      ]);
    }
    return _card([
      if (managerId != null) ...[
        _text('Manager tools', title: true),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _openManagerSchedule(managerId),
            icon: const Icon(Icons.schedule),
            label: const AppText('Manage Jamaat Timings'),
          ),
        ),
      ] else ...[
        _text('Manage this mosque', title: true),
        _text('Register to add and edit your Jamaat timings for this mosque.'),
        FilledButton.icon(
          onPressed: _openManagerRegistration,
          icon: const Icon(Icons.admin_panel_settings_outlined),
          label: const AppText('Register as a Manager'),
        ),
      ],
    ]);
  }

  Future<void> _directions() async {
    try {
      final opened = await launchUrl(
        Uri.https('www.google.com', '/maps/dir/', {
          'api': '1',
          'destination': '${widget.latitude},${widget.longitude}',
          'travelmode': 'walking',
        }),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) _showMessage('Google Maps could not be opened.');
    } catch (_) {
      if (mounted) _showMessage('Google Maps could not be opened.');
    }
  }

  void _showMessage(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: AppText(message)));

  String _time(dynamic value) {
    if (value is! String) return 'Unavailable';
    final match = RegExp(
      r'^([01]\d|2[0-3]):([0-5]\d)$',
    ).firstMatch(value.trim());
    if (match == null) return 'Unavailable';
    final hour = int.parse(match[1]!);
    return '${hour % 12 == 0 ? 12 : hour % 12}:${match[2]} ${hour >= 12 ? 'PM' : 'AM'}';
  }

  Widget _text(String text, {bool title = false}) => AppText(
    text,
    style: TextStyle(
      color: dark,
      fontSize: title ? 14 : 12,
      height: 1.5,
      fontWeight: title ? FontWeight.w700 : FontWeight.w400,
    ),
  );

  Widget _card(List<Widget> children, {bool tinted = false}) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: tinted ? pale : Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFDDE9E2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7FAF8),
    appBar: AppBar(
      backgroundColor: green,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      toolbarHeight: 58,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
      ),
      title: const AppText(
        'Mosque Details',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ),
    body: SafeArea(
      child: RefreshIndicator(
        color: green,
        onRefresh: () async {
          await Future.wait([
            _loadTimings(),
            if (!_saving) _loadSubscription(),
            _loadManagerRegistration(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.all(12),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _card([
              _text(widget.name, title: true),
              const SizedBox(height: 5),
              _text(
                widget.address.isEmpty ? 'Address unavailable' : widget.address,
              ),
              if (widget.distance != null) _text(widget.distance!),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _directions,
                icon: const Icon(Icons.directions_rounded, size: 18),
                label: const AppText('Directions'),
                style: OutlinedButton.styleFrom(foregroundColor: green),
              ),
            ]),
            _card([
              _text('Jamaat Timings', title: true),
              _text('$_date Â· Pakistan time'),
              TextButton.icon(
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => JamaatHistoryScreen(
                      mosqueName: widget.name,
                      endpoint: _uri('jamaat-timings/history'),
                    ),
                  ),
                ),
                icon: const Icon(Icons.history_rounded, size: 18),
                label: const AppText('View timing history'),
                style: TextButton.styleFrom(foregroundColor: green),
              ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: LinearProgressIndicator(
                    color: green,
                    backgroundColor: pale,
                  ),
                ),
              if (_timingError != null) ...[
                _text(_timingError!),
                TextButton(
                  onPressed: _loading ? null : _loadTimings,
                  child: const AppText('Try Again'),
                ),
              ],
              for (final prayer in const {
                'fajr': 'Fajr',
                'dhuhr': 'Dhuhr',
                'asr': 'Asr',
                'maghrib': 'Maghrib',
                'isha': 'Isha',
              }.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      Expanded(child: _text(prayer.value)),
                      _text(
                        _loading ? 'Loadingâ€¦' : _time(_timings[prayer.key]),
                        title: true,
                      ),
                    ],
                  ),
                ),
            ]),
            if (_source != null)
              _card([
                _text('Trusted timing source', title: true),
                _text(_source!['name']?.toString() ?? 'Highest-rated manager'),
                if (_source!['averageRating'] is num &&
                    _source!['ratingCount'] is num)
                  _text(
                    '${(_source!['averageRating'] as num).toStringAsFixed(1)} / 5 Â· ${_source!['ratingCount']} ratings',
                  ),
              ], tinted: true),
            _card([
              _text('Mosque managers', title: true),
              OutlinedButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MosqueManagerDirectory(
                        apiGatewayUrl: widget.apiGatewayUrl,
                        mosqueId: widget.mosqueId,
                        mosqueName: widget.name,
                      ),
                    ),
                  );
                  if (mounted) {
                    await Future.wait([
                      _loadTimings(),
                      _loadManagerRegistration(),
                    ]);
                  }
                },
                icon: const Icon(Icons.people_outline),
                label: const AppText('View managers and ratings'),
              ),
            ], tinted: true),
            _managerControls(),
            _card([
              _text('Prayer Silent Mode', title: true),
              _text(
                'Choose how your phone becomes silent for this mosqueâ€™s Jamaat.',
              ),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const AppText('Automatic'),
                    selected: _automatic,
                    onSelected: _saving || _subscriptionLoading
                        ? null
                        : (_) => _chooseSilentMode(true),
                  ),
                  ChoiceChip(
                    label: const AppText('Manual'),
                    selected: !_automatic,
                    onSelected: _saving || _subscriptionLoading
                        ? null
                        : (_) => _chooseSilentMode(false),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _text(
                _automatic
                    ? 'Your phone becomes silent automatically 5 minutes before Jamaat. Its previous sound setting returns 10 minutes later (5 minutes after Jamaat starts). The notification lets you restore sound early.'
                    : 'Get a reminder 5 minutes before Jamaat. Tap Turn on silent without opening the app. Your previous sound setting returns 10 minutes after you tap.',
              ),

              if (_subscriptionLoading)
                const LinearProgressIndicator(color: green),
              if (_subscriptionError != null) ...[
                _text(_subscriptionError!),
                TextButton(
                  onPressed: _loadSubscription,
                  child: const AppText('Retry Preferences'),
                ),
              ] else if (!_subscriptionLoading) ...[
                _text(
                  _enabled && _remindersReady
                      ? (_automatic
                            ? 'Enabled â€” your phone will become silent automatically.'
                            : 'Enabled â€” tap your Jamaat notification to turn on silent.')
                      : _enabled
                      ? 'Preference saved â€” enable notifications on this phone.'
                      : 'Jamaat notifications disabled.',
                ),
                ElevatedButton(
                  onPressed: _saving ? null : () => _toggleSubscription(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  child: AppText(
                    _saving
                        ? 'Savingâ€¦'
                        : _enabled && _remindersReady
                        ? 'Disable Prayer Silent Mode'
                        : _enabled
                        ? 'Enable on This Phone'
                        : 'Enable Prayer Silent Mode',
                  ),
                ),
                if (_enabled && !_remindersReady)
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => _toggleSubscription(disable: true),
                    child: const AppText('Disable Preference'),
                  ),
              ],
            ], tinted: true),
          ],
        ),
      ),
    ),
  );
}

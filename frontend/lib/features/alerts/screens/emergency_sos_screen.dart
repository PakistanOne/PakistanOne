import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/services/safety_api.dart';
import 'package:pakistanone/features/alerts/widgets/emergency_directory.dart';

class EmergencySosScreen extends StatefulWidget {
  const EmergencySosScreen({super.key, this.sessionId, this.recipient = false});

  final String? sessionId;
  final bool recipient;

  @override
  State<EmergencySosScreen> createState() => _EmergencySosScreenState();
}

class _EmergencySosScreenState extends State<EmergencySosScreen> {
  static const _api = SafetyApi();
  late Future<SafetyData> _network = _api.data('/safety-network');
  SafetyData? _session;
  String? _sessionId, _startKey, _error, _locationError;
  Timer? _countdown, _poll;
  int? _remaining;
  bool _share = false,
      _busy = false,
      _refreshing = false,
      _readingLocation = false;
  int _sequence = 0;
  bool get _active => _session?['status'] == 'active';
  String get _path => '/sos/$_sessionId';

  @override
  void initState() {
    super.initState();
    _sessionId = widget.sessionId;
    _refresh(checkActive: _sessionId == null);
    _poll = Timer.periodic(const Duration(seconds: 15), (_) async {
      if (!mounted ||
          !ModalRoute.of(context)!.isCurrent ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
          _sessionId == null ||
          !_active) {
        return;
      }
      await _refresh();
      if (mounted && !widget.recipient && _error == null) {
        await _updateLocation();
      }
    });
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _refresh({bool checkActive = false}) async {
    if (_refreshing || _busy) return;
    setState(() {
      _refreshing = true;
      _error = null;
    });
    try {
      final current = checkActive
          ? safetyRows(
              (await _api.get('/sos/history', {
                'status': 'active',
                'limit': '1',
              }))['data'],
            ).firstOrNull
          : null;
      final id = _sessionId ?? current?['id'] as String?;
      final record = id == null ? null : await _api.data('/sos/$id');
      if (!mounted) return;
      setState(() {
        _sessionId = id;
        _session = record;
        _sequence = max(_sequence, record?['locationSequence'] as int? ?? 0);
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = 'Could not verify SOS status. ${alertsError(error)}';
          if (widget.recipient) _session = null;
        });
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  void _cancelCountdown() {
    _countdown?.cancel();
    setState(() => _remaining = null);
  }

  void _beginCountdown() {
    if (_remaining != null || _busy || _refreshing || _sessionId != null) {
      return;
    }
    setState(() => _remaining = 3);
    _countdown = Timer.periodic(const Duration(seconds: 1), (_) {
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
          !ModalRoute.of(context)!.isCurrent) {
        _cancelCountdown();
      } else if (_remaining == 1) {
        _cancelCountdown();
        _start();
      } else {
        setState(() => _remaining = _remaining! - 1);
      }
    });
  }

  Future<void> _confirmStart() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start Emergency SOS?'),
        content: const Text(
          'A private session will open for eligible trusted contacts. You can cancel during the countdown.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Start countdown'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) _beginCountdown();
  }

  Future<void> _start() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final random = Random.secure();
    _startKey ??= List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    try {
      final record = await _api.write('/sos', 'POST', {
        'shareLocation': _share,
      }, key: _startKey);
      if (!mounted) return;
      setState(() {
        _session = record;
        _sessionId = record['id'] as String;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'SOS could not be confirmed. Check your connection, retry, or use the call options below.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (mounted && _active && _share) await _updateLocation(ask: true);
  }

  Future<void> _updateLocation({bool ask = false}) async {
    if (!_active ||
        _session?['sharingLocation'] != true ||
        _readingLocation ||
        _busy) {
      return;
    }
    if (!ask && _locationError != null) return;
    setState(() {
      _readingLocation = true;
      _locationError = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const AlertsApiException(
          'Location services are off. SOS can continue without a new location.',
        );
      }
      var permission = await Geolocator.checkPermission();
      if (ask && permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        throw const AlertsApiException(
          'Location permission is unavailable. SOS is still active.',
        );
      }
      final point = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 8),
        ),
      );
      if (!mounted ||
          !_active ||
          _busy ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      final record = await _api.write('$_path/location', 'PATCH', {
        'latitude': point.latitude,
        'longitude': point.longitude,
        'accuracyMeters': point.accuracy,
        'sequence': ++_sequence,
      });
      if (mounted && _active && !_busy) setState(() => _session = record);
    } catch (error) {
      if (mounted) {
        setState(
          () => _locationError = error is AlertsApiException
              ? error.message
              : 'Location could not be updated. You can retry or call a contact.',
        );
      }
    } finally {
      if (mounted) setState(() => _readingLocation = false);
    }
  }

  Future<void> _end(String status) async {
    if (_busy || _refreshing) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final record = await _api.write('$_path/status', 'PATCH', {
        'status': status,
      });
      if (mounted) setState(() => _session = record);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'Ending SOS could not be confirmed. Refresh the status or try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _contacts() async {
    await Navigator.pushNamed(context, RouteNames.emergencyContacts);
    if (mounted) setState(() => _network = _api.data('/safety-network'));
  }

  Widget _status() {
    final session = _session!;
    final status = session['status'] as String;
    final location = session['location'] as SafetyData?;
    final deadline = DateTime.tryParse(session['expiresAt'] as String? ?? '');
    final active = _active && deadline?.isAfter(DateTime.now()) == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: ListTile(
            leading: Icon(
              active ? Icons.sos : Icons.history,
              color: active ? AppColors.error : null,
            ),
            title: Text(
              _error != null
                  ? 'Last confirmed status: $status'
                  : active
                  ? 'SOS is active'
                  : 'SOS ${_active ? 'expired' : status}',
            ),
            subtitle: widget.recipient
                ? Text('Sender account: ${session['senderAccountId'] ?? ''}')
                : null,
          ),
        ),
        if (active && _error == null && session['sharingLocation'] == true)
          Card(
            child: ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: const Text('Private location sharing'),
              subtitle: Text(
                location == null
                    ? (_locationError ?? 'Waiting for a location update.')
                    : '${location['latitude']}, ${location['longitude']}\nLast update: ${location['updatedAt'] ?? ''}',
              ),
              trailing: widget.recipient
                  ? null
                  : TextButton(
                      onPressed: _readingLocation
                          ? null
                          : () => _updateLocation(ask: true),
                      child: const Text('Update'),
                    ),
            ),
          ),
        if (!widget.recipient) ...[
          if (_locationError != null) Text(_locationError!),
          const ListTile(
            title: Text('Trusted contacts'),
            subtitle: Text(
              'In-app eligibility does not confirm that a contact saw your SOS.',
            ),
          ),
          for (final contact in safetyRows(session['recipients']))
            ListTile(
              title: Text(contact['name'] as String),
              subtitle: Text(
                contact['deliveryStatus'] == 'in-app-eligible-at-start'
                    ? 'Eligible for in-app inbox at start'
                    : 'Call or SMS manually',
              ),
              trailing: ContactActions(contact['phone'] as String),
            ),
          if (active) ...[
            FilledButton(
              onPressed: _busy || _refreshing ? null : () => _end('completed'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              child: const Text('Stop SOS'),
            ),
            OutlinedButton(
              onPressed: _busy || _refreshing ? null : () => _end('cancelled'),
              child: const Text('Cancel SOS'),
            ),
          ],
        ],
      ],
    );
  }

  Widget _setup() => FutureBuilder<SafetyData>(
    future: _network,
    builder: (context, snapshot) {
      final contacts = safetyRows(snapshot.data?['contacts']);
      final canStart =
          contacts.length >= 2 && !_busy && !_refreshing && _remaining == null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ListTile(
            title: Text('Get help fast'),
            subtitle: Text(
              'Open an SOS session with your Safety Network. Use the dialer to contact emergency services.',
            ),
          ),
          if (snapshot.hasError) Text(alertsError(snapshot.error)),
          SwitchListTile(
            value: _share,
            onChanged: _busy || _remaining != null || _startKey != null
                ? null
                : (value) => setState(() => _share = value),
            title: const Text('Share my location'),
            subtitle: const Text(
              'Shares updates with approved recipients while this screen is open.',
            ),
          ),
          if (_remaining case final seconds?) ...[
            Semantics(
              liveRegion: true,
              child: Center(
                child: Text(
                  'Starting SOS in $seconds',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            OutlinedButton(
              onPressed: _cancelCountdown,
              child: const Text('Cancel countdown'),
            ),
          ] else ...[
            Semantics(
              button: true,
              label: 'Start SOS',
              onTap: canStart ? _confirmStart : null,
              child: ExcludeSemantics(
                child: GestureDetector(
                  onLongPress: canStart ? _beginCountdown : null,
                  child: Center(
                    child: CircleAvatar(
                      radius: 58,
                      backgroundColor: canStart ? AppColors.error : Colors.grey,
                      child: const Text(
                        'SOS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Center(child: Text('Press and hold SOS')),
            TextButton(
              onPressed: canStart ? _confirmStart : null,
              child: Text(
                _startKey == null
                    ? 'Start with confirmation'
                    : 'Retry SOS with confirmation',
              ),
            ),
          ],
          if (contacts.length < 2)
            const ListTile(
              title: Text('Add at least two trusted contacts to start SOS.'),
            ),
          for (final contact in contacts)
            ListTile(
              title: Text(contact['name'] as String),
              subtitle: Text(
                contact['linkStatus'] == 'linked'
                    ? 'Accepted app contact'
                    : 'Call or SMS manually',
              ),
              trailing: ContactActions(contact['phone'] as String),
            ),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _remaining == null && !_busy,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && _remaining != null) _cancelCountdown();
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(_active ? 'Active SOS' : 'Emergency SOS'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh SOS',
            icon: const Icon(Icons.refresh),
            onPressed: _busy || _refreshing || _remaining != null
                ? null
                : () => _refresh(checkActive: _sessionId == null),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_busy || _refreshing) const LinearProgressIndicator(),
          if (_error != null)
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(_error!),
            ),
          if (_session != null) _status() else if (_sessionId == null) _setup(),
          TextButton.icon(
            onPressed: _remaining == null ? _contacts : null,
            icon: const Icon(Icons.contacts_outlined),
            label: const Text('Emergency Contacts'),
          ),
          if (!widget.recipient)
            TextButton.icon(
              onPressed: _remaining == null
                  ? () => Navigator.pushNamed(context, RouteNames.sosHistory)
                  : null,
              icon: const Icon(Icons.history),
              label: const Text('SOS History and Inbox'),
            ),
          const SizedBox(height: 12),
          const EmergencyDirectory(),
        ],
      ),
    ),
  );
}

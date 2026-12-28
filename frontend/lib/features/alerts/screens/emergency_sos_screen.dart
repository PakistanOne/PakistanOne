import 'package:pakistanone/shared/widgets/app_text.dart';
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/services/safety_api.dart';
import 'package:pakistanone/features/alerts/widgets/emergency_directory.dart';

class EmergencySosScreen extends StatefulWidget {
  const EmergencySosScreen({
    super.key,
    this.sessionId,
    this.recipient = false,
    this.api = const SafetyApi(),
  });

  final String? sessionId;
  final bool recipient;
  final SafetyApi api;

  @override
  State<EmergencySosScreen> createState() => _EmergencySosScreenState();
}

class _EmergencySosScreenState extends State<EmergencySosScreen> {
  SafetyApi get _api => widget.api;
  static const _sms = MethodChannel('pakistanone/sos_sms');
  static const _green = Color(0xFF006B3C);
  static const _mint = Color(0xFFEAF7F0);
  static const _red = Color(0xFFBE2028);
  late Future<SafetyData> _network = _api.data('/safety-network');
  SafetyData? _session;
  String? _sessionId, _startKey, _error, _locationError;
  Timer? _countdown, _poll, _smsPoll;
  int? _remaining;
  bool _share = false,
      _busy = false,
      _refreshing = false,
      _statusChecked = false,
      _readingLocation = false;
  int _sequence = 0;
  bool _sendingSms = false;
  Map<String, String> _smsStates = {};
  Position? _position;
  bool get _active => _session?['status'] == 'active';
  String get _path => '/sos/$_sessionId';

  @override
  void initState() {
    super.initState();
    _sessionId = widget.sessionId;
    _refresh(checkActive: _sessionId == null);
    _smsPoll = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted ||
          !ModalRoute.of(context)!.isCurrent ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      if (_active) setState(() {});
      if (!widget.recipient && _smsStates.containsValue('sending')) {
        unawaited(_refreshSms());
      }
    });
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
    _smsPoll?.cancel();
    super.dispose();
  }

  Future<void> _refresh({bool checkActive = false}) async {
    if (_refreshing || _busy) return;
    setState(() {
      _refreshing = true;
      _statusChecked = false;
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
        _statusChecked = true;
        _sequence = max(_sequence, record?['locationSequence'] as int? ?? 0);
      });
      if (!widget.recipient && !_sendingSms && record != null) {
        unawaited(_refreshSms());
      }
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
    if (_remaining != null || _busy || !_statusChecked || _refreshing ||
        _readingLocation || _sessionId != null) {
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
        title: const AppText('Start Emergency SOS?'),
        content: const AppText(
          'PakistanOne will send an emergency text to your trusted contacts using this phone. You can cancel during the countdown.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('Back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('Start countdown'),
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
    SafetyData? started;
    try {
      final record = await _api.write('/sos', 'POST', {
        'shareLocation': _share,
      }, key: _startKey);
      if (!mounted) return;
      started = record;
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
    if (!mounted || started == null || !_active) return;
    setState(() => _sendingSms = true);
    try {
      if (_share && _freshPosition == null) await _previewLocation();
      if (mounted && _active) await _sendEmergencySms(started);
    } finally {
      if (mounted) setState(() => _sendingSms = false);
    }
    if (mounted && _active && _share && _freshPosition != null) {
      unawaited(_updateLocation(position: _freshPosition));
    }
  }

  String _smsKey(SafetyData contact) => '$_sessionId:${contact['id']}';

  Uri _mapsLink(num latitude, num longitude) => Uri.https(
    'www.google.com',
    '/maps/search/',
    {'api': '1', 'query': '$latitude,$longitude'},
  );

  Position? get _freshPosition {
    final point = _position;
    return point != null &&
            DateTime.now().difference(point.timestamp).abs() <=
                const Duration(minutes: 2)
        ? point
        : null;
  }

  String get _helpMessage {
    final point = _freshPosition;
    final location =
        (_session?['sharingLocation'] ?? _share) == true && point != null
        ? ' Location when sent: ${_mapsLink(double.parse(point.latitude.toStringAsFixed(5)), double.parse(point.longitude.toStringAsFixed(5)))}'
        : '';
    return 'PakistanOne SOS: I need help. Please call me as soon as you can.$location';
  }

  Future<void> _sendEmergencySms(SafetyData record) async {
    final recipients = safetyRows(record['recipients']);
    var allowed = false;
    try {
      allowed = await _sms.invokeMethod<bool>('permission') == true;
    } catch (_) {
      // The system text composer remains available when direct SMS is unsupported.
    }
    if (!mounted || !_active) return;
    final body = _helpMessage;
    final statuses = await Future.wait(
      recipients.map((contact) async {
        final key = _smsKey(contact);
        try {
          final state = await _sms.invokeMethod<String>(
            allowed ? 'send' : 'status',
            {'key': key, 'phone': contact['phone'], 'body': body},
          );
          return MapEntry(
            key,
            state == null || state == 'unsent' ? 'unavailable' : state,
          );
        } catch (_) {
          return MapEntry(key, 'unavailable');
        }
      }),
    );
    if (mounted) setState(() => _smsStates = Map.fromEntries(statuses));
  }

  Future<void> _refreshSms() async {
    final session = _sessionId;
    final recipients = safetyRows(_session?['recipients']);
    try {
      final statuses = await Future.wait(
        recipients.map((contact) async {
          final key = _smsKey(contact);
          final next = await _sms.invokeMethod<String>('status', {'key': key});
          return MapEntry(
            key,
            next == 'unsent' ? (_smsStates[key] ?? 'unsent') : next ?? 'unsent',
          );
        }),
      );
      if (mounted && _sessionId == session) {
        setState(() => _smsStates = Map.fromEntries(statuses));
      }
    } catch (_) {
      // Native SMS is optional on other platforms.
    }
  }

  Future<void> _compose(
    String phone, {
    required bool emergency,
  }) => openSafetyLink(
    context,
    Uri.parse(
      'sms:$phone?body=${Uri.encodeComponent(emergency ? _helpMessage : 'Hi, just checking in. Please message or call me when you can.')}',
    ),
  );

  Future<Position> _readPosition({required bool ask}) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AlertsApiException('Location services are off.');
    }
    var permission = await Geolocator.checkPermission();
    if (ask && permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw const AlertsApiException('Location permission is unavailable.');
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(timeLimit: Duration(seconds: 8)),
    );
  }

  Future<void> _previewLocation() async {
    if (_readingLocation) return;
    setState(() {
      _readingLocation = true;
      _locationError = null;
    });
    try {
      final location = await _readPosition(ask: true);
      if (mounted) setState(() => _position = location);
    } catch (error) {
      if (mounted) setState(() => _locationError = alertsError(error));
    } finally {
      if (mounted) setState(() => _readingLocation = false);
    }
  }

  Future<void> _updateLocation({bool ask = false, Position? position}) async {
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
      final point = position ?? await _readPosition(ask: ask);
      if (!mounted ||
          !_active ||
          _busy ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      setState(() => _position = point);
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
    if (mounted) {
      setState(() {
        _network = _api.data('/safety-network');
      });
    }
  }

  void _retrySetup() {
    setState(() {
      _network = _api.data('/safety-network');
    });
    unawaited(_refresh(checkActive: true));
  }

  ColorScheme get _colors => Theme.of(context).colorScheme;
  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _accent => _dark ? const Color(0xFFBDE8D1) : _green;

  Widget _panel(
    Widget child, {
    Color? tint,
    EdgeInsets padding = const EdgeInsets.all(14),
  }) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: tint ?? _colors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _accent.withValues(alpha: .15)),
    ),
    child: child,
  );

  Widget _banner(String title, String subtitle) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/dashboard/pakistan_civic.png',
            fit: BoxFit.cover,
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF003D28),
                  _green.withValues(alpha: .30),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.health_and_safety_outlined,
                color: Color(0xFFBDE8D1),
              ),
              const SizedBox(height: 9),
              AppText(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              AppText(
                subtitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _badge(IconData icon, {Color color = _green}) => Container(
    padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(
      color: _mint,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, color: color, size: 19),
  );

  Widget _heading(String text) => AppText(
    text,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
  );

  Widget _locationCard({
    required String title,
    required double? latitude,
    required double? longitude,
    required num? accuracy,
    VoidCallback? update,
    String? action,
    required String empty,
  }) => _panel(
    Row(
      children: [
        _badge(Icons.location_on_rounded),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              AppText(
                latitude == null || longitude == null
                    ? empty
                    : '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}'
                          '${accuracy == null ? '' : '\nAccuracy: about ${accuracy.round()} m'}',
                style: TextStyle(color: _colors.onSurfaceVariant, fontSize: 12),
              ),
            ],
          ),
        ),
        if (action != null) TextButton(onPressed: update, child: AppText(action)),
      ],
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  );

  Widget _contactAvatar(String name) => CircleAvatar(
    radius: 17,
    backgroundColor: _mint,
    foregroundColor: _green,
    child: AppText(name.isEmpty ? '?' : name.characters.first.toUpperCase()),
  );

  Future<void> _chooseContact(
    List<SafetyData> contacts, {
    required bool call,
  }) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: AppText(call ? 'Call trusted contact' : 'Send a check-in'),
            ),
            for (final contact in contacts)
              ListTile(
                leading: _contactAvatar(contact['name'] as String),
                title: AppText(contact['name'] as String),
                subtitle: AppText(contact['phone'] as String),
                onTap: () => Navigator.pop(context, contact['phone'] as String),
              ),
          ],
        ),
      ),
    );
    if (!mounted || selected == null) return;
    if (call) {
      await openSafetyLink(context, Uri(scheme: 'tel', path: selected));
    } else {
      await _compose(selected, emergency: false);
    }
  }

  Widget _callOptions(List<SafetyData> contacts) => _panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading('Emergency calls'),
        const SizedBox(height: 6),
        Wrap(
          spacing: 7,
          runSpacing: 4,
          children: [
            for (final service in emergencyDirectory.take(2))
              ActionChip(
                avatar: Icon(service.icon, size: 17, color: _accent),
                label: AppText(
                  service.number == '15' ? 'Police 15' : 'Rescue 1122',
                ),
                onPressed: () => openSafetyLink(
                  context,
                  Uri(scheme: 'tel', path: service.number),
                ),
              ),
            if (contacts.isNotEmpty)
              ActionChip(
                avatar: Icon(Icons.call_outlined, size: 17, color: _accent),
                label: const AppText('Call trusted contact'),
                onPressed: () => _chooseContact(contacts, call: true),
              ),
          ],
        ),
      ],
    ),
    tint: _dark ? null : _mint,
  );

  String _elapsed(DateTime? started) {
    final seconds = started == null
        ? 0
        : max(0, DateTime.now().difference(started).inSeconds);
    return [
      seconds ~/ 3600,
      seconds ~/ 60 % 60,
      seconds % 60,
    ].map((part) => part.toString().padLeft(2, '0')).join(':');
  }

  Future<void> _confirmEnd() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Stop SOS?'),
        content: const AppText(
          'This ends the session and stops live location updates. Texts already sent remain with your contacts.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('Keep active'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('Stop SOS'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) await _end('completed');
  }

  Widget _status() {
    final session = _session!;
    final status = session['status'] as String;
    final location = session['location'] as SafetyData?;
    final latitude = (location?['latitude'] as num?)?.toDouble();
    final longitude = (location?['longitude'] as num?)?.toDouble();
    final accuracy = location?['accuracyMeters'] as num?;
    final point = latitude != null && longitude != null
        ? maps.LatLng(latitude, longitude)
        : null;
    final deadline = DateTime.tryParse(session['expiresAt'] as String? ?? '');
    final started = DateTime.tryParse(
      session['startedAt'] as String? ?? '',
    )?.toLocal();
    final startedText = started == null
        ? ''
        : 'Started at ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(started))}';
    final active = _active && deadline?.isAfter(DateTime.now()) == true;
    final sharing =
        active && _error == null && session['sharingLocation'] == true;
    final contacts = safetyRows(session['recipients']);
    final sentCount = contacts
        .where((contact) => _smsStates[_smsKey(contact)] == 'sent')
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _banner(
          active
              ? (widget.recipient
                    ? 'A trusted contact needs help'
                    : 'Your SOS is active')
              : 'SOS session ended',
          active
              ? (widget.recipient
                    ? 'Check the latest shared location and contact the sender if you can.'
                    : 'Check text status below. You can call a trusted contact or emergency service at any time.')
              : 'You can review the session details below.',
        ),
        const SizedBox(height: 12),
        _panel(
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: _red,
                foregroundColor: Colors.white,
                child: Icon(Icons.sos_rounded),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _heading(
                      _error != null
                          ? 'Last confirmed: $status'
                          : active
                          ? 'SOS is active'
                          : 'SOS ${_active ? 'expired' : status}',
                    ),
                    if (startedText.isNotEmpty)
                      AppText(startedText, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              if (active)
                AppText(
                  _elapsed(started),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
            ],
          ),
          tint: _dark ? null : const Color(0xFFFFF0F0),
        ),
        if (active) ...[
          const SizedBox(height: 10),
          _locationCard(
            title: 'Live location',
            latitude: sharing ? latitude : null,
            longitude: sharing ? longitude : null,
            accuracy: sharing ? accuracy : null,
            empty: sharing
                ? (_locationError ?? 'Waiting for a location update.')
                : 'Location sharing is off or unavailable.',
            action: sharing && point != null
                ? 'View on map'
                : sharing && !widget.recipient
                ? 'Update'
                : null,
            update: sharing && point != null
                ? () => openSafetyLink(
                    context,
                    _mapsLink(point.latitude, point.longitude),
                  )
                : _readingLocation
                ? null
                : () => _updateLocation(ask: true),
          ),
          if (sharing && point != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 150,
                child: maps.GoogleMap(
                  key: ValueKey(point),
                  initialCameraPosition: maps.CameraPosition(
                    target: point,
                    zoom: 15,
                  ),
                  markers: {
                    maps.Marker(
                      markerId: const maps.MarkerId('sos'),
                      position: point,
                    ),
                  },
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                  scrollGesturesEnabled: false,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          _callOptions(contacts),
        ],
        if (!widget.recipient) ...[
          const SizedBox(height: 14),
          _heading('Trusted contacts · $sentCount SMS sent'),
          if (_sendingSms) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          _panel(
            Column(
              children: [
                for (final contact in contacts)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: _contactAvatar(contact['name'] as String),
                    title: AppText(
                      contact['name'] as String,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: AppText(
                      '${contact['phone']}\n${switch (_smsStates[_smsKey(contact)]) {
                        'sent' => 'SMS sent',
                        'sending' => 'Sending SMS…',
                        'failed' => 'SMS failed',
                        'unknown' => 'Send status unknown',
                        'unavailable' => 'Automatic SMS unavailable',
                        _ => 'SMS not sent from this phone',
                      }}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: IconButton(
                      tooltip: active ? 'Open emergency text' : 'Send check-in',
                      onPressed: _sendingSms
                          ? null
                          : () => _compose(
                              contact['phone'] as String,
                              emergency: active,
                            ),
                      icon: Icon(
                        _smsStates[_smsKey(contact)] == 'sent'
                            ? Icons.check_circle_outline
                            : Icons.sms_outlined,
                        color: _accent,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const AppText(
            'SMS sent means Android reported a successful send. Receipt by the contact is unconfirmed.',
            style: TextStyle(fontSize: 12),
          ),
          if (active) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _busy || _refreshing || _sendingSms
                  ? null
                  : _confirmEnd,
              style: FilledButton.styleFrom(
                backgroundColor: _red,
                minimumSize: const Size.fromHeight(52),
              ),
              icon: const Icon(Icons.stop_rounded),
              label: const AppText('Stop SOS'),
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
      final loadingContacts = snapshot.connectionState != ConnectionState.done;
      final canStart =
          !loadingContacts &&
          !snapshot.hasError &&
          contacts.length >= 2 &&
          _statusChecked &&
          !_busy &&
          !_refreshing &&
          !_readingLocation &&
          _remaining == null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _banner(
            'Need Immediate Assistance?',
            'Send a help text to your trusted contacts and include your location if you choose.',
          ),
          const SizedBox(height: 12),
          _panel(
            Column(
              children: [
                Semantics(
                  button: true,
                  label: 'Start SOS',
                  onTap: canStart ? _confirmStart : null,
                  child: ExcludeSemantics(
                    child: GestureDetector(
                      onTap: canStart ? _confirmStart : null,
                      onLongPress: canStart ? _beginCountdown : null,
                      child: CircleAvatar(
                        radius: 57,
                        backgroundColor: const Color(0xFFF8DADC),
                        child: CircleAvatar(
                          radius: 47,
                          foregroundColor: Colors.white,
                          backgroundColor: canStart || _remaining != null
                              ? _red
                              : _colors.outline,
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.emergency_rounded, size: 24),
                              AppText(
                                'SOS',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _heading(switch ((loadingContacts, snapshot.hasError, contacts.length)) {
                  (true, _, _) => 'Loading trusted contacts…',
                  (_, true, _) => 'Could not load saved contacts.',
                  (_, _, < 2) => 'Add at least two trusted contacts to start SOS.',
                  _ when _refreshing => 'Checking SOS status…',
                  _ when !_statusChecked => 'Could not verify SOS status.',
                  _ => 'Tap and hold to send SOS',
                }),
                const SizedBox(height: 4),
                AppText(
                  'Your phone sends a help text to each saved contact.',
                  style: TextStyle(
                    color: _colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (_remaining case final seconds?) ...[
                  const SizedBox(height: 10),
                  Semantics(
                    liveRegion: true,
                    child: _panel(
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.timer_outlined, color: _red),
                          const SizedBox(width: 6),
                          AppText(
                            'Sending SOS in $seconds seconds',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      tint: _dark ? null : const Color(0xFFFFF0F0),
                    ),
                  ),
                  TextButton(
                    onPressed: _cancelCountdown,
                    child: const AppText('Cancel'),
                  ),
                ] else if (!_busy && !loadingContacts &&
                    (snapshot.hasError || contacts.length >= 2 && !_statusChecked && !_refreshing))
                  TextButton(
                    onPressed: _retrySetup,
                    child: const AppText('Retry'),
                  )
                else if (!_busy && !loadingContacts && contacts.length < 2)
                  TextButton.icon(
                    onPressed: _contacts,
                    icon: const Icon(Icons.person_add_outlined),
                    label: const AppText('Add trusted contacts'),
                  )
                else
                  TextButton(
                    onPressed: canStart ? _confirmStart : null,
                    child: AppText(
                      _startKey == null
                          ? 'Start with confirmation'
                          : 'Retry SOS with confirmation',
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _locationCard(
            title: 'Your location',
            latitude: _position?.latitude,
            longitude: _position?.longitude,
            accuracy: _position?.accuracy,
            empty: _locationError ?? 'Location preview is optional.',
            action: 'Update',
            update: _readingLocation || _busy || _remaining != null
                ? null
                : _previewLocation,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const AppText('Include my location'),
            subtitle: const AppText(
              'The text includes a map link to your location at send time. Linked app contacts can see live updates during SOS.',
            ),
            value: _share,
            onChanged: _busy || _remaining != null || _startKey != null
                ? null
                : (value) => setState(() => _share = value),
          ),
          Row(
            children: [
              Expanded(child: _heading('Who will be notified?')),
              TextButton(
                onPressed: _busy || _remaining != null ? null : _contacts,
                child: const AppText('Manage contacts'),
              ),
            ],
          ),
          if (snapshot.hasError) AppText(alertsError(snapshot.error)),
          for (final contact in contacts)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _panel(
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: _contactAvatar(contact['name'] as String),
                  title: AppText(
                    contact['name'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: AppText(contact['phone'] as String),
                  trailing: IconButton(
                    tooltip: 'Open emergency text',
                    onPressed: _remaining == null && !_busy
                        ? () => _compose(
                            contact['phone'] as String,
                            emergency: true,
                          )
                        : null,
                    icon: Icon(Icons.sms_outlined, color: _accent),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
            ),
          if (contacts.isNotEmpty)
            OutlinedButton.icon(
              onPressed: _busy || _remaining != null
                  ? null
                  : () => _chooseContact(contacts, call: false),
              icon: const Icon(Icons.chat_bubble_outline),
              label: const AppText('Send a general check-in'),
            ),
          const SizedBox(height: 8),
          _panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _heading('Important information'),
                const SizedBox(height: 6),
                const AppText(
                  'Emergency texts use your phone’s SIM. If automatic sending is unavailable, use the text or call buttons. Stopping SOS ends live updates.',
                  style: TextStyle(fontSize: 12, height: 1.45),
                ),
              ],
            ),
            tint: _dark ? null : _mint,
          ),
          const SizedBox(height: 10),
          _callOptions(contacts),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _remaining == null && !_busy && !_sendingSms,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && _remaining != null) _cancelCountdown();
    },
    child: Scaffold(
      backgroundColor: _dark
          ? const Color(0xFF0F1F1A)
          : const Color(0xFFF7FAF8),
      appBar: AppBar(
        title: AppText(_active ? 'Active SOS' : 'Emergency SOS'),
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        backgroundColor: _green,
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
              title: AppText(_error!),
            ),
          if (_session != null) _status() else if (_sessionId == null) _setup(),
          TextButton.icon(
            onPressed: _remaining == null ? _contacts : null,
            icon: const Icon(Icons.contacts_outlined),
            label: const AppText('Emergency Contacts'),
          ),
          if (!widget.recipient)
            TextButton.icon(
              onPressed: _remaining == null
                  ? () => Navigator.pushNamed(context, RouteNames.sosHistory)
                  : null,
              icon: const Icon(Icons.history),
              label: const AppText('SOS History and Inbox'),
            ),
          if (_session == null && _sessionId != null) _callOptions(const []),
        ],
      ),
    ),
  );
}

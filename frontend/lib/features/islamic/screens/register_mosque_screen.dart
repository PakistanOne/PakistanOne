import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:pakistanone/core/utils/secure_storage_util.dart';
import 'package:pakistanone/features/islamic/services/jamaat_location_service.dart';

class RegisterMosqueScreen extends StatefulWidget {
  final String apiGatewayUrl;
  final LatLng? currentLocation;
  const RegisterMosqueScreen({
    super.key,
    required this.apiGatewayUrl,
    this.currentLocation,
  });
  @override
  State<RegisterMosqueScreen> createState() => _RegisterMosqueScreenState();
}

class _RegisterMosqueScreenState extends State<RegisterMosqueScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _times = <String, TimeOfDay>{};
  static const _prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
  static const _green = Color(0xFF006B3C);
  LatLng? _pin;
  late DateTime _date;
  bool _saving = false;
  bool _checking = true;
  bool? _isManager;
  String? _error;
  DateTime get _today {
    final p = DateTime.now().toUtc().add(const Duration(hours: 5));
    return DateTime(p.year, p.month, p.day);
  }

  String get _dateString =>
      '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';
  @override
  void initState() {
    super.initState();
    _date = _today;
    _checkManager();
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<Map<String, String>> _headers() async {
    final token = await SecureStorageUtil.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Please sign in to register a mosque.');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<void> _checkManager() async {
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      final response = await http
          .get(
            Uri.parse('${widget.apiGatewayUrl}/api/islamic/managers/me'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 15));
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        throw Exception(
          body['message'] ?? 'Could not check manager registration.',
        );
      }
      if (mounted) {
        setState(() {
          _isManager = body['data']['isManager'] == true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _checking = false;
        });
      }
    }
  }

  Future<void> _chooseLocation() async {
    final chosen = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (_) => MosquePinScreen(
          initial: _pin ?? widget.currentLocation,
          userLocation: widget.currentLocation,
        ),
      ),
    );
    if (chosen != null && mounted) {
      setState(() {
        _pin = chosen;
      });
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_pin == null || _times.length != 5) {
      setState(() {
        _error = 'Choose the mosque location and all five Jamaat timings.';
      });
      return;
    }
    if (_isManager == null) {
      await _checkManager();
      return;
    }
    var enroll = _isManager!;
    if (!enroll) {
      final answer = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Become this mosque’s manager?'),
          content: const Text(
            'As a manager, you can update its Jamaat timings. You can also register the mosque without becoming a manager.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Mosque only'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Register as manager'),
            ),
          ],
        ),
      );
      if (answer == null || !mounted) return;
      enroll = answer;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final response = await http
          .post(
            Uri.parse('${widget.apiGatewayUrl}/api/islamic/mosques'),
            headers: await _headers(),
            body: jsonEncode({
              'name': _name.text.trim(),
              'address': _address.text.trim(),
              'latitude': _pin!.latitude,
              'longitude': _pin!.longitude,
              'date': _dateString,
              'registerAsManager': enroll,
              'timings': _times.map(
                (key, t) => MapEntry(
                  key,
                  '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
                ),
              ),
            }),
          )
          .timeout(const Duration(seconds: 25));
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 201) {
        throw Exception(body['message'] ?? 'Could not register mosque.');
      }
      if (mounted) {
        Navigator.pop(context, Map<String, dynamic>.from(body['data']));
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        title: const Text('Register Mosque'),
        backgroundColor: _green,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Pin your mosque, then add its Jamaat timings.',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _saving ? null : _chooseLocation,
              icon: const Icon(Icons.location_pin),
              label: Text(
                _pin == null
                    ? 'Choose location on map'
                    : 'Location selected · Change pin',
              ),
            ),
            if (_pin != null)
              Text(
                '${_pin!.latitude.toStringAsFixed(6)}, ${_pin!.longitude.toStringAsFixed(6)}',
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Mosque name',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Enter the mosque name.'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _address,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Street / area (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Jamaat timings · Pakistan time'),
              subtitle: Text(_dateString),
              trailing: const Icon(Icons.calendar_month),
              onTap: _saving
                  ? null
                  : () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _date.isBefore(_today) ? _today : _date,
                        firstDate: _today,
                        lastDate: _today.add(const Duration(days: 9)),
                      );
                      if (d != null && mounted) {
                        setState(() {
                          _date = d;
                        });
                      }
                    },
            ),
            for (final prayer in _prayers)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${prayer[0].toUpperCase()}${prayer.substring(1)}'),
                trailing: Text(
                  _times[prayer]?.format(context) ?? 'Select time',
                ),
                onTap: _saving
                    ? null
                    : () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime:
                              _times[prayer] ??
                              const TimeOfDay(hour: 12, minute: 0),
                        );
                        if (t != null && mounted) {
                          setState(() {
                            _times[prayer] = t;
                          });
                        }
                      },
              ),
            if (_checking) const LinearProgressIndicator(),
            if (_isManager == true)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'You are already a manager. You will be able to manage this mosque’s timings.',
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            if (!_checking && _isManager == null)
              TextButton(
                onPressed: _checkManager,
                child: const Text('Retry manager check'),
              ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _green,
                padding: const EdgeInsets.all(18),
              ),
              onPressed: _saving || _checking || _isManager == null
                  ? null
                  : _save,
              child: Text(_saving ? 'Registering…' : 'Register Mosque'),
            ),
          ],
        ),
      ),
    ),
  );
}

class MosquePinScreen extends StatefulWidget {
  final LatLng? initial;
  final LatLng? userLocation;
  const MosquePinScreen({super.key, this.initial, this.userLocation});
  @override
  State<MosquePinScreen> createState() => _MosquePinScreenState();
}

class _MosquePinScreenState extends State<MosquePinScreen> {
  final _map = MapController();
  late LatLng _center;
  LatLng? _user;
  bool _chosen = false;
  bool _locating = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _center = widget.initial ?? const LatLng(30.3753, 69.3451);
    _user = widget.userLocation;
    _chosen = widget.initial != null;
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _error = null;
    });
    try {
      final p = await JamaatLocationService.current();
      if (!mounted) return;
      setState(() {
        _user = LatLng(p.latitude, p.longitude);
        _chosen = true;
      });
      _map.move(_user!, 18);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error =
              'Could not get your location. You can still move the map and pin your mosque.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _locating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Pin Mosque Location'),
      backgroundColor: const Color(0xFF006B3C),
      foregroundColor: Colors.white,
    ),
    body: Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'Zoom in to see streets. Move the map so your mosque is under the pin, or tap its location.',
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: MapOptions(
                  initialCenter: _center,
                  initialZoom: widget.initial == null ? 5 : 18,
                  minZoom: 3,
                  maxZoom: 19,
                  onTap: (_, point) {
                    _map.move(point, _map.camera.zoom);
                    setState(() {
                      _chosen = true;
                    });
                  },
                  onPositionChanged: (camera, gesture) {
                    _center = camera.center;
                    if (gesture && !_chosen) {
                      setState(() {
                        _chosen = true;
                      });
                    }
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.pakistanone',
                    maxNativeZoom: 19,
                  ),
                  if (_user != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _user!,
                          width: 24,
                          height: 24,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution(
                        'OpenStreetMap contributors',
                        onTap: () => launchUrl(
                          Uri.parse('https://www.openstreetmap.org/copyright'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              IgnorePointer(
                child: Center(
                  child: Transform.translate(
                    offset: Offset(0, -22),
                    child: Icon(
                      Icons.location_pin,
                      color: Color(0xFF006B3C),
                      size: 48,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Column(
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'locate',
                      onPressed: _locating ? null : _locate,
                      child: _locating
                          ? const CircularProgressIndicator()
                          : const Icon(Icons.my_location),
                    ),
                    const SizedBox(height: 12),
                    FloatingActionButton.small(
                      heroTag: 'zoomIn',
                      onPressed: () => _map.move(
                        _map.camera.center,
                        (_map.camera.zoom + 1).clamp(3, 19),
                      ),
                      child: const Icon(Icons.add),
                    ),
                    const SizedBox(height: 12),
                    FloatingActionButton.small(
                      heroTag: 'zoomOut',
                      onPressed: () => _map.move(
                        _map.camera.center,
                        (_map.camera.zoom - 1).clamp(3, 19),
                      ),
                      child: const Icon(Icons.remove),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_error != null)
          Padding(padding: const EdgeInsets.all(8), child: Text(_error!)),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _chosen
                    ? () => Navigator.pop(context, _map.camera.center)
                    : null,
                child: const Text('Use this mosque location'),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

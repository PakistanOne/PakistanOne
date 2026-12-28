import 'dart:convert';
import 'package:flutter/material.dart';
import '../widgets/switchable_mosque_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:pakistanone/core/utils/secure_storage_util.dart';
import 'package:pakistanone/features/islamic/services/jamaat_location_service.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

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
  static const _green = Color(0xFF006B3C);
  LatLng? _pin;
  bool _saving = false;
  String? _error;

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
    if (_pin == null) {
      setState(() => _error = 'Choose the mosque location.');
      return;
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
        title: const AppText('Register Mosque'),
        backgroundColor: _green,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const AppText(
              'Pin your mosque, then add its Jamaat timings.',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _saving ? null : _chooseLocation,
              icon: const Icon(Icons.location_pin),
              label: AppText(
                _pin == null
                    ? 'Choose location on map'
                    : 'Location selected · Change pin',
              ),
            ),
            if (_pin != null)
              AppText(
                '${_pin!.latitude.toStringAsFixed(6)}, ${_pin!.longitude.toStringAsFixed(6)}',
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              enabled: !_saving,
              decoration: InputDecoration(
                labelText: 'Mosque name'.tr(context),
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
              decoration: InputDecoration(
                labelText: 'Street / area (optional)'.tr(context),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            const AppText(
              'After registering the mosque, apply as a manager from its details page to publish Jamaat timings.',
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: AppText(
                  _error!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _green,
                padding: const EdgeInsets.all(18),
              ),
              onPressed: _saving ? null : _save,
              child: AppText(_saving ? 'Registering…' : 'Register Mosque'),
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
  final _map = MosqueMapController();
  late LatLng _center;
  LatLng? _user;
  late double _zoom;
  bool _chosen = false;
  bool _locating = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _center = widget.initial ?? const LatLng(30.3753, 69.3451);
    _user = widget.userLocation;
    _zoom = widget.initial == null ? 5 : 18;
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
      title: const AppText('Pin Mosque Location'),
      backgroundColor: const Color(0xFF006B3C),
      foregroundColor: Colors.white,
    ),
    body: Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(12),
          child: AppText(
            'Zoom in to see streets. Move the map so your mosque is under the pin, or tap its location.',
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              SwitchableMosqueMap(
                controller: _map,
                initialCenter: _center,
                initialZoom: _zoom,
                userLocation: _user,
                onTap: (point) {
                  _map.move(point, _map.zoom);
                  setState(() {
                    _chosen = true;
                    _center = point;
                  });
                },
                onPositionChanged: (point, gesture) {
                  _center = point;
                  if (gesture && !_chosen) {
                    setState(() {
                      _chosen = true;
                    });
                  }
                },
              ),
              IgnorePointer(
                child: Padding(
                  padding: EdgeInsets.zero,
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
              ),
              Positioned(
                right: 12,
                top: 64,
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
                      onPressed: () =>
                          _map.move(_map.center, (_map.zoom + 1).clamp(3, 19)),
                      child: const Icon(Icons.add),
                    ),
                    const SizedBox(height: 12),
                    FloatingActionButton.small(
                      heroTag: 'zoomOut',
                      onPressed: () =>
                          _map.move(_map.center, (_map.zoom - 1).clamp(3, 19)),
                      child: const Icon(Icons.remove),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_error != null)
          Padding(padding: const EdgeInsets.all(8), child: AppText(_error!)),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _chosen
                    ? () => Navigator.pop(context, _center)
                    : null,
                child: const AppText('Use this mosque location'),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

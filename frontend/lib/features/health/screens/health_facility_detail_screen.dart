import 'dart:async';
import 'package:flutter/services.dart';
import '../services/health_contact.dart';
import '../widgets/health_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pakistanone/core/theme/app_colors.dart';

import '../services/health_service.dart';
import '../widgets/health_ui.dart';

class HealthFacilityDetailScreen extends StatefulWidget {
  final HealthFacility facility;
  final Position? userPosition;
  final Future<HealthFacility> Function(String)? loadFacility;
  final Future<bool> Function(Uri)? openLink;

  const HealthFacilityDetailScreen({
    super.key,
    required this.facility,
    this.userPosition,
    this.loadFacility,
    this.openLink,
  });

  @override
  State<HealthFacilityDetailScreen> createState() =>
      _HealthFacilityDetailScreenState();
}

class _HealthFacilityDetailScreenState
    extends State<HealthFacilityDetailScreen> {
  final _map = MapController();
  StreamSubscription<Position>? _positionStream;

  late HealthFacility _facility;
  Position? _user;

  bool _refreshing = false;
  bool _mapReady = false;
  String? _locationNote;

  @override
  void initState() {
    super.initState();
    _facility = widget.facility;
    _user = widget.userPosition;

    _locate();
    _refresh(silent: true);
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _map.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    try {
      final position = await healthPosition();

      if (!mounted) return;

      setState(() {
        _user = position;
        _locationNote = null;
      });
      _recenter();
      _positionStream ??=
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 10,
            ),
          ).listen(
            (position) {
              if (mounted) {
                setState(() {
                  _user = position;
                  _locationNote = null;
                });
              }
            },
            onError: (_) {
              if (mounted) {
                setState(
                  () => _locationNote =
                      'Live location paused. Showing your last location.',
                );
              }
            },
          );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _locationNote =
            'Your location is unavailable. '
            'You can still view the facility location.';
      });
    }
  }

  Future<void> _refresh({bool silent = false}) async {
    setState(() => _refreshing = true);

    try {
      final fresh =
          await (widget.loadFacility ?? HealthService.fetchFacilityById)(
            _facility.facilityId,
          );

      if (!mounted) return;

      setState(() => _facility = fresh);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _recenter();
      });
    } catch (_) {
      if (!silent) _message('Unable to refresh. Showing saved details.');
    } finally {
      if (mounted) {
        setState(() => _refreshing = false);
      }
    }
  }

  void _message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<bool> _launch(Uri uri) =>
      widget.openLink?.call(uri) ??
      launchUrl(uri, mode: LaunchMode.externalApplication);

  Future<void> _open(Uri uri) async {
    try {
      final opened = await _launch(uri);

      if (opened) return;
      if (widget.openLink == null &&
          ['http', 'https'].contains(uri.scheme) &&
          await launchUrl(uri, mode: LaunchMode.platformDefault)) {
        return;
      }
    } catch (_) {}

    _message('Unable to open this action on your device.');
  }

  Future<void> _contact(List<String> values, String scheme) async {
    final valid = values
        .where((value) => healthContactUri(value, scheme) != null)
        .toList();
    if (valid.isEmpty) {
      _message(
        scheme == 'tel'
            ? 'No published phone number is available.'
            : 'No published email address is available.',
      );
      return;
    }
    String? selected;

    if (valid.length == 1) {
      selected = valid.first;
    } else {
      selected = await showDialog<String>(
        context: context,
        builder: (dialogContext) => SimpleDialog(
          title: Text(
            scheme == 'tel'
                ? 'Choose a phone number'
                : 'Choose an email address',
          ),
          children: valid.map((value) {
            return SimpleDialogOption(
              onPressed: () {
                Navigator.pop(dialogContext, value);
              },
              child: Text(value),
            );
          }).toList(),
        ),
      );
    }

    if (selected == null || !mounted) return;

    final uri = healthContactUri(selected, scheme)!;
    try {
      if (await _launch(uri)) return;
    } catch (_) {}
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          scheme == 'tel' ? 'Open your phone app' : 'Open your email app',
        ),
        content: SelectableText(
          'A compatible app could not be opened. You can copy this contact:\n\n${uri.path}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: uri.path));
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              _message('Contact copied.');
            },
            child: const Text('Copy contact'),
          ),
        ],
      ),
    );
  }

  Uri? get _website {
    final website = _facility.website.trim();
    if (website.isEmpty) return null;

    final uri = Uri.tryParse(
      website.contains('://') ? website : 'https://$website',
    );

    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      return null;
    }

    return uri;
  }

  void _recenter() {
    if (!_mapReady || !_facility.hasLocation) return;

    final facilityPoint = LatLng(_facility.latitude!, _facility.longitude!);

    if (_user == null) {
      _map.move(facilityPoint, 14);
      return;
    }

    final points = [facilityPoint, LatLng(_user!.latitude, _user!.longitude)];

    _map.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),
        padding: const EdgeInsets.all(48),
        maxZoom: 15,
      ),
    );
  }

  void _googleMap() {
    final query = _facility.hasLocation
        ? '${_facility.latitude},${_facility.longitude}'
        : '${_facility.name}, ${_facility.address}, ${_facility.city}, Pakistan';
    _open(
      Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': query,
      }),
    );
  }

  void _directions() {
    final destination = _facility.hasLocation
        ? '${_facility.latitude},${_facility.longitude}'
        : '${_facility.name}, '
              '${_facility.address}, ${_facility.city}';

    _open(
      Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': destination,
        if (_user != null) 'origin': '${_user!.latitude},${_user!.longitude}',
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final facility = _facility;
    final title = facility.category == 'clinic' ? 'Clinic' : 'Hospital';
    final theme = Theme.of(context);
    final website = _website;
    final canCall = facility.phones.any(
      (value) => healthContactUri(value, 'tel') != null,
    );
    final canEmail = facility.emails.any(
      (value) => healthContactUri(value, 'mailto') != null,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: healthGreen,
        foregroundColor: AppColors.buttonText,
        centerTitle: true,
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Refresh details',
            onPressed: _refreshing ? null : _refresh,
            icon: _refreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: AppColors.buttonText,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: AppColors.lightGreenBackground,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderColor),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: HealthImage(
                    url: facility.imageUrl,
                    illustrationAsset:
                        hospitalIllustrationAssets[facility.facilityId],
                    label: facility.name,
                    fallback: facility.category == 'clinic'
                        ? Icons.medical_services_outlined
                        : Icons.local_hospital_outlined,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                facility.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_on_outlined, color: healthGreen),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      facility.address.isEmpty
                          ? facility.city
                          : facility.address,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: healthGreen,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                    ),
                    onPressed: !canCall
                        ? null
                        : () => _contact(facility.phones, 'tel'),
                    icon: const Icon(Icons.call),
                    label: Text(canCall ? 'Call' : 'Phone unavailable'),
                  ),
                  OutlinedButton.icon(
                    onPressed: website == null ? null : () => _open(website),
                    icon: const Icon(Icons.language),
                    label: const Text('Website'),
                  ),
                  OutlinedButton.icon(
                    onPressed: !canEmail
                        ? null
                        : () => _contact(facility.emails, 'mailto'),
                    icon: const Icon(Icons.email_outlined),
                    label: Text(canEmail ? 'Email' : 'Email unavailable'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              HealthPanel(
                title: '$title Overview',
                icon: Icons.info_outline,
                children: [
                  _row('City', facility.city, Icons.location_city),
                  _row(
                    'Contact',
                    facility.phones.join('\n'),
                    Icons.phone_outlined,
                  ),
                  _row(
                    'Email',
                    facility.emails.join('\n'),
                    Icons.email_outlined,
                  ),
                  _row('Opening hours', facility.openingHours, Icons.schedule),
                ],
              ),
              if (facility.description.isNotEmpty)
                HealthPanel(
                  title: 'About this $title',
                  icon: Icons.description_outlined,
                  children: [Text(facility.description)],
                ),
              if (facility.departments.isNotEmpty)
                HealthPanel(
                  title: 'Departments',
                  icon: Icons.medical_services_outlined,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: facility.departments.map((name) {
                        return Chip(
                          backgroundColor: AppColors.lightGreenBackground,
                          label: Text(name),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              if (facility.services.isNotEmpty)
                HealthPanel(
                  title: 'Services',
                  icon: Icons.checklist,
                  children: facility.services.map((service) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: healthGreen,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(service)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              if (_user != null && facility.hasLocation)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${(Geolocator.distanceBetween(_user!.latitude, _user!.longitude, facility.latitude!, facility.longitude!) / 1000).toStringAsFixed(2)} km away (straight-line distance)',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              Text(
                'Location',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                !facility.hasLocation
                    ? 'Search the facility address using the map buttons below.'
                    : _user == null
                    ? 'Facility location is shown below.'
                    : 'Your location and the facility are shown together.',
              ),
              if (_locationNote != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_locationNote!),
                ),
              const SizedBox(height: 16),
              if (facility.hasLocation)
                _buildMap()
              else
                const HealthPanel(
                  title: 'Map unavailable',
                  icon: Icons.map_outlined,
                  children: [
                    Text(
                      'Coordinates are not available. '
                      'Use Directions to search the address.',
                    ),
                  ],
                ),
              const SizedBox(height: 12),
              if (facility.hasLocation)
                Wrap(
                  spacing: 16,
                  children: [
                    const Text(
                      '● Facility',
                      style: TextStyle(color: healthGreen),
                    ),
                    if (_user != null)
                      const Text(
                        '● You',
                        style: TextStyle(color: AppColors.info),
                      ),
                  ],
                ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: facility.hasLocation ? _recenter : null,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Recenter'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _locate,
                    icon: const Icon(Icons.location_searching),
                    label: const Text('Update my location'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _googleMap,
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('View in Google Maps'),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: healthGreen),
                    onPressed:
                        facility.hasLocation || facility.address.isNotEmpty
                        ? _directions
                        : null,
                    icon: const Icon(Icons.directions),
                    label: const Text('Google Maps directions'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMap() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 290,
        child: FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: LatLng(_facility.latitude!, _facility.longitude!),
            initialZoom: 14,
            onMapReady: () {
              _mapReady = true;
              _recenter();
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.pakistanone',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: LatLng(_facility.latitude!, _facility.longitude!),
                  width: 46,
                  height: 46,
                  child: Tooltip(
                    message: _facility.name,
                    child: const CircleAvatar(
                      backgroundColor: healthGreen,
                      child: Icon(
                        Icons.local_hospital,
                        color: AppColors.buttonText,
                      ),
                    ),
                  ),
                ),
                if (_user != null)
                  Marker(
                    point: LatLng(_user!.latitude, _user!.longitude),
                    width: 42,
                    height: 42,
                    child: const Tooltip(
                      message: 'You',
                      child: CircleAvatar(
                        backgroundColor: AppColors.info,
                        child: Icon(
                          Icons.person_pin,
                          color: AppColors.buttonText,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            RichAttributionWidget(
              attributions: [
                TextSourceAttribution(
                  'OpenStreetMap contributors',
                  onTap: () => _open(
                    Uri.parse('https://www.openstreetmap.org/copyright'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, IconData icon) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 3),
                SelectableText(
                  value.isEmpty ? 'Not available' : value,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'office_feedback_screen.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:pakistanone/features/government/services/government_api_service.dart';
import 'package:pakistanone/features/government/widgets/government_widgets.dart';
import 'package:pakistanone/shared/widgets/empty_state.dart';
import 'package:pakistanone/shared/widgets/loading_indicator.dart';

class NearbyOfficesScreen extends StatefulWidget {
  final GovernmentServiceItem service;
  const NearbyOfficesScreen({super.key, required this.service});
  @override
  State<NearbyOfficesScreen> createState() => _NearbyOfficesScreenState();
}

class _NearbyOfficesScreenState extends State<NearbyOfficesScreen> {
  final MapController _mapController = MapController();
  List<GovernmentOfficeItem> _offices = const [];
  LatLng _center = const LatLng(34.1688, 73.2215);
  bool _map = false;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (await Geolocator.isLocationServiceEnabled()) {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse) {
          final position = await Geolocator.getCurrentPosition();
          _center = LatLng(position.latitude, position.longitude);
        }
      }
      final offices = await GovernmentApiService().nearbyOffices(
        serviceId: widget.service.id,
        latitude: _center.latitude,
        longitude: _center.longitude,
      );
      if (mounted) setState(() => _offices = offices);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openDirections(GovernmentOfficeItem office) async {
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${office.latitude},${office.longitude}',
    });
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open Google Maps.')),
      );
    }
  }

  void _feedback(GovernmentOfficeItem office) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            OfficeFeedbackScreen(office: office, service: widget.service),
      ),
    );
  }

  Future<void> _recenter() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Turn on location to recenter the map.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        throw Exception('Location permission is required to recenter the map.');
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      if (!mounted) return;
      setState(() => _center = LatLng(position.latitude, position.longitude));
      _mapController.move(_center, 14);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    }
  }

  void _showOfficeInfo(GovernmentOfficeItem office) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                office.name,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      [
                        office.address,
                        office.city,
                        office.province,
                      ].where((value) => value.isNotEmpty).join(', '),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _OfficeFact(
                icon: Icons.near_me_outlined,
                text: '${office.distanceKm.toStringAsFixed(1)} km away',
              ),
              const SizedBox(height: 24),
              Text(office.insiderTip),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _feedback(office);
                },
                icon: const Icon(Icons.rate_review_outlined),
                label: const Text('Visited here? Feedback / suggest an edit'),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    Navigator.pop(sheetContext);
                    await _openDirections(office);
                  },
                  icon: const Icon(Icons.directions),
                  label: const Text('Directions'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Nearby offices'),
      actions: [
        IconButton(
          tooltip: _map ? 'Show list' : 'Show map',
          onPressed: () => setState(() => _map = !_map),
          icon: Icon(_map ? Icons.view_list_rounded : Icons.map_outlined),
        ),
      ],
    ),
    body: _loading
        ? const LoadingIndicator()
        : _error != null
        ? EmptyState(
            icon: Icons.location_off_outlined,
            title: 'Offices unavailable',
            subtitle: _error!,
          )
        : _offices.isEmpty
        ? EmptyState(
            icon: Icons.location_off_outlined,
            title: 'No matching offices',
            subtitle:
                'We do not yet have a mapped office for ${widget.service.title}. Check the official website for guidance.',
          )
        : _map
        ? _mapView()
        : _listView(),
  );

  Widget _listView() => RefreshIndicator(
    onRefresh: _load,
    child: ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
      itemCount: _offices.length,
      itemBuilder: (context, index) {
        final office = _offices[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () => _showOfficeInfo(office),
            child: GovernmentSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          office.name,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: office.isOpen
                              ? governmentTint(context)
                              : governmentBorder(context),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          !office.hoursKnown
                              ? 'Hours unconfirmed'
                              : office.isOpen
                              ? 'Open'
                              : 'Closed',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: office.isOpen
                                ? AppColors.primary
                                : governmentMutedText(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    [
                      office.address,
                      office.city,
                      office.province,
                    ].where((value) => value.isNotEmpty).join(', '),
                    style: TextStyle(
                      color: governmentMutedText(context),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _OfficeFact(
                        icon: Icons.near_me_outlined,
                        text: '${office.distanceKm.toStringAsFixed(1)} km',
                      ),
                      if (office.estimatedWaitTime != null)
                        _OfficeFact(
                          icon: Icons.schedule_outlined,
                          text: '~${office.estimatedWaitTime} min wait',
                        ),
                      if (office.phone.isNotEmpty)
                        _OfficeFact(
                          icon: Icons.phone_outlined,
                          text: office.phone,
                        ),
                    ],
                  ),
                  if (office.insiderTip.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        office.insiderTip,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () => _feedback(office),
                    icon: const Icon(Icons.rate_review_outlined),
                    label: const Text('Feedback / suggest an edit'),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.tonalIcon(
                      onPressed: () => _openDirections(office),
                      icon: const Icon(Icons.directions_rounded, size: 18),
                      label: const Text('Directions'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _mapView() {
    final initialCenter = _offices.isEmpty
        ? _center
        : LatLng(_offices.first.latitude, _offices.first.longitude);
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(initialCenter: initialCenter, initialZoom: 13),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.pakistanone',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: _center,
                  width: 54,
                  height: 54,
                  child: const Icon(
                    Icons.my_location,
                    color: AppColors.info,
                    size: 36,
                  ),
                ),
                ..._offices.map(
                  (office) => Marker(
                    point: LatLng(office.latitude, office.longitude),
                    width: 48,
                    height: 48,
                    child: GestureDetector(
                      onTap: () => _showOfficeInfo(office),
                      child: const Icon(
                        Icons.location_on,
                        color: AppColors.primary,
                        size: 40,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        Positioned(
          left: 16,
          right: 16,
          top: 16,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                '${_offices.length} matching offices found.\n'
                'Blue marker: your location · Green markers: offices',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        Positioned(
          right: 16,
          bottom: 18,
          child: FloatingActionButton.small(
            heroTag: 'government-offices-recenter',
            tooltip: 'Recenter on my location',
            backgroundColor: Theme.of(context).colorScheme.surface,
            foregroundColor: AppColors.primary,
            onPressed: _recenter,
            child: const Icon(Icons.my_location_rounded),
          ),
        ),
      ],
    );
  }
}

class _OfficeFact extends StatelessWidget {
  final IconData icon;
  final String text;
  const _OfficeFact({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: AppColors.primary),
      const SizedBox(width: 4),
      Text(
        text,
        style: TextStyle(fontSize: 11.5, color: governmentMutedText(context)),
      ),
    ],
  );
}

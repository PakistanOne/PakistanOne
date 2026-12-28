import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/health_contact.dart';
import '../services/health_service.dart';
import '../widgets/health_ui.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class HealthFacilityMapView extends StatefulWidget {
  const HealthFacilityMapView({
    super.key,
    required this.facilities,
    required this.position,
    required this.onLocate,
    required this.onDetails,
  });

  final List<HealthFacility> facilities;
  final Position? position;
  final VoidCallback? onLocate;
  final ValueChanged<HealthFacility> onDetails;

  @override
  State<HealthFacilityMapView> createState() => _HealthFacilityMapViewState();
}

class _HealthFacilityMapViewState extends State<HealthFacilityMapView> {
  static const _abbottabad = LatLng(34.1688, 73.2215);
  GoogleMapController? _map;
  HealthFacility? _selected;
  final _mapAnchor = GlobalKey();
  String _category = 'all';

  Iterable<HealthFacility> get _visibleFacilities => widget.facilities.where(
    (facility) =>
        facility.hasLocation &&
        (_category == 'all' || facility.category == _category),
  );

  LatLng _point(HealthFacility hospital) =>
      LatLng(hospital.latitude!, hospital.longitude!);

  LatLng? get _userPoint {
    final position = widget.position;
    return position == null
        ? null
        : LatLng(position.latitude, position.longitude);
  }

  @override
  void didUpdateWidget(covariant HealthFacilityMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.facilities != widget.facilities) {
      _selected = null;
      _fitFacilities();
    }
  }

  Future<void> _fitFacilities() async {
    final map = _map;
    if (map == null) return;
    final points = _visibleFacilities.map(_point).toSet();
    if (points.isEmpty) return;
    if (points.length == 1) {
      await map.animateCamera(CameraUpdate.newLatLngZoom(points.single, 15));
      return;
    }

    var south = points.first.latitude, north = south;
    var west = points.first.longitude, east = west;
    for (final point in points) {
      if (point.latitude < south) south = point.latitude;
      if (point.latitude > north) north = point.latitude;
      if (point.longitude < west) west = point.longitude;
      if (point.longitude > east) east = point.longitude;
    }
    await map.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(south, west),
          northeast: LatLng(north, east),
        ),
        42,
      ),
    );
  }

  Future<void> _directions(HealthFacility hospital) async {
    try {
      if (await launchUrl(
        healthDirectionsUri(hospital),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } catch (_) {
      // Report missing map handlers in the app.
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText('Could not open Google Maps directions.'),
        ),
      );
    }
  }

  void _select(HealthFacility facility, {bool fromList = false}) {
    setState(() => _selected = facility);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _selected != facility) return;
      final anchor = _mapAnchor.currentContext;
      if (fromList && anchor != null) {
        Scrollable.ensureVisible(
          anchor,
          duration: const Duration(milliseconds: 300),
        );
      }
      _map?.animateCamera(
        fromList
            ? CameraUpdate.newLatLngZoom(_point(facility), 16)
            : CameraUpdate.newLatLng(_point(facility)),
      );
    });
  }

  void _refit() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fitFacilities();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb &&
        defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return const Center(
        child: AppText('Google Maps is unavailable on this device.'),
      );
    }

    final pinned = _visibleFacilities.toList();
    final selected = _selected;
    final initial = pinned.isEmpty
        ? _userPoint ?? _abbottabad
        : _point(pinned.first);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final (value, label) in [
              ('all', 'All'),
              ('hospital', 'Hospitals'),
              ('clinic', 'Clinics'),
            ])
              ChoiceChip(
                label: AppText(label),
                selected: _category == value,
                onSelected: (_) {
                  setState(() {
                    _category = value;
                    _selected = null;
                  });
                  _refit();
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          key: _mapAnchor,
          height: (MediaQuery.sizeOf(context).height * 0.35).clamp(
            200.0,
            320.0,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: [
                Positioned.fill(
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: initial,
                      zoom: 12,
                    ),
                    padding: EdgeInsets.only(
                      bottom: selected == null ? 0 : 150,
                      top: 42,
                    ),
                    myLocationEnabled: widget.position != null,
                    myLocationButtonEnabled: false,
                    mapToolbarEnabled: false,
                    zoomControlsEnabled: false,
                    gestureRecognizers: {
                      Factory<OneSequenceGestureRecognizer>(
                        EagerGestureRecognizer.new,
                      ),
                    },
                    onMapCreated: (controller) {
                      _map = controller;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) _fitFacilities();
                      });
                    },
                    onTap: (_) => setState(() => _selected = null),
                    markers: {
                      for (final hospital in pinned)
                        Marker(
                          markerId: MarkerId(hospital.facilityId),
                          position: _point(hospital),
                          consumeTapEvents: true,
                          infoWindow: InfoWindow(title: hospital.name),
                          icon: BitmapDescriptor.defaultMarkerWithHue(
                            hospital == selected
                                ? BitmapDescriptor.hueGreen
                                : hospital.category == 'clinic'
                                ? BitmapDescriptor.hueViolet
                                : BitmapDescriptor.hueRed,
                          ),
                          onTap: () => _select(hospital),
                        ),
                    },
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  right: 10,
                  child: Row(
                    children: [
                      const Spacer(),
                      Card(
                        child: IconButton(
                          tooltip: 'Show all facilities'.tr(context),
                          icon: const Icon(Icons.zoom_out_map),
                          onPressed: () {
                            setState(() => _selected = null);
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) _fitFacilities();
                            });
                          },
                        ),
                      ),
                      Card(
                        child: IconButton(
                          tooltip: 'My location'.tr(context),
                          icon: const Icon(Icons.my_location),
                          onPressed: _userPoint == null
                              ? widget.onLocate
                              : () {
                                  _map?.animateCamera(
                                    CameraUpdate.newLatLngZoom(_userPoint!, 15),
                                  );
                                },
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected != null)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 18,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              selected.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (selected.category == 'hospital')
                              HospitalOwnershipLabel(
                                ownership: selected.ownership,
                              )
                            else
                              const AppText('Clinic'),
                            if (selected.address.isNotEmpty)
                              AppText(
                                selected.address,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => _directions(selected),
                                  icon: const Icon(Icons.directions),
                                  label: const AppText('Directions'),
                                ),
                                FilledButton(
                                  onPressed: () => widget.onDetails(selected),
                                  child: const AppText('Show Details'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        AppText(
          'Facilities on the map',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (pinned.isEmpty) const AppText('No pins for this selection.'),
        for (final facility in pinned)
          Card(
            child: ListTile(
              selected: facility == selected,
              leading: Icon(
                facility.category == 'clinic'
                    ? Icons.medical_services_outlined
                    : Icons.local_hospital_outlined,
                color: facility.category == 'clinic'
                    ? Colors.deepPurple
                    : Colors.red.shade700,
              ),
              title: AppText(facility.name),
              subtitle: AppText(
                facility.category == 'clinic' ? 'Clinic' : 'Hospital',
              ),
              trailing: const Icon(Icons.location_on_outlined),
              onTap: () => _select(facility, fromList: true),
            ),
          ),
      ],
    );
  }
}

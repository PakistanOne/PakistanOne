import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:url_launcher/url_launcher.dart';

class GovernmentMapController {
  LatLng center = const LatLng(34.1688, 73.2215);
  double zoom = 13;
  _GovernmentOfficeMapState? _state;

  void move(LatLng nextCenter, double nextZoom) {
    center = nextCenter;
    zoom = nextZoom;
    _state?._move(nextCenter, nextZoom);
  }

  void dispose() => _state = null;
}

class GovernmentOfficeMap extends StatefulWidget {
  final GovernmentMapController controller;
  final LatLng initialCenter;
  final double initialZoom;
  final LatLng userLocation;
  final List<GovernmentOfficeItem> offices;
  final ValueChanged<GovernmentOfficeItem> onOfficeTap;

  const GovernmentOfficeMap({
    super.key,
    required this.controller,
    required this.initialCenter,
    required this.userLocation,
    required this.offices,
    required this.onOfficeTap,
    this.initialZoom = 13,
  });

  @override
  State<GovernmentOfficeMap> createState() => _GovernmentOfficeMapState();
}

class _GovernmentOfficeMapState extends State<GovernmentOfficeMap> {
  final MapController _mapController = MapController();
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    widget.controller
      .._state = this
      ..center = widget.initialCenter
      ..zoom = widget.initialZoom;
  }

  @override
  void dispose() {
    widget.controller._state = null;
    _mapController.dispose();
    super.dispose();
  }

  void _move(LatLng center, double zoom) {
    if (!_ready) return;
    _mapController.move(center, zoom.clamp(3, 19));
  }

  @override
  Widget build(BuildContext context) => FlutterMap(
    mapController: _mapController,
    options: MapOptions(
      initialCenter: widget.controller.center,
      initialZoom: widget.controller.zoom,
      minZoom: 3,
      maxZoom: 19,
      onMapReady: () {
        _ready = true;
        _move(widget.controller.center, widget.controller.zoom);
      },
      onPositionChanged: (camera, _) {
        widget.controller
          ..center = camera.center
          ..zoom = camera.zoom;
      },
    ),
    children: [
      TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.example.pakistanone',
        maxNativeZoom: 19,
      ),
      MarkerLayer(
        markers: [
          Marker(
            point: widget.userLocation,
            width: 48,
            height: 48,
            child: const Icon(
              Icons.person_pin_circle_rounded,
              color: AppColors.info,
              size: 38,
            ),
          ),
          for (final office in widget.offices)
            Marker(
              point: LatLng(office.latitude, office.longitude),
              width: 52,
              height: 52,
              child: GestureDetector(
                onTap: () => widget.onOfficeTap(office),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    color: Colors.white,
                    size: 25,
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
            onTap: () =>
                launchUrl(Uri.parse('https://www.openstreetmap.org/copyright')),
          ),
        ],
      ),
    ],
  );
}

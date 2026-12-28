import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart'
    show CameraFit, LatLngBounds, MapCamera, MapOptions;
import 'package:google_maps_flutter/google_maps_flutter.dart' as google;
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart'
    show GoogleMapsFlutterPlatform;
import 'package:latlong2/latlong.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class MosqueMapPin {
  final String id, name;
  final LatLng point;
  final Widget child;
  final VoidCallback? onTap;
  const MosqueMapPin({
    required this.id,
    required this.name,
    required this.point,
    required this.child,
    this.onTap,
  });
}

class MosqueMapController {
  LatLng center = const LatLng(34.1688, 73.2215);
  double zoom = 16;
  Size size = Size.zero;
  _SwitchableMosqueMapState? _state;

  void move(LatLng point, double nextZoom) {
    center = point;
    zoom = nextZoom;
    _state?._move(point, nextZoom);
  }

  void fitBounds(LatLngBounds bounds, EdgeInsets padding, double maxZoom) {
    _state?._fit(bounds, padding, maxZoom);
  }

  void dispose() {
    _state = null;
  }
}

class SwitchableMosqueMap extends StatefulWidget {
  final MosqueMapController controller;
  final LatLng initialCenter;
  final double initialZoom;
  final List<MosqueMapPin> pins;
  final LatLng? userLocation;
  final VoidCallback? onReady;
  final ValueChanged<LatLng>? onTap;
  final void Function(LatLng center, bool gesture)? onPositionChanged;
  final double reservedBottom;

  const SwitchableMosqueMap({
    super.key,
    required this.controller,
    required this.initialCenter,
    this.initialZoom = 16,
    this.pins = const [],
    this.userLocation,
    this.onReady,
    this.onTap,
    this.onPositionChanged,
    this.reservedBottom = 0,
  });

  @override
  State<SwitchableMosqueMap> createState() => _SwitchableMosqueMapState();
}

class _SwitchableMosqueMapState extends State<SwitchableMosqueMap> {
  static const _green = Color(0xFF006B3C);
  google.GoogleMapController? _google;
  bool _satellite = false;
  bool _ready = false;
  bool _googleSlow = false;
  bool _programmaticMove = true;
  Timer? _loadTimer;
  google.BitmapDescriptor? _mosqueIcon;
  LatLngBounds? _pendingBounds;
  EdgeInsets _pendingPadding = EdgeInsets.zero;
  double _pendingMaxZoom = 16;

  bool get _googleSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    final maps = GoogleMapsFlutterPlatform.instance;
    if (_googleSupported && maps is GoogleMapsFlutterAndroid) {
      maps.useAndroidViewSurface = true;
    }
    widget.controller._state = this;
    widget.controller.center = widget.initialCenter;
    widget.controller.zoom = widget.initialZoom;
    _createMosqueIcon();
    _loadTimer = Timer(const Duration(seconds: 15), () {
      if (mounted && !_ready) setState(() => _googleSlow = true);
    });
  }

  Future<void> _createMosqueIcon() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawCircle(const Offset(36, 36), 34, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(36, 36), 30, Paint()..color = _green);
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(Icons.mosque_rounded.codePoint),
        style: TextStyle(
          fontFamily: Icons.mosque_rounded.fontFamily,
          package: Icons.mosque_rounded.fontPackage,
          fontSize: 38,
          color: Colors.white,
        ),
      ),
    )..layout();
    painter.paint(
      canvas,
      Offset((72 - painter.width) / 2, (72 - painter.height) / 2),
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(72, 72);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    if (!mounted || bytes == null) return;
    setState(() {
      _mosqueIcon = google.BitmapDescriptor.bytes(
        bytes.buffer.asUint8List(),
        width: 40,
        height: 40,
      );
    });
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    widget.controller._state = null;
    _google?.dispose();
    super.dispose();
  }

  void _becameReady() {
    _ready = true;
    _loadTimer?.cancel();
    if (mounted) setState(() => _googleSlow = false);
    final bounds = _pendingBounds;
    if (bounds != null) {
      _pendingBounds = null;
      _fit(bounds, _pendingPadding, _pendingMaxZoom);
    } else {
      _move(widget.controller.center, widget.controller.zoom);
    }
    widget.onReady?.call();
  }

  void _move(LatLng center, double zoom) {
    if (!_ready) return;
    _programmaticMove = true;
    _google?.moveCamera(
      google.CameraUpdate.newLatLngZoom(
        google.LatLng(center.latitude, center.longitude),
        zoom,
      ),
    );
  }

  void _fit(LatLngBounds bounds, EdgeInsets padding, double maxZoom) {
    if (!_ready) {
      _pendingBounds = bounds;
      _pendingPadding = padding;
      _pendingMaxZoom = maxZoom;
      return;
    }
    final camera = _cameraFit(bounds, padding, maxZoom);
    widget.controller.move(camera.$1, camera.$2);
  }

  (LatLng, double) _cameraFit(
    LatLngBounds bounds,
    EdgeInsets padding,
    double maxZoom,
  ) {
    final initial = MapCamera.initialCamera(
      MapOptions(
        initialCenter: widget.controller.center,
        initialZoom: widget.controller.zoom,
      ),
    );
    final inset = widget.reservedBottom;
    final sized = initial.withNonRotatedSize(
      Size(widget.controller.size.width, widget.controller.size.height - inset),
    );
    final effectivePadding = EdgeInsets.fromLTRB(
      padding.left,
      padding.top,
      padding.right,
      (padding.bottom - inset).clamp(0.0, double.infinity),
    );
    final fitted = CameraFit.bounds(
      bounds: bounds,
      padding: effectivePadding,
      maxZoom: maxZoom,
    ).fit(sized);
    return (fitted.center, fitted.zoom);
  }

  void _position(LatLng point, double zoom, bool gesture) {
    widget.controller.center = point;
    widget.controller.zoom = zoom;
    widget.onPositionChanged?.call(point, gesture);
  }

  @override
  Widget build(BuildContext context) {
    if (!_googleSupported) {
      return const Center(
        child: AppText('Google Maps is unavailable on this device.'),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        widget.controller.size = constraints.biggest;
        return Stack(
          children: [
            google.GoogleMap(
              initialCameraPosition: google.CameraPosition(
                target: google.LatLng(
                  widget.controller.center.latitude,
                  widget.controller.center.longitude,
                ),
                zoom: widget.controller.zoom,
              ),
              mapType: _satellite
                  ? google.MapType.hybrid
                  : google.MapType.normal,
              minMaxZoomPreference: const google.MinMaxZoomPreference(3, 21),
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
              myLocationEnabled: widget.userLocation != null,
              mapToolbarEnabled: false,
              compassEnabled: true,
              padding: EdgeInsets.only(bottom: widget.reservedBottom),
              onMapCreated: (controller) {
                _google = controller;
                _becameReady();
              },
              onCameraIdle: () => _programmaticMove = false,
              onCameraMove: (camera) => _position(
                LatLng(camera.target.latitude, camera.target.longitude),
                camera.zoom,
                !_programmaticMove,
              ),
              onTap: (point) =>
                  widget.onTap?.call(LatLng(point.latitude, point.longitude)),
              markers: {
                for (final pin in widget.pins)
                  google.Marker(
                    markerId: google.MarkerId(pin.id),
                    position: google.LatLng(
                      pin.point.latitude,
                      pin.point.longitude,
                    ),
                    anchor: const Offset(0.5, 0.5),
                    icon:
                        _mosqueIcon ??
                        google.BitmapDescriptor.defaultMarkerWithHue(
                          google.BitmapDescriptor.hueGreen,
                        ),
                    onTap: pin.onTap,
                    infoWindow: google.InfoWindow(title: pin.name),
                  ),
              },
            ),
            Positioned(
              left: 8,
              bottom: widget.reservedBottom + 32,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => setState(() => _satellite = !_satellite),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: AppText(
                      _satellite ? 'Street map' : 'Satellite view',
                      style: const TextStyle(fontSize: 11, color: _green),
                    ),
                  ),
                ),
              ),
            ),
            if (_googleSlow)
              Positioned(
                left: 8,
                right: 8,
                top: 12,
                child: Material(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        const Expanded(
                          child: AppText(
                            'Map is taking longer than expected. Check your internet connection.',
                            style: TextStyle(fontSize: 11),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _googleSlow = false),
                          icon: const Icon(Icons.close, size: 16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

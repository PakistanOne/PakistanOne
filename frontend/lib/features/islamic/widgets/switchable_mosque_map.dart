import 'package:pakistanone/shared/widgets/app_text.dart';
import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as google;
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart'
    show GoogleMapsFlutterPlatform;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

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
  final bool googleOnly;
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
    this.googleOnly = false,
  });
  @override
  State<SwitchableMosqueMap> createState() => _SwitchableMosqueMapState();
}

class _SwitchableMosqueMapState extends State<SwitchableMosqueMap> {
  static const _green = Color(0xFF006B3C);
  final _osm = MapController();
  google.GoogleMapController? _google;
  bool _useGoogle = false, _satellite = false, _ready = false;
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
    _useGoogle = widget.googleOnly && _googleSupported;
    // Use Android's view surface to avoid texture rendering issues on devices.
    final maps = GoogleMapsFlutterPlatform.instance;
    if (_googleSupported && maps is GoogleMapsFlutterAndroid) {
      maps.useAndroidViewSurface = true;
    }
    widget.controller._state = this;
    widget.controller.center = widget.initialCenter;
    widget.controller.zoom = widget.initialZoom;
    _createMosqueIcon();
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
    _osm.dispose();
    super.dispose();
  }

  void _switch(bool googleMap) {
    if (_useGoogle == googleMap) return;
    _loadTimer?.cancel();
    _google = null;
    setState(() {
      _useGoogle = googleMap;
      _ready = false;
      _googleSlow = false;
    });
    if (googleMap) {
      _loadTimer = Timer(const Duration(seconds: 15), () {
        if (mounted && _useGoogle) {
          setState(() {
            _googleSlow = true;
          });
        }
      });
    }
  }

  void _becameReady() {
    _ready = true;
    _loadTimer?.cancel();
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
    if (_useGoogle) {
      _programmaticMove = true;
      _google?.moveCamera(
        google.CameraUpdate.newLatLngZoom(
          google.LatLng(center.latitude, center.longitude),
          zoom,
        ),
      );
    } else {
      _osm.move(center, zoom.clamp(3, 19));
    }
  }

  void _fit(LatLngBounds bounds, EdgeInsets padding, double maxZoom) {
    if (!_ready) {
      _pendingBounds = bounds;
      _pendingPadding = padding;
      _pendingMaxZoom = maxZoom;
      return;
    }
    final camera = _osmFit(bounds, padding, maxZoom);
    widget.controller.move(camera.$1, camera.$2);
  }

  (LatLng, double) _osmFit(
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
    final inset = _useGoogle ? widget.reservedBottom : 0.0;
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
  Widget build(BuildContext context) => widget.googleOnly && !_googleSupported
      ? const Center(
          child: AppText('Google Maps is unavailable on this device.'),
        )
      : Column(
          children: [
            if (!widget.googleOnly)
              SizedBox(
                height: 52,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                  child: Row(
                    children: [
                      for (final isGoogle in [false, true]) ...[
                        if (isGoogle) const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: _useGoogle == isGoogle
                                  ? _green
                                  : Colors.white,
                              foregroundColor: _useGoogle == isGoogle
                                  ? Colors.white
                                  : _green,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: isGoogle && !_googleSupported
                                ? null
                                : () => _switch(isGoogle),
                            child: AppText(
                              isGoogle ? 'Google Maps' : 'OpenStreetMap',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  widget.controller.size = constraints.biggest;
                  return Stack(
                    children: [
                      if (_useGoogle)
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
                          minMaxZoomPreference:
                              const google.MinMaxZoomPreference(3, 21),
                          zoomControlsEnabled: false,
                          myLocationButtonEnabled: false,
                          myLocationEnabled: widget.userLocation != null,
                          mapToolbarEnabled: false,
                          compassEnabled: true,
                          padding: EdgeInsets.only(
                            bottom: widget.reservedBottom,
                            top: 0,
                          ),
                          onMapCreated: (controller) {
                            _google = controller;
                            _becameReady();
                          },
                          onCameraIdle: () {
                            _programmaticMove = false;
                          },
                          onCameraMove: (camera) => _position(
                            LatLng(
                              camera.target.latitude,
                              camera.target.longitude,
                            ),
                            camera.zoom,
                            !_programmaticMove,
                          ),
                          onTap: (point) => widget.onTap?.call(
                            LatLng(point.latitude, point.longitude),
                          ),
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
                                    google
                                        .BitmapDescriptor.defaultMarkerWithHue(
                                      google.BitmapDescriptor.hueGreen,
                                    ),
                                onTap: pin.onTap,
                                infoWindow: google.InfoWindow(title: pin.name),
                              ),
                          },
                        )
                      else if (!widget.googleOnly)
                        FlutterMap(
                          mapController: _osm,
                          options: MapOptions(
                            initialCenter: widget.controller.center,
                            initialZoom: widget.controller.zoom.clamp(3, 19),
                            minZoom: 3,
                            maxZoom: 19,
                            onMapReady: _becameReady,
                            onTap: (_, point) => widget.onTap?.call(point),
                            onPositionChanged: (camera, gesture) =>
                                _position(camera.center, camera.zoom, gesture),
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.example.pakistanone',
                              maxNativeZoom: 19,
                            ),
                            MarkerLayer(
                              markers: [
                                if (widget.userLocation != null)
                                  Marker(
                                    point: widget.userLocation!,
                                    width: 26,
                                    height: 26,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.blue,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 3,
                                        ),
                                      ),
                                    ),
                                  ),
                                for (final pin in widget.pins)
                                  Marker(
                                    point: pin.point,
                                    width: 48,
                                    height: 48,
                                    child: GestureDetector(
                                      onTap: pin.onTap,
                                      child: pin.child,
                                    ),
                                  ),
                              ],
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                bottom: widget.reservedBottom,
                              ),
                              child: RichAttributionWidget(
                                attributions: [
                                  TextSourceAttribution(
                                    'OpenStreetMap contributors',
                                    onTap: () => launchUrl(
                                      Uri.parse(
                                        'https://www.openstreetmap.org/copyright',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      if (_useGoogle)
                        Positioned(
                          left: 8,
                          bottom: widget.reservedBottom + 32,
                          child: Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              onTap: () => setState(() {
                                _satellite = !_satellite;
                              }),
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: AppText(
                                  _satellite ? 'Street map' : 'Satellite view',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: _green,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (_useGoogle && _googleSlow)
                        Positioned(
                          left: 8,
                          right: 8,
                          top: 100,
                          child: Material(
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: AppText(
                                      widget.googleOnly
                                          ? 'Map blank? Check your internet connection.'
                                          : 'Map blank? Check internet, or use OpenStreetMap.',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => setState(() {
                                      _googleSlow = false;
                                    }),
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
              ),
            ),
          ],
        );
}

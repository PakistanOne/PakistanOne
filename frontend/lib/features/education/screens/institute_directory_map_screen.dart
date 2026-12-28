import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/institutes_service.dart';
import '../widgets/education_view_switch.dart';
import 'institute_detail_screen.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class InstituteDirectoryMapScreen extends StatefulWidget {
  const InstituteDirectoryMapScreen({
    super.key,
    required this.title,
    required this.studyIcon,
    required this.institutes,
    this.position,
    this.showDashboardSwitch = false,
  });

  final String title;
  final IconData studyIcon;
  final List<Institute> institutes;
  final Position? position;
  final bool showDashboardSwitch;

  @override
  State<InstituteDirectoryMapScreen> createState() =>
      _InstituteDirectoryMapScreenState();
}

class _InstituteDirectoryMapScreenState
    extends State<InstituteDirectoryMapScreen> {
  static const _green = Color(0xFF006B3C);
  static const _pale = Color(0xFFE8F5ED);
  GoogleMapController? _map;
  Institute? _selected;
  BitmapDescriptor? _studyMarker;
  late final _institutes = widget.institutes
      .where(
        (institute) =>
            institute.hasValidLocation &&
            institute.latitude.abs() <= 90 &&
            institute.longitude.abs() <= 180,
      )
      .toList();

  LatLng _point(Institute institute) =>
      LatLng(institute.latitude, institute.longitude);

  LatLng? get _userPoint {
    final location = widget.position;
    return location == null
        ? null
        : LatLng(location.latitude, location.longitude);
  }

  @override
  void initState() {
    super.initState();
    _drawStudyMarker();
  }

  Future<void> _drawStudyMarker() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const center = Offset(36, 33);
    final edge = Paint()..color = Colors.white;
    final fill = Paint()..color = _green;
    canvas.drawCircle(center, 31, edge);
    canvas.drawCircle(center, 28, fill);
    final glyph = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(widget.studyIcon.codePoint),
        style: TextStyle(
          fontFamily: widget.studyIcon.fontFamily,
          package: widget.studyIcon.fontPackage,
          fontSize: 32,
          color: Colors.white,
        ),
      ),
    )..layout();
    glyph.paint(canvas, center - Offset(glyph.width / 2, glyph.height / 2));
    glyph.dispose();

    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(72, 66);
      try {
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        if (mounted && bytes != null) {
          setState(
            () => _studyMarker = BitmapDescriptor.bytes(
              bytes.buffer.asUint8List(),
              imagePixelRatio: 2,
            ),
          );
        }
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  Future<void> _fitInstitutes() async {
    final map = _map;
    if (map == null || _institutes.isEmpty) return;
    final points = _institutes.map(_point).toSet();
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
        38,
      ),
    );
  }

  void _select(Institute institute, {bool zoom = false}) {
    setState(() => _selected = institute);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _selected != institute) return;
      final point = _point(institute);
      _map?.animateCamera(
        zoom
            ? CameraUpdate.newLatLngZoom(point, 15)
            : CameraUpdate.newLatLng(point),
      );
    });
  }

  void _openDetails(Institute institute) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InstituteDetailScreen(institute: institute),
      ),
    );
  }

  Future<void> _openDirections(Institute institute) async {
    final url = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${institute.latitude},${institute.longitude}',
    });
    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Provide feedback below if the link cannot open.
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText('Could not open Google Maps directions.'),
        ),
      );
    }
  }

  Widget _thumbnail(Institute institute) {
    final fallback = ColoredBox(
      color: _pale,
      child: Icon(widget.studyIcon, size: 20, color: _green),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox.square(
        dimension: 40,
        child: institute.imageUrl.trim().isEmpty
            ? fallback
            : Image.network(
                institute.imageUrl,
                fit: BoxFit.cover,
                cacheWidth: 120,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }

  Widget _preview(Institute institute) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surface,
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _pale),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _thumbnail(institute),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        institute.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          height: 1.15,
                        ),
                      ),
                      if (institute.city.isNotEmpty)
                        AppText(
                          institute.city,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close preview'.tr(context),
                  onPressed: () => setState(() => _selected = null),
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 6,
              children: [
                TextButton.icon(
                  onPressed: () => _openDirections(institute),
                  icon: const Icon(Icons.directions_outlined, size: 17),
                  label: const AppText('Directions'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _green),
                  onPressed: () => _openDetails(institute),
                  child: const AppText('Details'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final supported =
        kIsWeb ||
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    final selected = _selected;
    final location = _userPoint;
    return Scaffold(
      appBar: AppBar(
        title: AppText('${widget.title} Map'),
        backgroundColor: _green,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.showDashboardSwitch) ...[
              const SizedBox(height: 16),
              EducationViewSwitch(
                mapSelected: true,
                onSwitch: () => Navigator.pop(context),
              ),
              const SizedBox(height: 12),
            ],
            Expanded(
              child: _institutes.isEmpty
                  ? const Center(
                      child: AppText('No institute locations are available.'),
                    )
                  : Column(
                      children: [
                        if (supported)
                          Expanded(
                            flex: 5,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: GoogleMap(
                                    initialCameraPosition: CameraPosition(
                                      target:
                                          location ?? _point(_institutes.first),
                                      zoom: 12,
                                    ),
                                    onMapCreated: (controller) {
                                      _map = controller;
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                            if (mounted) _fitInstitutes();
                                          });
                                    },
                                    onTap: (_) =>
                                        setState(() => _selected = null),
                                    padding: EdgeInsets.only(
                                      bottom: selected == null ? 0 : 112,
                                    ),
                                    myLocationEnabled: location != null,
                                    myLocationButtonEnabled: false,
                                    zoomControlsEnabled: false,
                                    mapToolbarEnabled: false,
                                    markers: {
                                      for (final institute in _institutes)
                                        Marker(
                                          markerId: MarkerId(institute.id),
                                          position: _point(institute),
                                          anchor: const Offset(0.5, 0.5),
                                          icon:
                                              _studyMarker ??
                                              BitmapDescriptor.defaultMarkerWithHue(
                                                BitmapDescriptor.hueGreen,
                                              ),

                                          consumeTapEvents: true,
                                          zIndexInt: institute == selected
                                              ? 1
                                              : 0,
                                          onTap: () => _select(institute),
                                        ),
                                    },
                                  ),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Card(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'Show all institutes'.tr(context),
                                          icon: const Icon(
                                            Icons.zoom_out_map,
                                            color: _green,
                                          ),
                                          onPressed: () {
                                            setState(() => _selected = null);
                                            WidgetsBinding.instance
                                                .addPostFrameCallback((_) {
                                                  if (mounted) _fitInstitutes();
                                                });
                                          },
                                        ),
                                        if (location != null)
                                          IconButton(
                                            tooltip: 'My location'.tr(context),
                                            icon: const Icon(
                                              Icons.my_location,
                                              color: _green,
                                            ),
                                            onPressed: () =>
                                                _map?.animateCamera(
                                                  CameraUpdate.newLatLngZoom(
                                                    location,
                                                    15,
                                                  ),
                                                ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (selected != null)
                                  Positioned(
                                    bottom: 10,
                                    left: 10,
                                    right: 10,
                                    child: _preview(selected),
                                  ),
                              ],
                            ),
                          ),
                        if (!supported)
                          const Padding(
                            padding: EdgeInsets.all(12),
                            child: AppText(
                              'Google Maps is unavailable on this device.',
                            ),
                          ),
                        Expanded(
                          flex: 4,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            itemCount: _institutes.length,
                            itemBuilder: (context, index) {
                              final institute = _institutes[index];
                              final isSelected = institute == selected;
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                elevation: 0,
                                color: isSelected
                                    ? _pale
                                    : const Color(0xFFF3F8F5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side: BorderSide(
                                    color: isSelected
                                        ? _green
                                        : const Color(0xFFDCE9E1),
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  leading: _thumbnail(institute),
                                  selected: isSelected,
                                  selectedColor: _green,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  title: AppText(
                                    institute.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: institute.city.isEmpty
                                      ? null
                                      : AppText(institute.city),
                                  trailing: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: isSelected
                                        ? _green
                                        : _pale,
                                    foregroundColor: isSelected
                                        ? Colors.white
                                        : _green,
                                    child: Icon(
                                      supported
                                          ? Icons.location_on_outlined
                                          : Icons.chevron_right,
                                      size: 18,
                                    ),
                                  ),
                                  onTap: supported
                                      ? () => _select(institute, zoom: true)
                                      : () => _openDetails(institute),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

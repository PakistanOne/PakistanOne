import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:pakistanone/features/alerts/screens/alert_create_screen.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/models/community_alert.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/widgets/alert_category.dart';
import 'package:pakistanone/features/alerts/screens/alerts_activity.dart';
import 'package:pakistanone/features/placeholder_modules/screens/module_service_nav.dart';

enum _View { home, map, list, feed, activity }

class AlertsBrowseScreen extends StatefulWidget {
  const AlertsBrowseScreen({super.key});

  @override
  State<AlertsBrowseScreen> createState() => _AlertsBrowseScreenState();
}

class _AlertsBrowseScreenState extends State<AlertsBrowseScreen> {
  static const _abbottabad = LatLng(34.1688, 73.2215);
  final _api = const AlertsApi();
  final _search = TextEditingController();
  maps.GoogleMapController? _map;
  final _pinIcons = <String, maps.BitmapDescriptor>{};
  _View _view = _View.home;
  LatLng _center = _abbottabad;
  LatLng? _viewer;
  LatLng? _searchCenter = _abbottabad;
  double _zoom = 12;
  String? _bounds, _category, _cursor, _error;
  bool _loading = true, _locating = false;
  List<CommunityAlert> _alerts = [];
  CommunityAlert? _selected;
  Timer? _debounce;
  int _request = 0;
  bool get _feed => _view == _View.feed;

  @override
  void initState() {
    super.initState();
    _preparePins();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _map?.dispose();
    super.dispose();
  }

  Future<void> _load({bool more = false}) async {
    final generation = ++_request;
    setState(() {
      _loading = true;
      _error = null;
      if (!more) {
        _selected = null;
        _cursor = null;
        _alerts = [];
      }
    });
    try {
      final result = await _api.nearby(
        viewer: _viewer,
        bounds: _feed ? null : _bounds,
        center: _feed ? null : _searchCenter,
        category: _category,
        query: _search.text,
        cursor: more ? _cursor : null,
        feed: _feed,
      );
      if (!mounted || generation != _request) return;
      setState(() {
        _alerts = [..._alerts, ...result.alerts];
        _cursor = result.nextCursor;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || generation != _request) return;
      setState(() {
        _error = alertsError(error);
        _loading = false;
      });
    }
  }

  void _switch(_View view) {
    if (view == _view) return;
    final reload = _feed != (view == _View.feed);
    setState(() => _view = view);
    if (reload) {
      _debounce?.cancel();
      _load();
    }
  }

  void _scheduleLoad() {
    _debounce?.cancel();
    // Invalidate results already in flight for the previous area or search.
    _request++;
    _debounce = Timer(const Duration(milliseconds: 350), _load);
  }

  void _positionChanged(maps.CameraPosition camera) {
    _center = LatLng(camera.target.latitude, camera.target.longitude);
    _zoom = camera.zoom;
  }

  void _mapIdle() async {
    if (_view != _View.map || _map == null) return;
    final bounds = await _map!.getVisibleRegion();
    if (!mounted) return;
    final value = [
      bounds.southwest.latitude,
      bounds.southwest.longitude,
      bounds.northeast.latitude,
      bounds.northeast.longitude,
    ].map((value) => value.toStringAsFixed(5)).join(',');
    if (_bounds == value) return;
    _bounds = value;
    _searchCenter = null;
    _scheduleLoad();
  }

  Future<void> _locate() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final preferences = await _api.request('/preferences', {});
      if (preferences['data']['locationEnabled'] != true) {
        throw const AlertsApiException(
          'Nearby location is off in Alerts Settings.',
        );
      }
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const AlertsApiException(
          'Location is off. You can still browse the list.',
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        throw const AlertsApiException(
          'Location access is unavailable. You can still browse the list.',
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (!mounted) return;
      final point = LatLng(position.latitude, position.longitude);
      _debounce?.cancel();
      setState(() {
        _viewer = point;
        _searchCenter = point;
        _bounds = null;
        _center = point;
      });
      if (_view == _View.map) {
        _map?.animateCamera(
          maps.CameraUpdate.newLatLngZoom(
            maps.LatLng(point.latitude, point.longitude),
            13,
          ),
        );
      }
      _load();
    } catch (error) {
      if (!mounted) return;
      // A failed location request can mean permission was revoked after a fix.
      if (_viewer != null) {
        _debounce?.cancel();
        setState(() => _viewer = null);
        unawaited(_load());
      }
      final message = error is AlertsApiException
          ? error.message
          : 'Could not get your location. The list is still available.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _open(String id) => Navigator.pushNamed(
    context,
    RouteNames.alertDetails,
    arguments: AlertDetailsArguments(id, viewer: _viewer),
  );

  Future<void> _create() async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AlertCreateScreen(viewer: _viewer)),
    );
    if (mounted && submitted == true && _view == _View.activity) {
      setState(() => _activityVersion++);
    }
  }

  int _activityVersion = 0;

  Widget _row(CommunityAlert alert) {
    final color = alertCategoryColor(alert.category);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: .10),
        child: Icon(alertCategoryIcon(alert.category), color: color),
      ),
      title: Text(
        alert.title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        alert.locationLabel?.isNotEmpty == true
            ? alert.locationLabel!
            : alertCategoryLabel(alert.category),
      ),
      trailing: alert.distanceKm == null
          ? const Icon(Icons.chevron_right)
          : Text(
              '${alert.distanceKm!.toStringAsFixed(1)} km',
              style: const TextStyle(color: AppColors.primary),
            ),
      onTap: () => _open(alert.id),
    );
  }

  Widget _results({bool preview = false}) {
    if (_error != null && _alerts.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(_error!, textAlign: TextAlign.center),
              ),
              TextButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry loading alerts'),
              ),
            ],
          ),
        ),
      );
    }
    if (_loading && _alerts.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading alerts'),
      );
    }
    if (_alerts.isEmpty) {
      return const Center(child: Text('No alerts match these filters.'));
    }
    final rows = preview ? _alerts.take(5) : _alerts;
    return ListView(
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        for (final alert in rows)
          if (_feed)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Text(
                      alertCategoryLabel(alert.category),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: alertCategoryColor(alert.category),
                      ),
                    ),
                  ),
                  _row(alert),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Text(
                      alert.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            )
          else
            _row(alert),
        if (!preview && _cursor != null)
          Center(
            child: TextButton(
              onPressed: _loading ? null : () => _load(more: true),
              child: Text(
                _loading
                    ? 'Loading…'
                    : _error == null
                    ? 'Load more'
                    : 'Retry loading more',
              ),
            ),
          ),
      ],
    );
  }

  Widget _filters() => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderColor),
          ),
          child: Row(
            children: [
              const Icon(Icons.search, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _search,
                  onChanged: (_) {
                    _scheduleLoad();
                    setState(() {});
                  },
                  maxLength: 100,
                  decoration: const InputDecoration(
                    counterText: '',
                    hintText: 'Search alerts, locations or keywords',
                    border: InputBorder.none,
                    filled: false,
                  ),
                ),
              ),
              if (_search.text.isNotEmpty)
                IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    _search.clear();
                    _scheduleLoad();
                    setState(() {});
                  },
                ),
            ],
          ),
        ),
      ),
      SizedBox(
        height: 54,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          scrollDirection: Axis.horizontal,
          children: [
            for (final category in <String?, String>{
              null: 'All',
              ...alertCategories,
            }.entries)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(category.value),
                  selected: _category == category.key,
                  backgroundColor: AppColors.lightGreenBackground,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: _category == category.key
                        ? Colors.white
                        : AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                  side: const BorderSide(color: AppColors.borderColor),
                  elevation: 2,
                  shadowColor: AppColors.shadowColor,
                  onSelected: (_) {
                    _debounce?.cancel();
                    setState(() => _category = category.key);
                    _load();
                  },
                ),
              ),
          ],
        ),
      ),
    ],
  );

  Future<void> _preparePins() async {
    for (final category
        in alertCategories.keys.expand((key) => key.split(',')).toSet()) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final paint = Paint()..color = alertCategoryColor(category);
      canvas.drawCircle(const Offset(28, 28), 25, paint);
      canvas.drawCircle(
        const Offset(28, 28),
        25,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      final icon = alertCategoryIcon(category);
      final painter = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: 27,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        Offset(28 - painter.width / 2, 28 - painter.height / 2),
      );
      final image = await recorder.endRecording().toImage(56, 56);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (!mounted || bytes == null) return;
      _pinIcons[category] = maps.BitmapDescriptor.bytes(
        bytes.buffer.asUint8List(),
      );
    }
    if (mounted) setState(() {});
  }

  Widget _mapPane() => Stack(
    children: [
      maps.GoogleMap(
        initialCameraPosition: maps.CameraPosition(
          target: maps.LatLng(_center.latitude, _center.longitude),
          zoom: _zoom,
        ),
        onMapCreated: (controller) => _map = controller,
        onCameraMove: _positionChanged,
        onCameraIdle: _mapIdle,
        onTap: (_) => setState(() => _selected = null),
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
        padding: const EdgeInsets.only(bottom: 90),
        markers: {
          for (final alert in _alerts)
            if (alert.point case final point?)
              maps.Marker(
                markerId: maps.MarkerId(alert.id),
                position: maps.LatLng(point.latitude, point.longitude),
                icon:
                    _pinIcons[alert.category] ??
                    maps.BitmapDescriptor.defaultMarkerWithHue(
                      HSVColor.fromColor(
                        alertCategoryColor(alert.category),
                      ).hue,
                    ),
                onTap: () => setState(() => _selected = alert),
              ),
        },
      ),
      Positioned(
        right: 12,
        bottom: 24,
        child: FloatingActionButton.small(
          heroTag: null,
          tooltip: 'Use my location',
          onPressed: _locating ? null : _locate,
          child: _locating
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location),
        ),
      ),
    ],
  );

  Widget _viewSwitch() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
    child: Row(
      children: [
        for (final entry in [
          (_View.home, 'Dashboard', Icons.dashboard_outlined),
          (_View.map, 'Map', Icons.map_outlined),
        ])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Material(
                color: _view == entry.$1
                    ? AppColors.lightGreenBackground
                    : Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _switch(entry.$1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _view == entry.$1
                            ? AppColors.primaryLight
                            : AppColors.borderColor,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadowColor,
                          blurRadius: 12,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(entry.$3, color: AppColors.primary, size: 19),
                        const SizedBox(width: 7),
                        Text(
                          entry.$2,
                          style: const TextStyle(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _overview() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Card(
        color: AppColors.primary,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Alert, Report and Stay Safe',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.tonalIcon(
            onPressed: () =>
                Navigator.pushNamed(context, RouteNames.emergencySos),
            icon: const Icon(Icons.sos),
            label: const Text('Emergency SOS'),
          ),
          FilledButton.tonalIcon(
            onPressed: () =>
                Navigator.pushNamed(context, RouteNames.emergencyContacts),
            icon: const Icon(Icons.contacts_outlined),
            label: const Text('Emergency Contacts'),
          ),
          FilledButton.tonalIcon(
            onPressed: _create,
            icon: const Icon(Icons.add),
            label: const Text('Create Alert'),
          ),
          FilledButton.tonalIcon(
            onPressed: () => _switch(_View.list),
            icon: const Icon(Icons.map_outlined),
            label: const Text('Nearby Alerts'),
          ),
          FilledButton.tonalIcon(
            onPressed: () => _switch(_View.feed),
            icon: const Icon(Icons.campaign_outlined),
            label: const Text('Announcements'),
          ),
          FilledButton.tonalIcon(
            onPressed: () => _switch(_View.activity),
            icon: const Icon(Icons.history),
            label: const Text('My Activity'),
          ),
        ],
      ),
      const Divider(),
      Text('Recent Alerts', style: Theme.of(context).textTheme.titleLarge),
      if (_loading) const LinearProgressIndicator(),
      if (_error != null) TextButton(onPressed: _load, child: Text(_error!)),
      if (!_loading && _error == null && _alerts.isEmpty)
        const ListTile(title: Text('No recent alerts in this view.')),
      for (final alert in _alerts.take(3)) _row(alert),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final title = switch (_view) {
      _View.home => 'Alerts & Security',
      _View.map => 'Map',
      _View.list => 'Nearby Alerts',
      _View.feed => 'Announcements',
      _View.activity => 'My Activity',
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if ((_view == _View.map || _view == _View.list) &&
              (_bounds != null || (_searchCenter != null && _viewer == null)))
            IconButton(
              tooltip: 'Clear map area filter',
              onPressed: () {
                _debounce?.cancel();
                setState(() {
                  _bounds = null;
                  _searchCenter = null;
                });
                _load();
              },
              icon: const Icon(Icons.filter_alt_off_outlined),
            ),
          if (_view == _View.list)
            IconButton(
              tooltip: 'Use my location',
              onPressed: _locating ? null : _locate,
              icon: const Icon(Icons.my_location),
            ),
          if (_view == _View.map || _view == _View.list)
            IconButton(
              tooltip: _view == _View.map ? 'Show list' : 'Show map',
              onPressed: () =>
                  _switch(_view == _View.map ? _View.list : _View.map),
              icon: Icon(
                _view == _View.map ? Icons.view_list : Icons.map_outlined,
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          const ModuleServiceNav(
            selected: 'Alerts & Safety',
            accent: AppColors.primary,
          ),
          if (_view == _View.home || _view == _View.map) _viewSwitch(),
          Expanded(
            child: switch (_view) {
              _View.home => _overview(),
              _View.activity => AlertsActivity(
                key: ValueKey(_activityVersion),
                viewer: _viewer,
              ),
              _ => Column(
                children: [
                  _filters(),
                  if (_view == _View.map) ...[
                    Expanded(
                      child: Stack(
                        children: [
                          _mapPane(),
                          DraggableScrollableSheet(
                            initialChildSize: .27,
                            minChildSize: .13,
                            maxChildSize: .8,
                            builder: (context, controller) => Material(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(20),
                              ),
                              elevation: 8,
                              clipBehavior: Clip.antiAlias,
                              child: ListView(
                                controller: controller,
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  8,
                                  16,
                                  16,
                                ),
                                children: [
                                  Center(
                                    child: Container(
                                      width: 38,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: AppColors.borderColor,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (_selected case final alert?)
                                    Card(
                                      color: AppColors.lightGreenBackground,
                                      child: Column(
                                        children: [
                                          _row(alert),
                                          Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                              16,
                                              0,
                                              16,
                                              10,
                                            ),
                                            child: Text(
                                              alert.description,
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  Text(
                                    'Nearby Alerts',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  if (_loading) const LinearProgressIndicator(),
                                  if (_error != null)
                                    TextButton(
                                      onPressed: _load,
                                      child: Text(_error!),
                                    ),
                                  if (!_loading &&
                                      _error == null &&
                                      _alerts.isEmpty)
                                    const ListTile(
                                      title: Text(
                                        'No alerts in this area yet.',
                                      ),
                                    ),
                                  for (final alert in _alerts)
                                    Card(
                                      color: AppColors.lightGreenBackground,
                                      margin: const EdgeInsets.only(top: 8),
                                      child: _row(alert),
                                    ),
                                  if (_cursor != null)
                                    TextButton(
                                      onPressed: _loading
                                          ? null
                                          : () => _load(more: true),
                                      child: const Text('Load more'),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    if (_viewer == null)
                      const ListTile(
                        dense: true,
                        title: Text(
                          'Public alerts. Use your location to include nearby-only posts.',
                        ),
                      ),
                    Expanded(child: _results()),
                  ],
                ],
              ),
            },
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        indicatorColor: AppColors.lightGreenBackground,
        selectedIndex: switch (_view) {
          _View.home => 0,
          _View.feed => 3,
          _View.activity => 0,
          _ => 1,
        },
        onDestinationSelected: (index) {
          if (index == 2) {
            _create();
            return;
          }
          if (index == 4) {
            _openProfile();
            return;
          }
          _switch(
            [
              _View.home,
              _view == _View.list ? _View.list : _View.map,
              _View.home,
              _View.feed,
              _View.activity,
            ][index],
          );
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Map'),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            label: 'Create',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            label: 'Announcements',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Future<void> _openProfile() async {
    await Navigator.pushNamed(context, RouteNames.alertsProfile);
    if (!mounted || _viewer == null) return;
    try {
      final preferences = await _api.request('/preferences', {});
      if (mounted && preferences['data']['locationEnabled'] != true) {
        setState(() => _viewer = null);
        await _load();
      }
    } catch (_) {
      // Leave the current view usable during a temporary network failure.
    }
  }
}

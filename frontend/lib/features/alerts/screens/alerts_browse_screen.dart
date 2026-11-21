import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pakistanone/features/alerts/screens/alert_create_screen.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/models/community_alert.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/widgets/alert_category.dart';
import 'package:pakistanone/features/alerts/screens/alerts_activity.dart';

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
  final _map = MapController();
  _View _view = _View.map;
  LatLng _center = _abbottabad;
  LatLng? _viewer;
  LatLng? _searchCenter = _abbottabad;
  double _zoom = 12;
  String? _bounds, _category, _cursor, _error;
  bool _loading = true, _locating = false, _tileError = false;
  List<CommunityAlert> _alerts = [];
  CommunityAlert? _selected;
  Timer? _debounce;
  int _request = 0;
  bool get _feed => _view == _View.feed;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _map.dispose();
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

  void _positionChanged(MapCamera camera, bool gesture) {
    _center = camera.center;
    _zoom = camera.zoom;
    if (!gesture) return;
    final bounds = camera.visibleBounds;
    final value = [
      bounds.south,
      bounds.west,
      bounds.north,
      bounds.east,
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
        _tileError = false;
      });
      if (_view == _View.map) _map.move(point, 13);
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
        child: TextField(
          controller: _search,
          onChanged: (_) => _scheduleLoad(),
          maxLength: 100,
          decoration: const InputDecoration(
            counterText: '',
            prefixIcon: Icon(Icons.search),
            hintText: 'Search alerts, locations or keywords',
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

  Widget _mapPane() => Stack(
    children: [
      FlutterMap(
        mapController: _map,
        options: MapOptions(
          initialCenter: _center,
          initialZoom: _zoom,
          minZoom: 4,
          maxZoom: 18,
          onPositionChanged: _positionChanged,
          onTap: (_, _) => setState(() => _selected = null),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.pakistanone',
            errorTileCallback: (_, _, _) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && !_tileError) setState(() => _tileError = true);
              });
            },
          ),
          MarkerLayer(
            markers: [
              for (final alert in _alerts)
                if (alert.point case final point?)
                  Marker(
                    point: point,
                    width: 49,
                    height: 49,
                    child: IconButton.filled(
                      tooltip: alert.title,
                      style: IconButton.styleFrom(
                        backgroundColor: alertCategoryColor(alert.category),
                      ),
                      onPressed: () => setState(() => _selected = alert),
                      icon: Icon(alertCategoryIcon(alert.category)),
                    ),
                  ),
            ],
          ),
          const SimpleAttributionWidget(
            source: Text('© OpenStreetMap contributors'),
          ),
        ],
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
      if (_tileError)
        Positioned(
          top: 4,
          left: 8,
          right: 8,
          child: Card(
            child: ListTile(
              title: const Text('Map tiles are unavailable'),
              trailing: TextButton(
                onPressed: () => _switch(_View.list),
                child: const Text('View list'),
              ),
            ),
          ),
        ),
      if (_selected case final alert?)
        Positioned(
          left: 8,
          right: 68,
          bottom: 20,
          child: Card(child: _row(alert)),
        ),
    ],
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
      body: switch (_view) {
        _View.home => _overview(),
        _View.activity => AlertsActivity(
          key: ValueKey(_activityVersion),
          viewer: _viewer,
        ),
        _ => Column(
          children: [
            _filters(),
            if (_view == _View.map) ...[
              Expanded(flex: 3, child: _mapPane()),
              ListTile(
                title: Semantics(
                  header: true,
                  child: const Text(
                    'Nearby Alerts',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                trailing: TextButton(
                  onPressed: () => _switch(_View.list),
                  child: const Text(
                    'View All',
                    semanticsLabel: 'View all nearby alerts',
                  ),
                ),
              ),
              Expanded(flex: 2, child: _results(preview: true)),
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
      bottomNavigationBar: NavigationBar(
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

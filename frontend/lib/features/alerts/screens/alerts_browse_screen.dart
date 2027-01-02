import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:pakistanone/core/localization/app_localizations.dart';
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'blood_requests_screen.dart';
import 'package:pakistanone/shared/widgets/module_assistant_button.dart';
import 'package:pakistanone/features/alerts/screens/alert_create_screen.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/models/community_alert.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/services/alerts_push.dart';
import 'package:pakistanone/features/alerts/widgets/alert_category.dart';
import 'package:pakistanone/features/alerts/screens/alerts_activity.dart';
import 'package:pakistanone/features/placeholder_modules/screens/module_service_nav.dart';

enum _View { home, map, list, feed, activity }

class AlertsBrowseScreen extends StatefulWidget {
  const AlertsBrowseScreen({super.key});

  @override
  State<AlertsBrowseScreen> createState() => _AlertsBrowseScreenState();
}

class _AlertsBrowseScreenState extends State<AlertsBrowseScreen>
    with WidgetsBindingObserver {
  static const _abbottabad = LatLng(34.1688, 73.2215);
  final _api = const AlertsApi();
  late Future<bool> _pendingReviews = _hasPendingReviews();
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
  bool _showAllRecentAlerts = false;
  List<CommunityAlert> _alerts = [];
  final Map<String, Future<String?>> _recentMediaUrls = {};
  List<CommunityAlert> _selectedPins = const [];
  int _selectedPinIndex = 0;
  Timer? _debounce;
  int _request = 0;
  bool get _feed => _view == _View.feed;

  Future<bool> _hasPendingReviews() async {
    try {
      final result = await _api.request('/verification-network/inbox', {
        'pending': 'true',
        'limit': '1',
      });
      return (result['data'] as List<dynamic>).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> _openSafetyNetwork({bool reviews = false}) async {
    await Navigator.pushNamed(
      context,
      RouteNames.safetyNetwork,
      arguments: reviews,
    );
    if (mounted) _refreshPendingReviews();
  }

  void _refreshPendingReviews() => setState(() {
    _pendingReviews = _hasPendingReviews();
  });

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _preparePins();
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    _search.dispose();
    _map?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        ModalRoute.of(context)?.isCurrent == true) {
      if (_view == _View.home) {
        _refreshPendingReviews();
      }
      if (_view != _View.activity) {
        _debounce?.cancel();
        unawaited(_load());
      }
    }
  }

  Future<void> _load({bool more = false}) async {
    final generation = ++_request;
    setState(() {
      _loading = true;
      _error = null;
      if (!more) {
        _recentMediaUrls.clear();
        _selectedPins = const [];
        _cursor = null;
        _alerts = [];
      }
    });
    try {
      final isFeed = _feed || _view == _View.home;
      final isMap = _view == _View.map;
      var cursor = more ? _cursor : null;
      while (true) {
        final result = await _api.nearby(
          viewer: _viewer,
          bounds: isFeed ? null : _bounds,
          center: isFeed ? null : _searchCenter,
          category: _category,
          query: _search.text,
          cursor: cursor,
          feed: isFeed,
          map: isMap,
          includeOwn: true,
        );
        if (!mounted || generation != _request) return;
        final next = result.nextCursor;
        final expand =
            (isMap || _view == _View.home && _showAllRecentAlerts) &&
            next != null &&
            next != cursor;
        setState(() {
          _alerts = [..._alerts, ...result.alerts];
          _cursor = next;
          _loading = expand;
        });
        if (!expand) break;
        cursor = next;
      }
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
    _debounce?.cancel();
    setState(() => _view = view);
    if (view != _View.activity) {
      _load();
    } else {
      _request++;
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
      unawaited(AlertsPush.refresh(location: point));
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
      ).showSnackBar(SnackBar(content: AppText(message)));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _open(CommunityAlert alert) => Navigator.pushNamed(
    context,
    RouteNames.alertDetails,
    arguments: AlertDetailsArguments(
      alert.id,
      viewer: _viewer,
      ownSubmission: alert.isOwn,
    ),
  );

  Future<void> _create({bool announcement = false}) async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            AlertCreateScreen(viewer: _viewer, openAnnouncement: announcement),
      ),
    );
    if (mounted && submitted == true) {
      _debounce?.cancel();
      _search.clear();
      setState(() {
        _category = null;
        _view = _View.home;
        _showAllRecentAlerts = true;
      });
      _load();
    }
  }

  Widget _row(CommunityAlert alert) {
    final color = alertCategoryColor(alert.category);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: .10),
        child: Icon(alertCategoryIcon(alert.category), color: color),
      ),
      title: AppText(
        alert.title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: AppText(
        alert.locationLabel?.isNotEmpty == true
            ? alert.locationLabel!
            : alertCategoryLabel(alert.category),
      ),
      trailing: alert.distanceKm == null
          ? const Icon(Icons.chevron_right)
          : AppText(
              '${alert.distanceKm!.toStringAsFixed(1)} km',
              style: const TextStyle(color: AppColors.primary),
            ),
      onTap: () => _open(alert),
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
                child: AppText(_error!, textAlign: TextAlign.center),
              ),
              TextButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const AppText('Retry loading alerts'),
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
      return const Center(child: AppText('No alerts match these filters.'));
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
                    child: AppText(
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
                    child: AppText(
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
              child: AppText(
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
                  label: AppText(category.value),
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

  void _closePinPreview() => setState(() => _selectedPins = const []);

  Widget _pinPreview() {
    final alert = _selectedPins[_selectedPinIndex];
    final location = alert.locationLabel;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Card(
            elevation: 6,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 6, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        alertCategoryIcon(alert.category),
                        color: alertCategoryColor(alert.category),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppText(
                          alertCategoryLabel(alert.category),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Close alert preview',
                        onPressed: _closePinPreview,
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => _open(alert),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                alert.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              if (location != null && location.isNotEmpty)
                                AppText(
                                  location,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              AppText(
                                alert.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                  if (_selectedPins.length > 1)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AppText(
                          '${_selectedPinIndex + 1} of ${_selectedPins.length} at this location',
                        ),
                        IconButton(
                          tooltip: 'Previous alert',
                          onPressed: _selectedPinIndex == 0
                              ? null
                              : () => setState(() => _selectedPinIndex--),
                          icon: const Icon(Icons.chevron_left),
                        ),
                        IconButton(
                          tooltip: 'Next alert',
                          onPressed:
                              _selectedPinIndex + 1 == _selectedPins.length
                              ? null
                              : () => setState(() => _selectedPinIndex++),
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _mapPane() {
    final pins = <(double, double), List<CommunityAlert>>{};
    for (final alert in _alerts) {
      if (alert.point case final point?) {
        (pins[(point.latitude, point.longitude)] ??= []).add(alert);
      }
    }
    return Stack(
      children: [
        maps.GoogleMap(
          initialCameraPosition: maps.CameraPosition(
            target: maps.LatLng(_center.latitude, _center.longitude),
            zoom: _zoom,
          ),
          onMapCreated: (controller) => _map = controller,
          onCameraMove: _positionChanged,
          onCameraIdle: _mapIdle,
          onTap: (_) => _closePinPreview(),
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          padding: const EdgeInsets.only(bottom: 90),
          markers: {
            for (final entry in pins.entries)
              maps.Marker(
                markerId: maps.MarkerId('${entry.key.$1},${entry.key.$2}'),
                position: maps.LatLng(entry.key.$1, entry.key.$2),
                icon:
                    _pinIcons[entry.value.first.category] ??
                    maps.BitmapDescriptor.defaultMarkerWithHue(
                      HSVColor.fromColor(
                        alertCategoryColor(entry.value.first.category),
                      ).hue,
                    ),
                consumeTapEvents: true,
                onTap: () => setState(() {
                  _selectedPins = entry.value;
                  _selectedPinIndex = 0;
                }),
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
  }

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
                        AppText(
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

  void _toggleRecentAlerts() {
    setState(() => _showAllRecentAlerts = !_showAllRecentAlerts);
    if (_showAllRecentAlerts && !_loading && _cursor != null) {
      _load(more: true);
    }
  }

  Widget _homeBanner({required bool footer}) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: SizedBox(
      height: footer ? 132 : 154,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/dashboard/pakistan_civic.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color(0xFF00583D).withValues(alpha: .97),
                  const Color(0xFF006B48).withValues(alpha: .72),
                  Colors.black.withValues(alpha: .08),
                ],
                stops: const [0, .55, 1],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: footer
                ? Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            SizedBox(height: 4),
                            AppText(
                              'Safety Network',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            AppText(
                              'Choose trusted contacts and review alerts together.',
                              maxLines: 2,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      CircleAvatar(
                        radius: 23,
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        child: IconButton(
                          tooltip: 'Open Safety Network',
                          onPressed: _openSafetyNetwork,
                          icon: const Icon(Icons.arrow_forward_rounded),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: const [
                      _SafetyBadge(label: 'A SAFER PAKISTAN'),
                      SizedBox(height: 12),
                      AppText(
                        'Alert, Report\nand Stay Safe',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          height: 1.08,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 7),
                      AppText(
                        'Report incidents, get real-time alerts\nand help your community.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
          ),
          if (!footer)
            Positioned(
              top: 14,
              right: 14,
              child: Material(
                color: Colors.white.withValues(alpha: .25),
                borderRadius: BorderRadius.circular(14),
                child: IconButton(
                  tooltip: 'My activity',
                  onPressed: () => _switch(_View.activity),
                  color: Colors.white,
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _homeSearch() => Container(
    height: 40,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE5EBE7)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x10000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Row(
      children: [
        const Icon(Icons.search_rounded, color: Color(0xFF006B48), size: 21),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: _search,
            onChanged: (_) {
              _scheduleLoad();
              setState(() {});
            },
            onSubmitted: (_) {
              _debounce?.cancel();
              _load();
            },
            decoration: const InputDecoration(
              hintText: 'Search alerts, locations or keywords',
              hintStyle: TextStyle(color: Color(0xFF9AA49E), fontSize: 14),
              border: InputBorder.none,
              isDense: true,
              filled: false,
            ),
          ),
        ),
        if (_search.text.isNotEmpty)
          IconButton(
            tooltip: 'Clear search',
            onPressed: () {
              _search.clear();
              _scheduleLoad();
              setState(() {});
            },
            icon: const Icon(Icons.close_rounded, size: 19),
          ),
      ],
    ),
  );

  Widget _quickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required VoidCallback onTap,
  }) => Material(
    color: const Color(0xFFEAF6F0),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF7F0),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: iconColor.withValues(alpha: .12)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .028),
              blurRadius: 9,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .76),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF17211C),
                      fontSize: 12.2,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  AppText(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF66716B),
                      fontSize: 10.2,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Future<String?> _recentMediaUrl(CommunityAlert alert) async {
    if (alert.media.isEmpty || alert.media.first['type'] == 'video') {
      return null;
    }
    try {
      final response = await _api.alertRequest(
        AlertDetailsArguments(
          alert.id,
          viewer: _viewer,
          ownSubmission: alert.isOwn,
        ),
        suffix: '/media/0',
      );
      return (response['data'] as Map<String, dynamic>)['url'] as String?;
    } catch (_) {
      return null;
    }
  }

  Widget _recentThumbnail(CommunityAlert alert, Color color) {
    Widget fallback() => Container(
      width: 72,
      height: 56,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(alertCategoryIcon(alert.category), color: color, size: 25),
    );

    if (alert.media.isEmpty || alert.media.first['type'] == 'video') {
      return fallback();
    }
    final future = _recentMediaUrls.putIfAbsent(
      alert.id,
      () => _recentMediaUrl(alert),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 72,
        height: 56,
        child: FutureBuilder<String?>(
          future: future,
          builder: (context, snapshot) {
            final url = snapshot.data;
            if (url == null) return fallback();
            return Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback(),
            );
          },
        ),
      ),
    );
  }

  String _alertAge(DateTime? publishedAt) {
    if (publishedAt == null) return 'Recently';
    final age = DateTime.now().difference(publishedAt);
    if (age.inMinutes < 60) return '${age.inMinutes.clamp(1, 59)}m ago';
    if (age.inHours < 24) return '${age.inHours}h ago';
    if (age.inDays == 1) return '1 day ago';
    return '${age.inDays} days ago';
  }

  Widget _recentAlertCard(CommunityAlert alert) {
    final color = alertCategoryColor(alert.category);
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE7ECE9)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _open(alert),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _recentThumbnail(alert, color),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: AppText(
                              alertCategoryLabel(alert.category),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: color,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        AppText(
                          _alertAge(alert.publishedAt),
                          style: const TextStyle(
                            color: Color(0xFF89928D),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    AppText(
                      alert.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1D2521),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: Color(0xFF87918B),
                          size: 14,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: AppText(
                            alert.locationLabel?.trim().isNotEmpty == true
                                ? alert.locationLabel!.trim()
                                : alert.point == null
                                ? 'Location not provided'
                                : '${alert.point!.latitude.toStringAsFixed(5)}, ${alert.point!.longitude.toStringAsFixed(5)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF7B8580),
                              fontSize: 11,
                            ),
                          ),
                        ),
                        if (alert.distanceKm != null) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.near_me,
                            color: AppColors.primary,
                            size: 12,
                          ),
                          const SizedBox(width: 3),
                          AppText(
                            '${alert.distanceKm!.toStringAsFixed(1)} km',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: Color(0xFF849089)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAllQuickActions() async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          const AppText(
            'Quick Actions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.sos_rounded, color: Color(0xFFC33D51)),
            title: const AppText('Emergency SOS'),
            subtitle: const AppText('Get immediate help'),
            onTap: () {
              Navigator.pop(sheetContext);
              Navigator.pushNamed(context, RouteNames.emergencySos);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.campaign_rounded,
              color: AppColors.primary,
            ),
            title: const AppText('Create Announcement'),
            subtitle: const AppText('Report or inform others'),
            onTap: () {
              Navigator.pop(sheetContext);
              _create(announcement: true);
            },
          ),
          ListTile(
            leading: const Icon(Icons.flag_outlined, color: AppColors.primary),
            title: const AppText('Reports and alert shortcuts'),
            onTap: () {
              Navigator.pop(sheetContext);
              _create();
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.location_on_rounded,
              color: AppColors.primary,
            ),
            title: const AppText('Nearby Alerts'),
            subtitle: const AppText('See alerts around you'),
            onTap: () {
              Navigator.pop(sheetContext);
              _switch(_View.list);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.article_outlined,
              color: AppColors.primary,
            ),
            title: const AppText('My Activity'),
            subtitle: const AppText('View reports and responses'),
            onTap: () {
              Navigator.pop(sheetContext);
              _switch(_View.activity);
            },
          ),
          ListTile(
            leading: const Icon(Icons.phone_rounded, color: AppColors.primary),
            title: const AppText('Emergency Contacts'),
            subtitle: const AppText('Police, 1122 and more'),
            onTap: () {
              Navigator.pop(sheetContext);
              Navigator.pushNamed(context, RouteNames.emergencyContacts);
            },
          ),
        ],
      ),
    );
  }

  Widget _overview() {
    final recentAlerts = [..._alerts]
      ..sort((a, b) {
        final aDate = a.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _homeBanner(footer: false),
        const SizedBox(height: 16),
        _homeSearch(),
        FutureBuilder<bool>(
          future: _pendingReviews,
          builder: (context, snapshot) => snapshot.data == true
              ? Card(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  child: ListTile(
                    leading: const Icon(
                      Icons.fact_check_outlined,
                      color: AppColors.primary,
                    ),
                    title: const AppText('Alerts to review'),
                    subtitle: const AppText(
                      'Someone in your Safety Network published an alert.',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openSafetyNetwork(reviews: true),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            const Expanded(
              child: AppText(
                'Quick Actions',
                style: TextStyle(
                  color: Color(0xFF18211D),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _showAllQuickActions,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryDark,
                backgroundColor: const Color(0xFFEAF6F0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.grid_view_rounded, size: 14),
              label: const AppText('View All'),
            ),
          ],
        ),
        const SizedBox(height: 11),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.62,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _quickActionCard(
              icon: Icons.sos_rounded,
              title: 'Emergency SOS',
              subtitle: 'Get immediate help',
              iconColor: const Color(0xFFC33D51),
              onTap: () =>
                  Navigator.pushNamed(context, RouteNames.emergencySos),
            ),
            _quickActionCard(
              icon: Icons.campaign_rounded,
              title: 'Create Announcement',
              subtitle: 'Report or inform others',
              iconColor: AppColors.primary,
              onTap: () => _create(announcement: true),
            ),
            _quickActionCard(
              icon: Icons.location_on_rounded,
              title: 'Nearby Alerts',
              subtitle: 'See alerts around you',
              iconColor: AppColors.primary,
              onTap: () => _switch(_View.list),
            ),
            _quickActionCard(
              icon: Icons.article_outlined,
              title: 'My Activity',
              subtitle: 'View reports and responses',
              iconColor: AppColors.primary,
              onTap: () => _switch(_View.activity),
            ),
            _quickActionCard(
              icon: Icons.phone_rounded,
              title: 'Emergency Contacts',
              subtitle: 'Police, 1122 and more',
              iconColor: AppColors.primary,
              onTap: () =>
                  Navigator.pushNamed(context, RouteNames.emergencyContacts),
            ),
            _quickActionCard(
              icon: Icons.bloodtype_outlined,
              title: 'Donate Blood',
              subtitle: 'Find or request donors',
              iconColor: const Color(0xFFAD2532),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const BloodRequestsScreen(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(
              child: AppText(
                'Recent Announcements',
                style: TextStyle(
                  color: Color(0xFF18211D),
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _toggleRecentAlerts,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryDark,
                backgroundColor: const Color(0xFFEAF6F0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: Icon(
                _showAllRecentAlerts
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 17,
              ),
              label: AppText(_showAllRecentAlerts ? 'Shrink All' : 'View All'),
            ),
          ],
        ),
        const SizedBox(height: 9),
        if (_loading && _alerts.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 22),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ),
        if (_loading && _alerts.isNotEmpty)
          const LinearProgressIndicator(minHeight: 2),
        if (_error != null && _alerts.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF6F0),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                AppText(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.primaryDark),
                ),
                TextButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const AppText('Try again'),
                ),
              ],
            ),
          ),
        if (_showAllRecentAlerts &&
            !_loading &&
            _error == null &&
            _alerts.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF6F0),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const AppText(
              'No recent announcements yet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF65736B)),
            ),
          ),
        if (_showAllRecentAlerts)
          for (final alert in recentAlerts) _recentAlertCard(alert),
        if (_showAllRecentAlerts && _error != null && _alerts.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: TextButton.icon(
              onPressed: _cursor == null ? null : () => _load(more: true),
              icon: const Icon(Icons.refresh_rounded),
              label: const AppText(
                'Could not load the remaining alerts. Retry',
              ),
            ),
          ),
        const SizedBox(height: 7),
        GestureDetector(
          onTap: _openSafetyNetwork,
          child: _homeBanner(footer: true),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (_view) {
      _View.home => 'Alerts & Safety',
      _View.map => 'Map',
      _View.list => 'Nearby Alerts',
      _View.feed => 'Announcements',
      _View.activity => 'My Activity',
    };
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: AppText(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (_view == _View.home) const SizedBox(width: 8),
            if (_view == _View.home)
              const ModuleAssistantButton(
                module: 'alerts',
                title: 'Alerts AI Assistant',
                greeting:
                    'Ask about public community announcements or general safety information.',
                hint: 'Ask about alerts or safety...',
              ),
          ],
        ),
        backgroundColor: _view == _View.home ? Colors.white : AppColors.primary,
        foregroundColor: _view == _View.home ? AppColors.primary : Colors.white,
        actions: [
          if (_view != _View.activity)
            IconButton(
              tooltip: 'Refresh alerts',
              onPressed: _loading
                  ? null
                  : () {
                      _debounce?.cancel();
                      if (_view == _View.home) {
                        _refreshPendingReviews();
                      }
                      _load();
                    },
              icon: const Icon(Icons.refresh_rounded),
            ),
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
              _View.activity => AlertsActivity(viewer: _viewer),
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
                                  AppText(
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
                                      child: AppText(_error!),
                                    ),
                                  if (!_loading &&
                                      _error == null &&
                                      _alerts.isEmpty)
                                    const ListTile(
                                      title: AppText(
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
                                      child: const AppText('Load more'),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          if (_selectedPins.isNotEmpty)
                            Positioned(
                              top: 8,
                              left: 0,
                              right: 0,
                              child: _pinPreview(),
                            ),
                        ],
                      ),
                    ),
                  ] else ...[
                    if (_viewer == null)
                      const ListTile(
                        dense: true,
                        title: AppText(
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
      bottomNavigationBar: _view == _View.home ? null : _bottomNav(context),
    );
  }

  Widget _bottomNav(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final translate = AppLocalizations.of(context).translate;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: states.contains(WidgetState.selected)
                  ? colors.primary
                  : colors.onSurfaceVariant,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? colors.primary
                  : colors.onSurfaceVariant,
              size: 22,
            ),
          ),
        ),
        child: NavigationBar(
          height: 66,
          backgroundColor: Colors.transparent,
          indicatorColor: colors.primary.withValues(alpha: .13),
          selectedIndex: switch (_view) {
            _View.home => 0,
            _View.feed => 3,
            _View.activity => 0,
            _ => 1,
          },
          onDestinationSelected: (index) {
            if (index == 2) {
              _create(announcement: true);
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
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: translate('Home'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.map_outlined),
              selectedIcon: const Icon(Icons.map_rounded),
              label: translate('Map'),
            ),
            NavigationDestination(
              icon: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  child: Icon(Icons.add_rounded, color: colors.onPrimary),
                ),
              ),
              label: translate('Create'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.campaign_outlined),
              selectedIcon: const Icon(Icons.campaign_rounded),
              label: translate('Announcement'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              label: translate('Profile'),
            ),
          ],
        ),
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

class _SafetyBadge extends StatelessWidget {
  const _SafetyBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .18),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withValues(alpha: .24)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.shield_outlined, color: Colors.white, size: 13),
        const SizedBox(width: 6),
        AppText(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: .55,
          ),
        ),
      ],
    ),
  );
}

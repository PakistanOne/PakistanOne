import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

import 'bill_categories.dart';
import 'bills_view_switch.dart';
import 'finance_api.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class PaymentHelpScreen extends StatefulWidget {
  final int initialTab;
  final bool showDashboardSwitch;
  const PaymentHelpScreen({
    super.key,
    this.initialTab = 0,
    this.showDashboardSwitch = false,
  });

  @override
  State<PaymentHelpScreen> createState() => _PaymentHelpScreenState();
}

class _PaymentHelpScreenState extends State<PaymentHelpScreen>
    with SingleTickerProviderStateMixin {
  static const _abbottabad = maps.LatLng(34.1688, 73.2215);
  // OpenStreetMap building locations. Bill acceptance is confirmed at the counter.
  static const _listedPlaces = <Map<String, dynamic>>[
    {
      'id': 'way/304394525',
      'name': 'Abbottabad GPO',
      'address': 'Cantt area, Abbottabad',
      'latitude': 34.149,
      'longitude': 73.21266,
      'kind': 'post',
    },
    {
      'id': 'way/305907202',
      'name': 'National Bank of Pakistan, City Branch',
      'address': 'Cantonment Plaza Road, Abbottabad',
      'latitude': 34.14927,
      'longitude': 73.21232,
      'kind': 'bank',
    },
    {
      'id': 'way/307610568',
      'name': 'Bank Alfalah, Main Branch',
      'address': 'Karakoram Highway, Jhangi, Abbottabad',
      'latitude': 34.18381,
      'longitude': 73.23158,
      'kind': 'bank',
    },
  ];
  static const _kinds = <String, (String, Color, double)>{
    'center': (
      'Bill centers',
      Color(0xFF9A5670),
      maps.BitmapDescriptor.hueRose,
    ),
    'bank': ('Banks', Color(0xFF4669A6), maps.BitmapDescriptor.hueAzure),
    'post': (
      'Post offices',
      Color(0xFF7255A3),
      maps.BitmapDescriptor.hueViolet,
    ),
    'wallet': (
      'Wallet agents',
      Color(0xFF087A60),
      maps.BitmapDescriptor.hueGreen,
    ),
  };

  final FinanceApi _api = FinanceApi();
  late final TabController _tabs;
  maps.GoogleMapController? _map;
  maps.LatLng _center = _abbottabad;
  maps.LatLng? _location;
  List<Map<String, dynamic>> _places = _listedPlaces;
  Map<String, dynamic>? _selected;
  String _billCategory = 'All';
  String _placeKind = 'all';
  String? _error;
  bool _requested = false;
  bool _loading = false;
  bool _showSearch = false;
  DateTime? _placesFetchedAt;
  bool _savedPlaces = false;
  bool _usingListedPlaces = true;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    _tabs.addListener(() {
      if (_tabs.index == 1 && !_requested) _refreshPlaces();
    });
    if (widget.initialTab == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _refreshPlaces();
      });
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    _map?.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _placesNear(
    List<Map<String, dynamic>> places,
    maps.LatLng center,
  ) => places.where((place) {
    final latitude = place['latitude'];
    final longitude = place['longitude'];
    return latitude is num &&
        longitude is num &&
        latitude.isFinite &&
        longitude.isFinite &&
        Geolocator.distanceBetween(
              center.latitude,
              center.longitude,
              latitude.toDouble(),
              longitude.toDouble(),
            ) <=
            7000;
  }).toList();

  Future<void> _refreshPlaces({maps.LatLng? target}) async {
    if (_loading) return;
    final center = target ?? _center;
    final listed = _placesNear(_listedPlaces, center);
    final previous = _placesNear(_places, center);
    _requested = true;
    setState(() {
      _loading = true;
      _error = null;
      _selected = null;
      _places = previous.isNotEmpty && !_usingListedPlaces ? previous : listed;
      if (previous.isEmpty || _usingListedPlaces) {
        _placesFetchedAt = null;
        _savedPlaces = false;
        _usingListedPlaces = listed.isNotEmpty;
      }
    });
    try {
      final result = await _api.paymentPlaces(
        center.latitude,
        center.longitude,
      );
      if (mounted) {
        final live = _placesNear(
          (result['places'] as List).whereType<Map<String, dynamic>>().toList(),
          center,
        );
        setState(() {
          _places = live.isNotEmpty ? live : listed;
          _usingListedPlaces = live.isEmpty && listed.isNotEmpty;
          _placesFetchedAt = live.isEmpty
              ? null
              : DateTime.tryParse(
                  result['fetchedAt']?.toString() ?? '',
                )?.toLocal();
          _savedPlaces = live.isNotEmpty && result['cached'] == true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          // Saved/listed pins remain useful when the optional nearby-place
          // refresh cannot be reached. Only show an empty-state message when
          // there is genuinely nothing to display in the current area.
          _error = _places.isEmpty
              ? 'No saved payment locations are listed in this area.'
              : null;
          _savedPlaces = _places.isNotEmpty && !_usingListedPlaces;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Turn on location services to recenter the map.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        throw Exception('Allow location access to recenter the map.');
      }
      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      final target = maps.LatLng(position.latitude, position.longitude);
      _center = target;
      setState(() => _location = target);
      await _map?.animateCamera(maps.CameraUpdate.newLatLngZoom(target, 13));
      if (mounted) await _refreshPlaces(target: target);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    }
  }

  Future<void> _openGuide(String url) async {
    if (!await launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        ) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Could not open the official page.')),
      );
    }
  }

  Color _color(String kind) => _kinds[kind]?.$2 ?? AppColors.primary;

  void _selectPlace(Map<String, dynamic> place) {
    setState(() => _selected = place);
    _map?.animateCamera(
      maps.CameraUpdate.newLatLngZoom(
        maps.LatLng(
          (place['latitude'] as num).toDouble(),
          (place['longitude'] as num).toDouble(),
        ),
        15,
      ),
    );
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                place['name'].toString(),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              AppText(
                (place['address'] as String).isEmpty
                    ? 'Address not listed'
                    : place['address'].toString(),
              ),
              const SizedBox(height: 8),
              AppText(_kinds[place['kind']]?.$1 ?? 'Payment location'),
              const SizedBox(height: 8),
              const AppText(
                'Confirm the location accepts your bill before visiting.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Set<maps.Marker> _markers() => {
    for (final place in _places.where(
      (item) => _placeKind == 'all' || item['kind'] == _placeKind,
    ))
      maps.Marker(
        markerId: maps.MarkerId(place['id'].toString()),
        position: maps.LatLng(
          (place['latitude'] as num).toDouble(),
          (place['longitude'] as num).toDouble(),
        ),
        icon: maps.BitmapDescriptor.defaultMarkerWithHue(
          _kinds[place['kind']]?.$3 ?? 0,
        ),
        consumeTapEvents: true,
        onTap: () => _selectPlace(place),
      ),
    if (_location != null)
      maps.Marker(
        markerId: const maps.MarkerId('my-location'),
        position: _location!,
        infoWindow: const maps.InfoWindow(title: 'Your location'),
      ),
  };

  void _showLegend() => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      title: const AppText('Payment map pins'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entry in _kinds.entries)
            ListTile(
              leading: Icon(Icons.location_on, color: entry.value.$2),
              title: AppText(entry.value.$1),
            ),
          const AppText(
            'These are possible payment locations. Confirm that a place accepts your bill before visiting.',
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const AppText('Close'),
        ),
      ],
    ),
  );

  Widget _guide(String title, String steps, String url) => Card(
    color: AppColors.lightGreenBackground,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          AppText(steps),
          TextButton.icon(
            onPressed: () => _openGuide(url),
            icon: const Icon(Icons.open_in_new),
            label: const AppText('Open official page'),
          ),
        ],
      ),
    ),
  );

  Widget _guides() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const AppText(
        'Use your bill reference with a supported bank or wallet. Confirm the biller and amount there before paying.',
      ),
      const SizedBox(height: 12),
      _guide(
        '1BILL through banking apps',
        'Open Bill Payments or 1BILL in your bank app, enter the bill reference, review the returned amount, and confirm there.',
        'https://1link.net.pk/products-services/bill-payment-service',
      ),
      _guide(
        'JazzCash',
        'Open Bill Payments, select the bill type and provider, enter your reference, review the bill, then confirm in JazzCash.',
        'https://www.jazzcash.com.pk/move-money/bill-payments',
      ),
      _guide(
        'JazzCash agents',
        'Use the official agent locator to find a nearby agent. Confirm that the agent accepts your bill before visiting.',
        'https://www.jazzcash.com.pk/agent-locator/',
      ),
      _guide(
        'K-Electric direct payment',
        'Use K-Electric’s official bills page to view payment options. Check the account number and amount before confirming.',
        'https://ke.com.pk/bills-e-payments/',
      ),
      _guide(
        'IESCO duplicate bill',
        'If you need the current IESCO bill or reference number, use its official site before paying through a supported channel.',
        'https://www.iesco.com.pk/',
      ),
    ],
  );

  Widget _filters() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
    child: Row(
      children: [
        for (final category in [
          'All',
          ...billProvidersByCategory.keys.where((name) => name != 'Other'),
        ])
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: AppText(category),
              selected: _billCategory == category,
              backgroundColor: AppColors.lightGreenBackground,
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: _billCategory == category
                    ? Colors.white
                    : AppColors.primaryDark,
              ),
              onSelected: _loading
                  ? null
                  : (_) {
                      setState(() => _billCategory = category);
                    },
            ),
          ),
      ],
    ),
  );

  Widget _placeSheet() {
    final visible = _places
        .where((place) => _placeKind == 'all' || place['kind'] == _placeKind)
        .toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .23,
      minChildSize: .13,
      maxChildSize: .72,
      builder: (context, scrollController) => Material(
        elevation: 8,
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        clipBehavior: Clip.antiAlias,
        child: ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AppText(
                    'Payment locations',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Pin color guide'.tr(context),
                  onPressed: _showLegend,
                  icon: const Icon(Icons.info_outline),
                ),
              ],
            ),
            AppText(
              _billCategory == 'All'
                  ? 'Possible payment places. Confirm bill acceptance before visiting.'
                  : 'Checking $_billCategory? These places may accept it; confirm before visiting.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_usingListedPlaces)
              AppText(
                'Listed Abbottabad locations',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (_placesFetchedAt != null)
              AppText(
                '${_savedPlaces ? 'Saved results' : 'Last checked'}: ${MaterialLocalizations.of(context).formatShortDate(_placesFetchedAt!)} ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(_placesFetchedAt!))}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            TextButton(
              onPressed: () =>
                  _openGuide('https://www.openstreetmap.org/copyright'),
              child: const AppText(
                'Place data © OpenStreetMap contributors · ODbL',
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 2,
              children: [
                for (final kind in ['all', ..._kinds.keys])
                  FilterChip(
                    label: AppText(kind == 'all' ? 'All' : _kinds[kind]!.$1),
                    selected: _placeKind == kind,
                    onSelected: (_) => setState(() {
                      _placeKind = kind;
                      _selected = null;
                    }),
                    selectedColor: AppColors.lightGreenBackground,
                  ),
              ],
            ),
            if (_loading) const LinearProgressIndicator(),
            if (_error != null) ...[
              const SizedBox(height: 8),
              AppText(_error!),
              TextButton(
                onPressed: _refreshPlaces,
                child: const AppText('Search this area again'),
              ),
            ],
            if (!_loading &&
                visible.isEmpty &&
                (_error == null || _places.isNotEmpty))
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: AppText(
                  _placeKind == 'center'
                      ? 'No bill centers are listed in this area. Try Banks, Post offices, or search another area.'
                      : 'No locations are listed for this selection. Try another area or type.',
                ),
              ),
            if (_selected != null)
              Card(
                color: AppColors.lightGreenBackground,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        _selected!['name'].toString(),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      AppText(
                        (_selected!['address'] as String).isEmpty
                            ? 'Address not listed'
                            : _selected!['address'].toString(),
                      ),
                      AppText(
                        _kinds[_selected!['kind']]?.$1 ?? 'Payment location',
                      ),
                    ],
                  ),
                ),
              ),
            for (final place in visible)
              Card(
                color: AppColors.lightGreenBackground,
                margin: const EdgeInsets.only(top: 8),
                child: ListTile(
                  leading: Icon(
                    Icons.location_on,
                    color: _color(place['kind'].toString()),
                  ),
                  title: AppText(place['name'].toString()),
                  subtitle: AppText(
                    place['address'].toString(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _selectPlace(place),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _mapView() => Column(
    children: [
      _filters(),
      Expanded(
        child: Stack(
          children: [
            maps.GoogleMap(
              initialCameraPosition: const maps.CameraPosition(
                target: _abbottabad,
                zoom: 12,
              ),
              onMapCreated: (controller) => _map = controller,
              onCameraMove: (position) => _center = position.target,
              markers: _markers(),
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              padding: const EdgeInsets.only(bottom: 150),
            ),
            if (_error != null && _places.isEmpty && !_showSearch)
              Positioned(
                top: 12,
                left: 12,
                right: 72,
                child: Card(
                  child: ListTile(
                    title: const AppText('No payment locations listed here'),
                    subtitle: AppText(_error!),
                    trailing: IconButton(
                      tooltip: 'Search this area again'.tr(context),
                      onPressed: _refreshPlaces,
                      icon: const Icon(Icons.refresh),
                    ),
                  ),
                ),
              ),
            if (!_showSearch)
              Positioned(
                top: 12,
                right: 16,
                child: FloatingActionButton.small(
                  heroTag: 'payment-map-search',
                  tooltip: 'Search this area'.tr(context),
                  onPressed: () => setState(() => _showSearch = true),
                  child: const Icon(Icons.search),
                ),
              ),
            if (_showSearch)
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Card(
                  color: AppColors.lightGreenBackground,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: AppText(
                                'Search this map area for possible payment locations. Confirm the place accepts your bill before visiting.',
                              ),
                            ),
                            IconButton(
                              tooltip: 'Close search'.tr(context),
                              onPressed: () =>
                                  setState(() => _showSearch = false),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                        FilledButton.icon(
                          onPressed: () {
                            _refreshPlaces();
                            setState(() => _showSearch = false);
                          },
                          icon: const Icon(Icons.search),
                          label: const AppText('Search this area'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              right: 16,
              bottom: 150,
              child: FloatingActionButton.small(
                heroTag: 'payment-map-recenter',
                tooltip: 'Recenter on my location'.tr(context),
                onPressed: _loading ? null : _locate,
                child: const Icon(Icons.my_location),
              ),
            ),
            Positioned.fill(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: _placeSheet(),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: AppText(
        widget.showDashboardSwitch ? 'Payment map' : 'Where to pay',
      ),
    ),
    body: Column(
      children: [
        if (widget.showDashboardSwitch) ...[
          const SizedBox(height: 16),
          BillsViewSwitch(
            mapSelected: true,
            onSwitch: () => Navigator.pop(context),
          ),
          const SizedBox(height: 10),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: Material(
            color: AppColors.lightGreenBackground,
            borderRadius: BorderRadius.circular(16),
            child: TabBar(
              controller: _tabs,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: AppColors.primaryDark,
              unselectedLabelColor: AppColors.primaryDark,
              indicator: const BoxDecoration(
                color: Color(0xFFD0EEDB),
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
              tabs: const [
                Tab(text: 'Online guides', height: 44),
                Tab(text: 'Nearby places', height: 44),
              ],
            ),
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            physics: const NeverScrollableScrollPhysics(),
            children: [_guides(), _mapView()],
          ),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;
import 'package:pakistanone/core/theme/app_colors.dart';

import '../models/government_models.dart';
import '../services/government_api_service.dart';
import '../widgets/government_widgets.dart';
import 'service_detail_screen.dart';

class GovernmentViewSwitch extends StatelessWidget {
  final bool mapSelected;
  final VoidCallback onSwitch;
  const GovernmentViewSwitch({
    super.key,
    this.mapSelected = false,
    required this.onSwitch,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    child: Row(
      children: [
        _option(context, 'Dashboard', Icons.dashboard_outlined, !mapSelected),
        const SizedBox(width: 12),
        _option(context, 'Office map', Icons.map_outlined, mapSelected),
      ],
    ),
  );

  Widget _option(
    BuildContext context,
    String label,
    IconData icon,
    bool selected,
  ) => Expanded(
    child: Material(
      color: selected
          ? governmentTint(context)
          : Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: selected ? null : onSwitch,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: selected
                  ? AppColors.primaryLight
                  : governmentBorder(context),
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
              Icon(icon, color: AppColors.primary, size: 19),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ServicePin {
  final GovernmentOfficeItem office;
  final GovernmentServiceItem service;
  const _ServicePin(this.office, this.service);
  maps.LatLng get point => maps.LatLng(office.latitude, office.longitude);
}

class GovernmentServiceMapScreen extends StatefulWidget {
  final List<GovernmentServiceItem> services;
  final GovernmentApiService? api;
  const GovernmentServiceMapScreen({
    super.key,
    required this.services,
    this.api,
  });

  @override
  State<GovernmentServiceMapScreen> createState() =>
      _GovernmentServiceMapScreenState();
}

class _GovernmentServiceMapScreenState
    extends State<GovernmentServiceMapScreen> {
  static const _abbottabad = maps.LatLng(34.162, 73.235);
  maps.GoogleMapController? _map;
  late Future<List<_ServicePin>> _result;
  List<GovernmentServiceItem> _services = [];
  String? _category;
  GovernmentServiceItem? _service;

  @override
  void initState() {
    super.initState();
    _result = _load();
  }

  @override
  void dispose() {
    _map?.dispose();
    super.dispose();
  }

  Future<List<_ServicePin>> _load() async {
    final api = widget.api ?? GovernmentApiService();
    final services = widget.services.isEmpty
        ? await api.listServices()
        : widget.services;
    _services = [...services]..sort((a, b) => a.id.compareTo(b.id));
    final groups = await Future.wait(
      _services.map((service) async {
        final offices = await api.nearbyOffices(
          serviceId: service.id,
          latitude: _abbottabad.latitude,
          longitude: _abbottabad.longitude,
        );
        return [for (final office in offices) _ServicePin(office, service)];
      }),
    );
    return groups.expand((pins) => pins).toList()
      ..sort((a, b) => a.office.name.compareTo(b.office.name));
  }

  Color _color(GovernmentServiceItem service) {
    const colors = [
      Color(0xFF087A60),
      Color(0xFF4669A6),
      Color(0xFF79599A),
      Color(0xFF397A89),
      Color(0xFF9A5670),
      Color(0xFF4D7660),
    ];
    return colors[_services.indexOf(service) % colors.length];
  }

  void _openDetails(GovernmentServiceItem service) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ServiceDetailScreen(service: service)),
    );
  }

  Future<void> _select(_ServicePin pin) async {
    final office = pin.office;
    final details = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(pin.service.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(office.name, style: Theme.of(context).textTheme.titleMedium),
            if (office.locationStatus != 'approximate' &&
                office.address.isNotEmpty)
              Text(office.address),
            if (office.locationStatus == 'approximate' &&
                office.city.isNotEmpty)
              Text(office.city),
            if (pin.service.shortDescription.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(pin.service.shortDescription),
              ),
            if (office.hoursKnown)
              Text(office.isOpen ? 'Open now' : 'Closed now'),
            if (office.phone.isNotEmpty) Text(office.phone),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('View details'),
          ),
        ],
      ),
    );
    if (details == true && mounted) _openDetails(pin.service);
  }

  Widget _filters() {
    final categories = _services.map((s) => s.category).toSet().toList()
      ..sort();
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              for (final category in <String?>[null, ...categories])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category ?? 'All'),
                    selected: _category == category,
                    backgroundColor: governmentTint(context),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: _category == category
                          ? Colors.white
                          : AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(color: governmentBorder(context)),
                    elevation: 2,
                    shadowColor: AppColors.shadowColor,
                    onSelected: (_) => setState(() {
                      _category = category;
                      _service = null;
                    }),
                  ),
                ),
            ],
          ),
        ),
        if (_category != null)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                for (final s in _services.where((s) => s.category == _category))
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(s.title),
                      selected: _service == s,
                      backgroundColor: governmentTint(context),
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: _service == s
                            ? Colors.white
                            : AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(color: governmentBorder(context)),
                      avatar: Icon(
                        governmentIconFor(s.category),
                        color: _service == s ? Colors.white : _color(s),
                        size: 18,
                      ),
                      onSelected: (selected) =>
                          setState(() => _service = selected ? s : null),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Set<maps.Marker> _markers(List<_ServicePin> pins) {
    final locations = <maps.LatLng, List<_ServicePin>>{};
    for (final pin in pins) {
      locations.putIfAbsent(pin.point, () => []).add(pin);
    }
    final markers = <maps.Marker>{};
    for (final group in locations.values) {
      for (var i = 0; i < group.length; i++) {
        final pin = group[i];
        markers.add(
          maps.Marker(
            markerId: maps.MarkerId('${pin.office.id}:${pin.service.id}'),
            position: maps.LatLng(
              pin.office.latitude + (i ~/ 2) * .00013,
              pin.office.longitude +
                  (i.isEven ? -1 : 1) * (group.length == 1 ? 0 : .00008),
            ),
            icon: maps.BitmapDescriptor.defaultMarkerWithHue(
              HSVColor.fromColor(_color(pin.service)).hue,
            ),
            onTap: () => _select(pin),
          ),
        );
      }
    }
    return markers;
  }

  Widget _officeSheet(List<_ServicePin> pins) => DraggableScrollableSheet(
    initialChildSize: .24,
    minChildSize: .12,
    maxChildSize: .78,
    builder: (context, controller) => Material(
      elevation: 6,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Services at offices',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (pins.isEmpty) ...[
            const Text('No office is listed for this selection.'),
            if (_service != null)
              TextButton(
                onPressed: () => _openDetails(_service!),
                child: const Text('View details'),
              ),
          ],
          for (final pin in pins)
            Card(
              color: governmentTint(context),
              elevation: 1,
              shadowColor: AppColors.shadowColor,
              margin: const EdgeInsets.only(top: 9),
              child: ListTile(
                leading: Icon(
                  governmentIconFor(pin.service.category),
                  color: _color(pin.service),
                ),
                title: Text(pin.service.title),
                subtitle: Text(pin.office.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _map?.animateCamera(
                    maps.CameraUpdate.newLatLngZoom(pin.point, 15),
                  );
                  _select(pin);
                },
              ),
            ),
        ],
      ),
    ),
  );

  Widget _directory(List<_ServicePin> pins) {
    final visible = pins
        .where(
          (pin) =>
              (_category == null || pin.service.category == _category) &&
              (_service == null || pin.service == _service),
        )
        .toList();
    return Column(
      children: [
        _filters(),
        Expanded(
          child: Stack(
            children: [
              maps.GoogleMap(
                initialCameraPosition: const maps.CameraPosition(
                  target: _abbottabad,
                  zoom: 13,
                ),
                onMapCreated: (controller) => _map = controller,
                markers: _markers(visible),
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                padding: const EdgeInsets.only(bottom: 130),
              ),
              _officeSheet(visible),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Government services')),
    body: SafeArea(
      child: Column(
        children: [
          GovernmentViewSwitch(
            mapSelected: true,
            onSwitch: () => Navigator.pop(context),
          ),
          Expanded(
            child: FutureBuilder<List<_ServicePin>>(
              future: _result,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Office locations could not be loaded.'),
                        TextButton(
                          onPressed: () => setState(() => _result = _load()),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _directory(snapshot.requireData);
              },
            ),
          ),
        ],
      ),
    ),
  );
}

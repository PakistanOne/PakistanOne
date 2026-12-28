import 'package:pakistanone/shared/widgets/app_text.dart';
import '../widgets/health_image.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pakistanone/core/theme/app_colors.dart';

import '../services/health_service.dart';
import '../widgets/health_ui.dart';
import 'health_facility_detail_screen.dart';
import 'health_facility_map_view.dart';

class HealthScreen extends StatefulWidget {
  final String category;
  final String initialSearch;

  const HealthScreen({
    super.key,
    this.category = 'hospital',
    this.initialSearch = '',
  });

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  late final TextEditingController _search;

  List<HealthFacility> _facilities = [];
  Position? _position;
  String? _error;
  String? _city;
  String? _locationNote;

  bool _loading = true;
  bool _locating = false;
  bool _sortDistance = true;
  bool _showMap = false;
  bool _hasAllFacilities = false;
  int _loadRequest = 0;

  String get _title {
    if (widget.category == 'all') return 'Hospitals & Clinics';
    return widget.category == 'clinic' ? 'Clinics' : 'Hospitals';
  }

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: widget.initialSearch);
    _load();
    _locate();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_loadRequest;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final loadBoth =
          _showMap || _hasAllFacilities || widget.category == 'all';
      final categories = loadBoth ? ['hospital', 'clinic'] : [widget.category];

      final lists = await Future.wait(
        categories.map(
          (category) =>
              HealthService.fetchFacilitiesByCategory(category: category),
        ),
      );

      if (!mounted || request != _loadRequest) return;

      setState(() {
        _facilities = lists.expand((list) => list).toList();
        _hasAllFacilities = loadBoth;
        _loading = false;

        if (_city != null &&
            !_facilities.any((facility) => facility.city == _city)) {
          _city = null;
        }
      });
    } catch (_) {
      if (!mounted || request != _loadRequest) return;

      setState(() {
        _loading = false;
        _error = 'Unable to load facilities. Check your connection.';
      });
    }
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _locationNote = null;
    });

    try {
      final position = await healthPosition();

      if (mounted) {
        setState(() {
          _position = position;
          _sortDistance = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _locationNote = 'Location unavailable. You can still browse results.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _locating = false);
      }
    }
  }

  double? _distance(HealthFacility facility) {
    if (_position == null || !facility.hasLocation) return null;

    return Geolocator.distanceBetween(
          _position!.latitude,
          _position!.longitude,
          facility.latitude!,
          facility.longitude!,
        ) /
        1000;
  }

  void _openFacility(HealthFacility facility) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => HealthFacilityDetailScreen(
          facility: facility,
          userPosition: _position,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();

    final categoryFacilities = _facilities.where(
      (facility) =>
          widget.category == 'all' || facility.category == widget.category,
    );
    final visible = categoryFacilities.where((facility) {
      final matchesCity = _city == null || facility.city == _city;

      final text = [
        facility.name,
        facility.city,
        facility.address,
        ...facility.departments,
        ...facility.services,
      ].join(' ').toLowerCase();

      return matchesCity && text.contains(query);
    }).toList();

    visible.sort((a, b) {
      if (_sortDistance) {
        final aDistance = _distance(a);
        final bDistance = _distance(b);

        if (aDistance != null && bDistance != null) {
          return aDistance.compareTo(bDistance);
        }
        if (aDistance != null) return -1;
        if (bDistance != null) return 1;
      }

      return a.name.compareTo(b.name);
    });

    final cities =
        categoryFacilities
            .map((facility) => facility.city)
            .where((city) => city.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    final distanceAvailable =
        _position != null &&
        categoryFacilities.any((facility) => facility.hasLocation);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: healthGreen,
        foregroundColor: AppColors.buttonText,
        centerTitle: true,
        title: AppText(_title),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(18),
              children: [
                HealthBanner(
                  label: 'HEALTHCARE DIRECTORY',
                  title: 'Explore $_title',
                  subtitle: _showMap
                      ? 'Find hospitals and clinics on Google Maps'
                      : distanceAvailable && _sortDistance
                      ? 'Sorted by distance from your location'
                      : 'Explore services and contact details',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          icon: Icon(Icons.list),
                          label: AppText('List'),
                        ),
                        ButtonSegment(
                          value: true,
                          icon: Icon(Icons.map_outlined),
                          label: AppText('Map'),
                        ),
                      ],
                      selected: {_showMap},
                      onSelectionChanged: (selection) {
                        final showMap = selection.single;
                        setState(() => _showMap = showMap);
                        if (showMap && !_hasAllFacilities) _load();
                      },
                    ),
                  ),
                ),
                if (!_showMap) ...[
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search by name, city or address',
                      prefixIcon: const Icon(Icons.search, color: healthGreen),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _search.clear();
                                setState(() {});
                              },
                            ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AppText(
                        _loading
                            ? 'Loading facilities...'
                            : '${visible.length} results found',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Filter city',
                        onSelected: (city) {
                          setState(() {
                            _city = city.isEmpty ? null : city;
                          });
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: '',
                            child: AppText('All cities'),
                          ),
                          ...cities.map(
                            (city) =>
                                PopupMenuItem(value: city, child: AppText(city)),
                          ),
                        ],
                        child: Chip(
                          avatar: const Icon(Icons.location_city, size: 18),
                          label: AppText(_city ?? 'All cities'),
                        ),
                      ),
                      ActionChip(
                        backgroundColor: AppColors.lightGreenBackground,
                        avatar: const Icon(
                          Icons.sort,
                          color: healthGreen,
                          size: 18,
                        ),
                        label: AppText(
                          _locating
                              ? 'Finding location...'
                              : distanceAvailable && _sortDistance
                              ? 'Distance'
                              : 'Name',
                        ),
                        onPressed: _locating
                            ? null
                            : () {
                                if (_position == null) {
                                  _locate();
                                } else {
                                  setState(() {
                                    _sortDistance = !_sortDistance;
                                  });
                                }
                              },
                      ),
                    ],
                  ),
                  if (_locationNote != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: AppText(_locationNote!),
                    ),
                  const SizedBox(height: 16),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_error != null)
                    HealthPanel(
                      title: 'Unable to load results',
                      icon: Icons.wifi_off,
                      children: [
                        AppText(_error!),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _load,
                          child: const AppText('Try again'),
                        ),
                      ],
                    )
                  else if (visible.isEmpty)
                    const HealthPanel(
                      title: 'No facilities found',
                      icon: Icons.search_off,
                      children: [AppText('Try another search or city.')],
                    )
                  else
                    ...visible.asMap().entries.map(
                      (entry) => _card(entry.value, entry.key + 1),
                    ),
                ] else if (_loading)
                  const Center(child: CircularProgressIndicator())
                else if (_error != null)
                  TextButton(
                    onPressed: _load,
                    child: const AppText('Could not load facilities. Retry'),
                  )
                else
                  HealthFacilityMapView(
                    facilities: _facilities,
                    position: _position,
                    onLocate: _locating ? null : _locate,
                    onDetails: _openFacility,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(HealthFacility facility, int rank) {
    final distance = _distance(facility);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _openFacility(facility),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 80,
                  height: 90,
                  child: Stack(
                    children: [
                      Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.lightGreenBackground,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: HealthImage(
                            url: facility.imageUrl,
                            illustrationAsset:
                                hospitalIllustrationAssets[facility.facilityId],
                            label: facility.name,
                            fallback: facility.category == 'clinic'
                                ? Icons.medical_services_outlined
                                : Icons.local_hospital_outlined,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 4,
                        top: 4,
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: healthGreen,
                          child: AppText(
                            '$rank',
                            style: const TextStyle(
                              color: AppColors.buttonText,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        facility.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (facility.category == 'hospital')
                        HospitalOwnershipLabel(ownership: facility.ownership),
                      const SizedBox(height: 6),
                      AppText(
                        facility.address.isEmpty
                            ? facility.city
                            : facility.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (distance != null)
                            Chip(
                              backgroundColor: AppColors.lightGreenBackground,
                              label: AppText(
                                '${distance.toStringAsFixed(1)} km away',
                                style: const TextStyle(
                                  color: healthGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          AppText(facility.city),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

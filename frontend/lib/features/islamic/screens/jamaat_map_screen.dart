import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'mosque_details_screen.dart';
import 'register_mosque_screen.dart';
import 'package:pakistanone/features/islamic/services/jamaat_location_service.dart';

class JamaatMapScreen extends StatefulWidget {
  const JamaatMapScreen({super.key});

  @override
  State<JamaatMapScreen> createState() => _JamaatMapScreenState();
}

class _JamaatMapScreenState extends State<JamaatMapScreen> {
  // ============================================================
  // COLORS — MATCHING EDUCATION MODULE
  // ============================================================

  static const Color primaryGreen = Color(0xFF006B3C);
  static const Color darkGreen = Color(0xFF004C2C);
  static const Color lightGreen = Color(0xFFEAF7F0);
  static const Color pageBackground = Color(0xFFF7FAF8);
  static const Color textDark = Color(0xFF17352A);
  static const Color textMuted = Color(0xFF718078);

  // ============================================================
  // API
  // ============================================================
  //
  // Android phone + local backend:
  //
  // If you run Flutter using:
  //
  // --dart-define=API_GATEWAY_URL=http://YOUR_PC_IP:3000
  //
  // that value will be used here.
  //
  // Otherwise localhost is used as fallback.
  // ============================================================

  static const String _apiGatewayUrl = String.fromEnvironment(
    'API_GATEWAY_URL',
    defaultValue: 'http://127.0.0.1:3000',
  );

  final MapController _mapController = MapController();

  Position? _currentPosition;
  bool _mapReady = false;
  int _selectionRequest = 0;
  bool _locationRequestRunning = false;
  final Map<String, NextJamaat?> _cardTimings = {};
  String? _cardTimingDate;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  bool _isLoadingLocation = true;
  bool _isLoadingMosques = false;
  int _searchRadiusKm = 10;
  bool _isLoadingTiming = false;

  String? _errorMessage;

  List<MosqueMapItem> _mosques = [];

  MosqueMapItem? _selectedMosque;
  NextJamaat? _selectedNextJamaat;

  @override
  void initState() {
    super.initState();
    _prepareMap();
  }

  // ============================================================
  // INITIAL LOAD
  // ============================================================

  Future<void> _prepareMap() async {
    if (_locationRequestRunning || !mounted) return;
    _locationRequestRunning = true;
    setState(() {
      _isLoadingLocation = true;
      _errorMessage = null;
    });

    try {
      final position = await _determinePosition();

      if (!mounted) return;

      setState(() {
        _currentPosition = position;
        _isLoadingLocation = false;
      });

      await _loadNearbyMosques(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingLocation = false;
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      _locationRequestRunning = false;
    }
  }

  // ============================================================
  // LOCATION
  // ============================================================

  Future<Position> _determinePosition() => JamaatLocationService.current();

  // ============================================================
  // LOAD NEARBY MOSQUES
  // ============================================================

  Future<void> _loadNearbyMosques({
    required double latitude,
    required double longitude,
  }) async {
    if (!mounted) return;

    setState(() {
      _isLoadingMosques = true;
      _errorMessage = null;
    });

    try {
      final uri = Uri.parse('$_apiGatewayUrl/api/islamic/mosques/nearby')
          .replace(
            queryParameters: {
              'latitude': latitude.toString(),
              'longitude': longitude.toString(),
              'radius': _searchRadiusKm.toString(),
            },
          );

      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200) {
        String message = 'Could not load nearby mosques.';

        if (decoded is Map<String, dynamic> && decoded['message'] != null) {
          message = decoded['message'].toString();
        }

        throw Exception(message);
      }

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response from mosque service.');
      }

      final dynamic rawData = decoded['data'];

      if (rawData is! List) {
        throw Exception('Mosque list was not returned correctly.');
      }

      final mosques = <MosqueMapItem>[];

      for (final item in rawData) {
        if (item is! Map) continue;

        try {
          final mosque = MosqueMapItem.fromJson(
            Map<String, dynamic>.from(item),
          );

          mosques.add(mosque);
        } catch (_) {
          // Skip malformed mosque records instead of breaking the map.
        }
      }

      if (!mounted) return;

      setState(() {
        _mosques = mosques;
        _cardTimings.clear();
        _cardTimingDate = _formatApiDate(_pakistanNow());
        _isLoadingMosques = false;
      });
      _scheduleMapFit();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingMosques = false;
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // ============================================================
  // MOSQUE MARKER CLICK
  // ============================================================

  Future<void> _selectMosque(
    MosqueMapItem mosque, {
    bool recenter = true,
  }) async {
    if (!mounted) return;
    final request = ++_selectionRequest;
    final todayDate = _formatApiDate(_pakistanNow());
    if (_cardTimingDate != todayDate) {
      _cardTimings.clear();
      _cardTimingDate = todayDate;
    }
    setState(() {
      _selectedMosque = mosque;
      _selectedNextJamaat = null;
      _isLoadingTiming = true;
    });

    // Keep the selected marker above the popup within the map card.
    if (recenter && _mapReady) {
      final mapHeight = _mapController.camera.nonRotatedSize.height;
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds(
            LatLng(mosque.latitude - 0.00001, mosque.longitude - 0.00001),
            LatLng(mosque.latitude + 0.00001, mosque.longitude + 0.00001),
          ),
          padding: EdgeInsets.fromLTRB(
            32,
            mapHeight * 0.20,
            64,
            mapHeight * 0.60,
          ),
          maxZoom: 16,
        ),
      );
    }

    try {
      final today = _formatApiDate(_pakistanNow());

      final uri = Uri.parse(
        '$_apiGatewayUrl/api/islamic/mosques/'
        '${Uri.encodeComponent(mosque.id)}/jamaat-timings/display',
      ).replace(queryParameters: {'date': today});

      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (!mounted || request != _selectionRequest) return;

      // 404 is expected when no trusted timing exists for today.
      if (response.statusCode == 404) {
        setState(() {
          _selectedNextJamaat = null;
          _cardTimings[mosque.id] = null;
          _isLoadingTiming = false;
        });

        return;
      }

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200) {
        setState(() {
          _selectedNextJamaat = null;
          _cardTimings[mosque.id] = null;
          _isLoadingTiming = false;
        });

        return;
      }

      if (decoded is! Map<String, dynamic>) {
        setState(() {
          _selectedNextJamaat = null;
          _cardTimings[mosque.id] = null;
          _isLoadingTiming = false;
        });

        return;
      }

      final dynamic rawTimingData = decoded['data'];

      if (rawTimingData is! Map) {
        setState(() {
          _selectedNextJamaat = null;
          _cardTimings[mosque.id] = null;
          _isLoadingTiming = false;
        });

        return;
      }

      final timingData = Map<String, dynamic>.from(rawTimingData);

      final nextJamaat = _findNextJamaat(timingData);

      setState(() {
        _selectedNextJamaat = nextJamaat;
        _cardTimings[mosque.id] = nextJamaat;
        _isLoadingTiming = false;
      });
    } catch (_) {
      if (!mounted || request != _selectionRequest) return;

      setState(() {
        _selectedNextJamaat = null;
        _isLoadingTiming = false;
      });
    }
  }

  // ============================================================
  // FIND NEXT JAMAAT
  // ============================================================

  // Treat Pakistan time as wall-clock fields, matching parsed prayer times.
  DateTime _pakistanNow() {
    final now = DateTime.now().toUtc().add(const Duration(hours: 5));
    return DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
      now.second,
      now.millisecond,
      now.microsecond,
    );
  }

  NextJamaat? _findNextJamaat(Map<String, dynamic> timings) {
    final now = _pakistanNow();

    final prayers = <String, String?>{
      'Fajr': timings['fajr']?.toString(),
      'Dhuhr': timings['dhuhr']?.toString(),
      'Asr': timings['asr']?.toString(),
      'Maghrib': timings['maghrib']?.toString(),
      'Isha': timings['isha']?.toString(),
    };

    for (final entry in prayers.entries) {
      final rawTime = entry.value;

      if (rawTime == null || rawTime.trim().isEmpty) {
        continue;
      }

      final prayerDateTime = _parsePrayerTime(rawTime.trim(), now);

      if (prayerDateTime == null) {
        continue;
      }

      if (prayerDateTime.isAfter(now)) {
        return NextJamaat(
          prayerName: entry.key,
          rawTime: rawTime,
          formattedTime: _formatDisplayTime(prayerDateTime),
        );
      }
    }

    return null;
  }

  DateTime? _parsePrayerTime(String value, DateTime referenceDate) {
    final normalized = value.trim().toUpperCase();

    // Supports 24-hour values such as 16:45.
    final twentyFourHour = RegExp(
      r'^(\d{1,2}):(\d{2})$',
    ).firstMatch(normalized);

    if (twentyFourHour != null) {
      final hour = int.tryParse(twentyFourHour.group(1)!);
      final minute = int.tryParse(twentyFourHour.group(2)!);

      if (hour == null || minute == null || hour > 23 || minute > 59) {
        return null;
      }

      return DateTime(
        referenceDate.year,
        referenceDate.month,
        referenceDate.day,
        hour,
        minute,
      );
    }

    // Also supports values such as 4:45 PM.
    final twelveHour = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
    ).firstMatch(normalized);

    if (twelveHour != null) {
      int? hour = int.tryParse(twelveHour.group(1)!);
      final minute = int.tryParse(twelveHour.group(2)!);
      final period = twelveHour.group(3);

      if (hour == null ||
          minute == null ||
          hour < 1 ||
          hour > 12 ||
          minute > 59) {
        return null;
      }

      if (period == 'PM' && hour != 12) {
        hour += 12;
      }

      if (period == 'AM' && hour == 12) {
        hour = 0;
      }

      return DateTime(
        referenceDate.year,
        referenceDate.month,
        referenceDate.day,
        hour,
        minute,
      );
    }

    return null;
  }

  // ============================================================
  // DIRECTIONS
  // ============================================================

  Future<void> _openDirections(MosqueMapItem mosque) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${mosque.latitude},${mosque.longitude}'
      '&travelmode=walking',
    );

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google Maps could not be opened.')),
      );
    }
  }

  // ============================================================
  // VIEW DETAILS
  // ============================================================

  Future<void> _openMosqueDetails(MosqueMapItem mosque) async {
    // Prevent an older marker request from restoring stale card timings.
    ++_selectionRequest;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MosqueDetailsScreen(
          mosqueId: mosque.id,
          name: mosque.name,
          address: mosque.address,
          latitude: mosque.latitude,
          longitude: mosque.longitude,
          apiGatewayUrl: _apiGatewayUrl,
          distance: _distanceFromUser(mosque),
        ),
      ),
    );
    if (!mounted) return;
    setState(() {
      _cardTimings.remove(mosque.id);
      _selectedNextJamaat = null;
    });
    await _selectMosque(mosque, recenter: false);
  }

  // ============================================================
  // REGISTER MOSQUE
  // ============================================================

  Future<void> _openRegisterMosque() async {
    final position = _currentPosition;
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => RegisterMosqueScreen(
          apiGatewayUrl: _apiGatewayUrl,
          currentLocation: position == null
              ? null
              : LatLng(position.latitude, position.longitude),
        ),
      ),
    );
    if (result == null || !mounted) return;
    final mosque = MosqueMapItem.fromJson(result);
    if (position != null) {
      await _loadNearbyMosques(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    }
    if (!mounted) return;
    setState(() {
      if (!_mosques.any((item) => item.id == mosque.id)) _mosques.add(mosque);
    });
    await _openMosqueDetails(mosque);
    if (!mounted) return;
    await _selectMosque(mosque, recenter: false);
    if (_mapReady) {
      _mapController.move(LatLng(mosque.latitude, mosque.longitude), 17);
    }
  }

  // ============================================================
  // MAP HELPERS
  // ============================================================

  void _scheduleMapFit() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_mapReady || _currentPosition == null) return;
      final position = _currentPosition!;
      final points = <LatLng>[
        LatLng(position.latitude, position.longitude),
        ..._mosques.map((m) => LatLng(m.latitude, m.longitude)),
      ];
      if (points.every(
        (p) =>
            p.latitude == points.first.latitude &&
            p.longitude == points.first.longitude,
      )) {
        _mapController.move(points.first, 16);
        return;
      }
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(points),
          padding: const EdgeInsets.fromLTRB(40, 74, 64, 68),
          maxZoom: 16,
        ),
      );
    });
  }

  void _clearSelection() {
    ++_selectionRequest;
    setState(() {
      _selectedMosque = null;
      _selectedNextJamaat = null;
      _isLoadingTiming = false;
    });
  }

  String _distanceFromUser(MosqueMapItem mosque) {
    final position = _currentPosition!;
    final meters = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      mosque.latitude,
      mosque.longitude,
    );
    return meters < 1000
        ? '${meters.round()} m away'
        : '${(meters / 1000).toStringAsFixed(1)} km away';
  }

  void _moveToMyLocation() {
    final position = _currentPosition;

    if (position == null) return;

    _mapController.move(LatLng(position.latitude, position.longitude), 16);
  }

  Future<void> _refreshMosques() async {
    final position = _currentPosition;

    if (position == null) {
      await _prepareMap();
      return;
    }

    await _loadNearbyMosques(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  // ============================================================
  // FORMAT HELPERS
  // ============================================================

  String _formatApiDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  String _formatDisplayTime(DateTime dateTime) {
    int hour = dateTime.hour;

    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';

    hour = hour % 12;

    if (hour == 0) {
      hour = 12;
    }

    return '$hour:$minute $period';
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Container(
      height: 58,
      width: double.infinity,
      decoration: const BoxDecoration(color: primaryGreen),
      child: Row(
        children: [
          const SizedBox(width: 6),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 19,
            ),
          ),
          const Expanded(
            child: Text(
              'Jamaat Timings',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
          ),
          const SizedBox(width: 50),
        ],
      ),
    );
  }

  // ============================================================
  // BODY
  // ============================================================

  Widget _buildBody() {
    if (_isLoadingLocation) {
      return _buildLoadingState('Finding your location...');
    }

    if (_currentPosition == null) {
      return _buildLocationError();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: SizedBox(
                height: constraints.maxHeight * 0.47,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: _buildMap(),
                ),
              ),
            ),
            Expanded(child: _buildBottomSection()),
          ],
        );
      },
    );
  }

  // ============================================================
  // MAP
  // ============================================================

  Widget _buildMap() {
    final position = _currentPosition!;

    final userLocation = LatLng(position.latitude, position.longitude);

    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: userLocation,
              initialZoom: 16,
              onMapReady: () {
                _mapReady = true;
                _scheduleMapFit();
              },
              minZoom: 3,
              maxZoom: 19,
              onTap: (_, __) {
                if (_selectedMosque != null) {
                  _clearSelection();
                }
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
                  // User location
                  Marker(
                    point: userLocation,
                    width: 46,
                    height: 46,
                    child: _buildUserMarker(),
                  ),

                  // Mosque locations
                  ..._mosques.map(
                    (mosque) => Marker(
                      point: LatLng(mosque.latitude, mosque.longitude),
                      width: 48,
                      height: 48,
                      child: GestureDetector(
                        onTap: () => _selectMosque(mosque),
                        child: _buildMosqueMarker(
                          selected: _selectedMosque?.id == mosque.id,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Top map information
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.mosque_rounded,
                    color: primaryGreen,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _isLoadingMosques
                        ? 'Finding nearby mosques...'
                        : '${_mosques.length} nearby '
                              '${_mosques.length == 1 ? 'mosque' : 'mosques'}',
                    style: const TextStyle(
                      color: textDark,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Refresh
          Positioned(
            right: 12,
            top: 12,
            child: _mapActionButton(
              icon: Icons.refresh_rounded,
              onTap: _refreshMosques,
            ),
          ),

          Positioned(
            left: 12,
            top: 60,
            child: Column(
              children: [
                _mapActionButton(
                  icon: Icons.add,
                  onTap: () => _mapController.move(
                    _mapController.camera.center,
                    (_mapController.camera.zoom + 1).clamp(3, 19),
                  ),
                ),
                const SizedBox(height: 8),
                _mapActionButton(
                  icon: Icons.remove,
                  onTap: () => _mapController.move(
                    _mapController.camera.center,
                    (_mapController.camera.zoom - 1).clamp(3, 19),
                  ),
                ),
              ],
            ),
          ),

          // My location
          Positioned(
            right: 12,
            bottom: _selectedMosque == null ? 14 : null,
            top: _selectedMosque == null ? null : 64,
            child: _mapActionButton(
              icon: Icons.my_location_rounded,
              onTap: _moveToMyLocation,
            ),
          ),
          if (_selectedMosque != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.55,
                ),
                child: SingleChildScrollView(child: _buildSelectedMosqueCard()),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUserMarker() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF2E7BEF).withValues(alpha: 0.16),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 19,
        height: 19,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF2E7BEF),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 7,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMosqueMarker({required bool selected}) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? darkGreen : primaryGreen,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Icon(Icons.mosque_rounded, color: Colors.white, size: 23),
    );
  }

  Widget _mapActionButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: primaryGreen, size: 20),
        ),
      ),
    );
  }

  // ============================================================
  // SELECTED MOSQUE CARD
  // ============================================================

  Widget _buildSelectedMosqueCard() {
    final mosque = _selectedMosque!;

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(15, 13, 13, 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0xFFDDE9E2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 20,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: lightGreen,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.mosque_rounded,
                    color: primaryGreen,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mosque.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (mosque.address.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          mosque.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: textMuted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _clearSelection,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      color: textMuted,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 11),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(13),
              ),
              child: _buildNextJamaatContent(),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _smallActionButton(
                    icon: Icons.directions_rounded,
                    label: 'Directions',
                    filled: false,
                    onTap: () => _openDirections(mosque),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _smallActionButton(
                    icon: Icons.arrow_forward_rounded,
                    label: 'View Details',
                    filled: true,
                    onTap: () => _openMosqueDetails(mosque),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextJamaatContent() {
    if (_isLoadingTiming) {
      return const SizedBox(
        height: 29,
        child: Row(
          children: [
            SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: primaryGreen,
              ),
            ),
            SizedBox(width: 9),
            Text(
              'Checking next Jamaat...',
              style: TextStyle(
                color: textMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    final next = _selectedNextJamaat;

    if (next == null) {
      return const Row(
        children: [
          Icon(Icons.schedule_rounded, color: primaryGreen, size: 17),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Jamaat timing not available for the next prayer.',
              style: TextStyle(
                color: textMuted,
                fontSize: 10.5,
                height: 1.3,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        const Icon(Icons.schedule_rounded, color: primaryGreen, size: 18),
        const SizedBox(width: 8),
        const Text(
          'Next Jamaat',
          style: TextStyle(
            color: textMuted,
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          next.prayerName,
          style: const TextStyle(
            color: primaryGreen,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 7),
        Text(
          next.formattedTime,
          style: const TextStyle(
            color: textDark,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _smallActionButton({
    required IconData icon,
    required String label,
    required bool filled,
    required VoidCallback onTap,
  }) {
    return Material(
      color: filled ? primaryGreen : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 39,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: filled ? null : Border.all(color: const Color(0xFFCFE1D7)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: filled ? Colors.white : primaryGreen),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: filled ? Colors.white : primaryGreen,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BOTTOM SECTION
  // ============================================================

  Widget _buildBottomSection() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Nearby Mosques',
                style: TextStyle(
                  color: textDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            PopupMenuButton<int>(
              enabled: !_isLoadingMosques,
              tooltip: 'Change mosque search distance',
              initialValue: _searchRadiusKm,
              onSelected: (radius) {
                setState(() {
                  _searchRadiusKm = radius;
                });
                _refreshMosques();
              },
              itemBuilder: (_) => [
                for (final radius in [5, 10, 25, 50])
                  PopupMenuItem(
                    value: radius,
                    child: Text(
                      'Within $radius km',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Text(
                      '$_searchRadiusKm km',
                      style: const TextStyle(
                        color: primaryGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Icon(
                      Icons.expand_more,
                      color: primaryGreen,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _isLoadingMosques
              ? 'Searching around your location...'
              : '${_mosques.length} registered '
                    '${_mosques.length == 1 ? 'mosque' : 'mosques'} within $_searchRadiusKm km',
          style: const TextStyle(color: textMuted, fontSize: 11),
        ),
        const SizedBox(height: 12),
        if (_errorMessage != null) ...[
          Text(
            _errorMessage!,
            style: const TextStyle(color: textMuted, fontSize: 11, height: 1.4),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _refreshMosques,
              child: const Text(
                'Try Again',
                style: TextStyle(color: primaryGreen, fontSize: 12),
              ),
            ),
          ),
        ],
        if (_isLoadingMosques)
          const LinearProgressIndicator(
            color: primaryGreen,
            backgroundColor: lightGreen,
          ),
        if (!_isLoadingMosques && _mosques.isEmpty && _errorMessage == null)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'No registered mosque found within $_searchRadiusKm km. Try a larger search distance.',
              style: const TextStyle(color: textMuted, fontSize: 12),
            ),
          ),
        ..._mosques.map(_buildNearbyMosqueCard),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _openRegisterMosque,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            icon: const Icon(Icons.add_location_alt_rounded, size: 19),
            label: const Text(
              'Register Mosque',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNearbyMosqueCard(MosqueMapItem mosque) {
    final selected = _selectedMosque?.id == mosque.id;
    final next = _cardTimingDate == _formatApiDate(_pakistanNow())
        ? _cardTimings[mosque.id]
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: lightGreen,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () => _selectMosque(mosque),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? primaryGreen : const Color(0xFFDDE9E2),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.mosque_rounded, color: primaryGreen, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mosque.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _distanceFromUser(mosque),
                        style: const TextStyle(color: textMuted, fontSize: 11),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selected && _isLoadingTiming
                            ? 'Checking next Jamaat...'
                            : next != null
                            ? 'Next Jamaat: ${next.prayerName} · ${next.formattedTime}'
                            : _cardTimings.containsKey(mosque.id) &&
                                  _cardTimingDate ==
                                      _formatApiDate(_pakistanNow())
                            ? 'Next Jamaat timing unavailable'
                            : 'Tap to check next Jamaat',
                        style: const TextStyle(
                          color: primaryGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.chevron_right_rounded,
                  color: primaryGreen,
                  size: 19,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // LOADING / ERROR
  // ============================================================

  Widget _buildLoadingState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: primaryGreen,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: lightGreen,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_off_rounded,
                  color: primaryGreen,
                  size: 24,
                ),
              ),
              const SizedBox(height: 13),
              const Text(
                'Find Your Location',
                style: TextStyle(
                  color: textDark,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _errorMessage ??
                    'Location is required to find mosques near you.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: textMuted,
                  fontSize: 10.5,
                  height: 1.5,
                ),
              ),
              TextButton.icon(
                onPressed: _openRegisterMosque,
                icon: const Icon(Icons.add_location_alt),
                label: const Text('Register Mosque · choose location manually'),
              ),
              const SizedBox(height: 15),
              SizedBox(
                height: 40,
                child: ElevatedButton.icon(
                  onPressed: _prepareMap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 17),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.my_location_rounded, size: 17),
                  label: const Text(
                    'Try Again',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  TextButton(
                    onPressed: Geolocator.openLocationSettings,
                    child: const Text('Location Settings'),
                  ),
                  TextButton(
                    onPressed: Geolocator.openAppSettings,
                    child: const Text('App Permissions'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MOSQUE MAP MODEL
// ============================================================

class MosqueMapItem {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  const MosqueMapItem({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory MosqueMapItem.fromJson(Map<String, dynamic> json) {
    final dynamic rawLocation = json['location'];

    if (rawLocation is! Map) {
      throw const FormatException('Mosque location is missing.');
    }

    final location = Map<String, dynamic>.from(rawLocation);

    final dynamic rawCoordinates = location['coordinates'];

    if (rawCoordinates is! List || rawCoordinates.length < 2) {
      throw const FormatException('Mosque coordinates are missing.');
    }

    // MongoDB GeoJSON order:
    // [longitude, latitude]
    final longitude = (rawCoordinates[0] as num).toDouble();

    final latitude = (rawCoordinates[1] as num).toDouble();

    return MosqueMapItem(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString().trim().isNotEmpty == true
          ? json['name'].toString().trim()
          : 'Mosque',
      address: json['address']?.toString().trim() ?? '',
      latitude: latitude,
      longitude: longitude,
    );
  }
}

// ============================================================
// NEXT JAMAAT MODEL
// ============================================================

class NextJamaat {
  final String prayerName;
  final String rawTime;
  final String formattedTime;

  const NextJamaat({
    required this.prayerName,
    required this.rawTime,
    required this.formattedTime,
  });
}

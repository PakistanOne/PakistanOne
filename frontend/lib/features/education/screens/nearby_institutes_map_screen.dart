import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:pakistanone/features/education/services/nearby_institutes_service.dart';

class NearbyInstitutesMapScreen extends StatefulWidget {
  const NearbyInstitutesMapScreen({super.key});

  @override
  State<NearbyInstitutesMapScreen> createState() =>
      _NearbyInstitutesMapScreenState();
}

class _NearbyInstitutesMapScreenState
    extends State<NearbyInstitutesMapScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  Position? _userPosition;

  List<Map<String, dynamic>> _institutes = [];

  @override
  void initState() {
    super.initState();
    _loadMapData();
  }

  Future<Position> _getCurrentPosition() async {
    final serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception(
        'Location is turned off. Please enable GPS.',
      );
    }

    LocationPermission permission =
        await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission =
          await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception(
        'Location permission was denied.',
      );
    }

    if (permission ==
        LocationPermission.deniedForever) {
      throw Exception(
        'Location permission is permanently denied.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  Future<void> _loadMapData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final position =
          await _getCurrentPosition();

      final institutes =
          await NearbyInstitutesService
              .getNearbyInstitutes(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      final uniqueInstitutes =
          <String, Map<String, dynamic>>{};

      for (final institute in institutes) {
        final key = [
          institute['name'],
          institute['latitude'],
          institute['longitude'],
        ].join('|');

        uniqueInstitutes[key] = institute;
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _userPosition = position;

        _institutes =
            uniqueInstitutes.values.toList();

        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }
Future<void> _launchExternalUri(Uri uri) async {
  final launched = await launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
  );

  if (!launched && mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: AppText(
          'Unable to open this option.',
        ),
      ),
    );
  }
}

Future<void> _callInstitute(
  Map<String, dynamic> institute,
) async {
  final rawPhone =
      institute['contact']?.toString().trim() ?? '';

  if (rawPhone.isEmpty) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: AppText(
          'Phone number is not available.',
        ),
      ),
    );

    return;
  }

  final phoneNumber = rawPhone.replaceAll(
    RegExp(r'[^0-9+]'),
    '',
  );

  final uri = Uri(
    scheme: 'tel',
    path: phoneNumber,
  );

  await _launchExternalUri(uri);
}

Future<void> _openDirections(
  Map<String, dynamic> institute,
) async {
  final latitude = institute['latitude'];
  final longitude = institute['longitude'];

  if (latitude is! num || longitude is! num) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: AppText(
          'Institute location is unavailable.',
        ),
      ),
    );

    return;
  }

  final destination =
      '${latitude.toDouble()},${longitude.toDouble()}';

  final uri = Uri.https(
    'www.google.com',
    '/maps/dir/',
    {
      'api': '1',
      'destination': destination,
    },
  );

  await _launchExternalUri(uri);
}

Future<void> _openWebsite(
  Map<String, dynamic> institute,
) async {
  final website =
      institute['website']?.toString().trim() ?? '';

  if (website.isEmpty) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: AppText(
          'Website is not available.',
        ),
      ),
    );

    return;
  }

  final normalizedWebsite =
      website.startsWith('http://') ||
              website.startsWith('https://')
          ? website
          : 'https://$website';

  await _launchExternalUri(
    Uri.parse(normalizedWebsite),
  );
}
  void _showInstituteInfo(
  Map<String, dynamic> institute,
) {
  final name =
      institute['name']?.toString() ??
      'Unknown institute';

  final category =
      institute['category']?.toString() ??
      'Unknown category';

  final address =
      institute['address']?.toString() ??
      'Address unavailable';

  final distance = institute['distanceKm'];

  final distanceText = distance is num
      ? '${distance.toStringAsFixed(2)} km away'
      : 'Distance unavailable';

  final phone =
      institute['contact']?.toString().trim() ?? '';

  final website =
      institute['website']?.toString().trim() ?? '';

  final latitude = institute['latitude'];
  final longitude = institute['longitude'];

  final hasPhone = phone.isNotEmpty;
  final hasWebsite = website.isNotEmpty;

  final hasLocation =
      latitude is num && longitude is num;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: const Color(0xFFF8FBF8),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(28),
      ),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            22,
            4,
            22,
            24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              AppText(
                name,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2F3E9),
                  borderRadius:
                      BorderRadius.circular(20),
                ),
                child: AppText(
                  category,
                  style: const TextStyle(
                    color: Color(0xFF006B3C),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: Color(0xFF006B3C),
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppText(
                      address,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  const Icon(
                    Icons.near_me_outlined,
                    color: Color(0xFF006B3C),
                    size: 21,
                  ),
                  const SizedBox(width: 10),
                  AppText(
                    distanceText,
                    style: const TextStyle(
                      color: Color(0xFF006B3C),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: hasPhone
                          ? () async {
                              Navigator.pop(
                                sheetContext,
                              );

                              await _callInstitute(
                                institute,
                              );
                            }
                          : null,
                      icon: const Icon(Icons.call),
                      label: const AppText('Call'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: hasLocation
                          ? () async {
                              Navigator.pop(
                                sheetContext,
                              );

                              await _openDirections(
                                institute,
                              );
                            }
                          : null,
                      icon: const Icon(
                        Icons.directions,
                      ),
                      label:
                          const AppText('Directions'),
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF006B3C),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: hasWebsite
                      ? () async {
                          Navigator.pop(
                            sheetContext,
                          );

                          await _openWebsite(
                            institute,
                          );
                        }
                      : null,
                  icon: const Icon(Icons.language),
                  label: AppText(
                    hasWebsite
                        ? 'Visit Website'
                        : 'Website Not Available',
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

  List<Marker> _buildMarkers() {
    final markers = <Marker>[];

    if (_userPosition != null) {
      markers.add(
        Marker(
          point: LatLng(
            _userPosition!.latitude,
            _userPosition!.longitude,
          ),
          width: 54,
          height: 54,
          child: const Icon(
            Icons.my_location,
            color: Colors.blue,
            size: 36,
          ),
        ),
      );
    }

    for (final institute in _institutes) {
      final latitude =
          institute['latitude'];

      final longitude =
          institute['longitude'];

      if (latitude is! num ||
          longitude is! num) {
        continue;
      }

      markers.add(
        Marker(
          point: LatLng(
            latitude.toDouble(),
            longitude.toDouble(),
          ),
          width: 48,
          height: 48,
          child: GestureDetector(
            onTap: () =>
                _showInstituteInfo(institute),
            child: const Icon(
              Icons.location_on,
              color: Color(0xFF006B3C),
              size: 40,
            ),
          ),
        ),
      );
    }

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText(
          'Nearby Institutes Map',
        ),
        backgroundColor:
            const Color(0xFF006B3C),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed:
                _isLoading ? null : _loadMapData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            AppText(
              'Loading nearby institutes...',
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 56,
              ),
              const SizedBox(height: 16),
              AppText(
                _errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _loadMapData,
                child: const AppText('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    final userLocation = LatLng(
      _userPosition!.latitude,
      _userPosition!.longitude,
    );

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: userLocation,
            initialZoom: 12.5,
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName:
                  'com.example.frontend',
            ),
            MarkerLayer(
              markers: _buildMarkers(),
            ),
          ],
        ),
        Positioned(
          left: 16,
          right: 16,
          top: 16,
          child: Card(
            child: Padding(
              padding:
                  const EdgeInsets.all(14),
              child: AppText(
                '${_institutes.length} nearby institutes found.\n'
                'Blue marker: your location · Green markers: institutes',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
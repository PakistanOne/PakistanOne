import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'package:pakistanone/features/education/services/nearby_institutes_service.dart';

class NearbyInstitutesTestScreen extends StatefulWidget {
  const NearbyInstitutesTestScreen({super.key});

  @override
  State<NearbyInstitutesTestScreen> createState() =>
      _NearbyInstitutesTestScreenState();
}

class _NearbyInstitutesTestScreenState
    extends State<NearbyInstitutesTestScreen> {
  bool _isLoading = false;

  String _message =
      'Press the button to load nearby institutes.';

  List<Map<String, dynamic>> _institutes = [];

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

  Future<void> _loadNearbyInstitutes() async {
    setState(() {
      _isLoading = true;
      _institutes = [];
      _message = 'Getting your location...';
    });

    try {
      final position =
          await _getCurrentPosition();

      if (!mounted) {
        return;
      }

      setState(() {
        _message =
            'Loading nearby institutes...';
      });

      final institutes =
          await NearbyInstitutesService
              .getNearbyInstitutes(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _institutes = institutes;
        _message = institutes.isEmpty
            ? 'No nearby institutes were found.'
            : '${institutes.length} nearby institutes found.';
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _message = 'Error: $error';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText(
          'Nearby Institutes Test',
        ),
        backgroundColor:
            const Color(0xFF006B3C),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.all(20),
            child: Column(
              children: [
                AppText(
                  _message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _isLoading
                      ? null
                      : _loadNearbyInstitutes,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.location_searching,
                        ),
                  label: AppText(
                    _isLoading
                        ? 'Please wait...'
                        : 'Load Nearby Institutes',
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 16,
              ),
              itemCount: _institutes.length,
              itemBuilder: (context, index) {
                final institute =
                    _institutes[index];

                final name =
                    institute['name']?.toString() ??
                    'Unknown institute';

                final category =
                    institute['category']
                            ?.toString() ??
                        'Unknown category';

                final distance =
                    institute['distanceKm'];

                final distanceText =
                    distance is num
                        ? '${distance.toStringAsFixed(2)} km away'
                        : 'Distance unavailable';

                return Card(
                  margin:
                      const EdgeInsets.only(
                    bottom: 12,
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor:
                          Color(0xFFE2F3E9),
                      child: Icon(
                        Icons.school,
                        color:
                            Color(0xFF006B3C),
                      ),
                    ),
                    title: AppText(
                      name,
                      style: const TextStyle(
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),
                    subtitle: AppText(
                      '$category\n$distanceText',
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
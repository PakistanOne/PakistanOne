import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'package:pakistanone/features/education/screens/education_home_screen.dart';

class EducationLocationGate extends StatefulWidget {
  const EducationLocationGate({super.key});

  @override
  State<EducationLocationGate> createState() =>
      _EducationLocationGateState();
}

class _EducationLocationGateState
    extends State<EducationLocationGate>
    with WidgetsBindingObserver {
  bool _isCheckingLocation = true;
  bool _showEducationScreen = false;
  bool _waitingForLocationSettings = false;
  bool _isPromptOpen = false;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkInitialLocationState();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  ) {
    if (state == AppLifecycleState.resumed &&
        _waitingForLocationSettings) {
      _waitingForLocationSettings = false;

      Future<void>.delayed(
        const Duration(milliseconds: 500),
        () {
          if (mounted) {
            _enableLocation();
          }
        },
      );
    }
  }

  bool _hasLocationPermission(
    LocationPermission permission,
  ) {
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  Future<void> _checkInitialLocationState() async {
    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      final permission =
          await Geolocator.checkPermission();

      // Location is already enabled and permission is granted.
      // Open the Education Home Screen directly.
      if (serviceEnabled &&
          _hasLocationPermission(permission)) {
        await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        );

        if (!mounted) {
          return;
        }

        setState(() {
          _isCheckingLocation = false;
          _showEducationScreen = true;
        });

        return;
      }

      // Location is disabled or permission is not granted.
      if (!mounted) {
        return;
      }

      setState(() {
        _isCheckingLocation = false;
      });

      await _showLocationPrompt();
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isCheckingLocation = false;
        _errorMessage = error
            .toString()
            .replaceFirst('Exception: ', '');
      });

      await _showLocationPrompt();
    }
  }

  Future<void> _showLocationPrompt() async {
    if (!mounted ||
        _showEducationScreen ||
        _isPromptOpen) {
      return;
    }

    _isPromptOpen = true;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              24,
              28,
              24,
              22,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE5F4EB),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    size: 38,
                    color: Color(0xFF006B3C),
                  ),
                ),

                const SizedBox(height: 20),

                const AppText(
                  'Find Institutes Near You',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF17211C),
                  ),
                ),

                const SizedBox(height: 10),

                const AppText(
                  'Allow location access to discover nearby schools, colleges, universities and coaching centres.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Color(0xFF69736D),
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      _enableLocation();
                    },
                    icon: const Icon(
                      Icons.my_location_rounded,
                    ),
                    label: const AppText(
                      'Enable Location',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          const Color(0xFF006B3C),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);

                    setState(() {
                      _showEducationScreen = true;
                    });
                  },
                  child: const AppText(
                    'Not Now',
                    style: TextStyle(
                      color: Color(0xFF69736D),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    _isPromptOpen = false;
  }

  Future<void> _enableLocation() async {
    if (_isCheckingLocation) {
      return;
    }

    setState(() {
      _isCheckingLocation = true;
      _errorMessage = null;
    });

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _waitingForLocationSettings = true;

        setState(() {
          _isCheckingLocation = false;
        });

        await Geolocator.openLocationSettings();
        return;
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
          'Location permission is permanently denied. Enable it from app settings.',
        );
      }

      await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isCheckingLocation = false;
        _showEducationScreen = true;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isCheckingLocation = false;
        _errorMessage = error
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showEducationScreen) {
      return const EducationHomeScreen();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: _isCheckingLocation
                ? const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        color: Color(0xFF006B3C),
                      ),
                      SizedBox(height: 18),
                      AppText(
                        'Checking your location...',
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_off_outlined,
                        size: 65,
                        color: Color(0xFF006B3C),
                      ),

                      const SizedBox(height: 18),

                      AppText(
                        _errorMessage ??
                            'Location access is required to show nearby institutes.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 22),

                      FilledButton.icon(
                        onPressed: _enableLocation,
                        icon: const Icon(
                          Icons.my_location,
                        ),
                        label: const AppText(
                          'Enable Location',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor:
                              const Color(0xFF006B3C),
                          foregroundColor: Colors.white,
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
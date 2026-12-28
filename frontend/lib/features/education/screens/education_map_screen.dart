import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../services/institutes_service.dart';
import '../widgets/education_view_switch.dart';
import 'institute_directory_map_screen.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class EducationMapScreen extends StatefulWidget {
  const EducationMapScreen({super.key});

  @override
  State<EducationMapScreen> createState() => _EducationMapScreenState();
}

class _EducationMapScreenState extends State<EducationMapScreen> {
  static const _abbottabadLatitude = 34.1688;
  static const _abbottabadLongitude = 73.2215;

  List<Institute>? _institutes;
  Position? _position;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<Position?> _optionalPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return null;
      }
      return await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 10),
            ),
          );
    } catch (_) {
      return null;
    }
  }

  Future<void> _load() async {
    setState(() {
      _institutes = null;
      _error = null;
    });
    try {
      final position = await _optionalPosition();
      final latitude = position?.latitude ?? _abbottabadLatitude;
      final longitude = position?.longitude ?? _abbottabadLongitude;
      final lists = await Future.wait([
        for (final category in ['university', 'college', 'school', 'coaching'])
          InstitutesService.fetchInstitutesByCategory(
            category: category,
            userLatitude: latitude,
            userLongitude: longitude,
          ),
      ]);
      final unique = <String, Institute>{};
      for (final institute in lists.expand((items) => items)) {
        unique[institute.id.isEmpty ? institute.name : institute.id] =
            institute;
      }
      if (mounted) {
        setState(() {
          _position = position;
          _institutes = unique.values.toList();
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to load education locations.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final institutes = _institutes;
    if (institutes != null) {
      return InstituteDirectoryMapScreen(
        title: 'Education',
        studyIcon: Icons.school_rounded,
        institutes: institutes,
        position: _position,
        showDashboardSwitch: true,
      );
    }

    return Scaffold(
      appBar: AppBar(title: const AppText('Education services')),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            EducationViewSwitch(
              mapSelected: true,
              onSwitch: () => Navigator.pop(context),
            ),
            Expanded(
              child: Center(
                child: _error == null
                    ? const CircularProgressIndicator()
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppText(_error!),
                          const SizedBox(height: 10),
                          TextButton.icon(
                            onPressed: _load,
                            icon: const Icon(Icons.refresh),
                            label: const AppText('Try again'),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

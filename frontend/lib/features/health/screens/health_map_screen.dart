import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../services/health_service.dart';
import '../widgets/health_ui.dart';
import '../widgets/health_view_switch.dart';
import 'health_facility_detail_screen.dart';
import 'health_facility_map_view.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class HealthMapScreen extends StatefulWidget {
  const HealthMapScreen({super.key});

  @override
  State<HealthMapScreen> createState() => _HealthMapScreenState();
}

class _HealthMapScreenState extends State<HealthMapScreen> {
  List<HealthFacility> _facilities = const [];
  Position? _position;
  String? _error;
  bool _loading = true;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _load();
    _locate();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final lists = await Future.wait([
        HealthService.fetchFacilitiesByCategory(category: 'hospital'),
        HealthService.fetchFacilitiesByCategory(category: 'clinic'),
      ]);
      if (mounted) {
        setState(() => _facilities = lists.expand((list) => list).toList());
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to load health facility locations.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _locate({bool reportError = false}) async {
    setState(() => _locating = true);
    try {
      final position = await healthPosition();
      if (mounted) setState(() => _position = position);
    } catch (_) {
      if (mounted && reportError) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: AppText('Could not get your current location.')),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _openDetails(HealthFacility facility) {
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const AppText('Health services')),
    body: SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 16),
          HealthViewSwitch(
            mapSelected: true,
            onSwitch: () => Navigator.pop(context),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                children: [
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_error != null)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          AppText(_error!, textAlign: TextAlign.center),
                          const SizedBox(height: 10),
                          TextButton.icon(
                            onPressed: _load,
                            icon: const Icon(Icons.refresh),
                            label: const AppText('Try again'),
                          ),
                        ],
                      ),
                    )
                  else
                    HealthFacilityMapView(
                      facilities: _facilities,
                      position: _position,
                      onLocate: _locating ? null : () => _locate(reportError: true),
                      onDetails: _openDetails,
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

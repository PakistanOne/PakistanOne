import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/services/alerts_push.dart';
import 'package:pakistanone/features/alerts/services/safety_api.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class AlertsPreferencesScreen extends StatefulWidget {
  const AlertsPreferencesScreen({super.key, this.placesOnly = false});
  final bool placesOnly;

  @override
  State<AlertsPreferencesScreen> createState() =>
      _AlertsPreferencesScreenState();
}

class _AlertsPreferencesScreenState extends State<AlertsPreferencesScreen> {
  static const _api = SafetyApi();
  late Future<SafetyData> _data = _api.data('/preferences');
  bool _busy = false;
  String? _message;

  Future<void> _change(String path, String method, SafetyData body) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final updated = await _api.write('/preferences$path', method, body);
      if (!mounted) return;
      setState(() => _data = Future.value(updated));
      if (body['pushEnabled'] == true) {
        final ready = await AlertsPush.register(requestPermission: true);
        if (mounted) {
          setState(
            () => _message = ready
                ? 'This device is registered.'
                : 'Preference saved. Device registration is unavailable. Check Android notification permissions and Firebase setup.',
          );
        }
      } else if (body['pushEnabled'] == false) {
        await AlertsPush.unregister();
      } else if (body['locationEnabled'] == true) {
        await AlertsPush.refresh();
      }
    } catch (error) {
      if (mounted) setState(() => _message = alertsError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addPlace(bool locationAllowed) async {
    var label = '', latitude = '', longitude = '';
    final result = await showDialog<SafetyData>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const AppText('Save a place'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  maxLength: 80,
                  onChanged: (value) => label = value,
                  decoration: InputDecoration(labelText: 'Place name'.tr(context)),
                ),
                TextFormField(
                  key: ValueKey('lat-$latitude'),
                  initialValue: latitude,
                  onChanged: (value) => latitude = value,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: InputDecoration(labelText: 'Latitude'.tr(context)),
                ),
                TextFormField(
                  key: ValueKey('lng-$longitude'),
                  initialValue: longitude,
                  onChanged: (value) => longitude = value,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: InputDecoration(labelText: 'Longitude'.tr(context)),
                ),
                if (locationAllowed)
                  TextButton.icon(
                    onPressed: () async {
                      try {
                        var permission = await Geolocator.checkPermission();
                        if (permission == LocationPermission.denied) {
                          permission = await Geolocator.requestPermission();
                        }
                        if (permission != LocationPermission.always &&
                            permission != LocationPermission.whileInUse) {
                          throw StateError(
                            'Location permission is unavailable.',
                          );
                        }
                        final point = await Geolocator.getCurrentPosition(
                          locationSettings: const LocationSettings(
                            timeLimit: Duration(seconds: 8),
                          ),
                        );
                        if (context.mounted) {
                          update(() {
                            latitude = point.latitude.toString();
                            longitude = point.longitude.toString();
                          });
                        }
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: AppText(
                                'Location unavailable. Enter coordinates manually.',
                              ),
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.my_location),
                    label: const AppText('Use current location'),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const AppText('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final lat = double.tryParse(latitude),
                    lng = double.tryParse(longitude);
                if (label.trim().isEmpty ||
                    lat == null ||
                    lng == null ||
                    !lat.isFinite ||
                    !lng.isFinite ||
                    lat.abs() > 90 ||
                    lng.abs() > 180) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: AppText('Enter a name and valid coordinates.'),
                    ),
                  );
                  return;
                }
                Navigator.pop(context, {
                  'label': label.trim(),
                  'latitude': lat,
                  'longitude': lng,
                });
              },
              child: const AppText('Save'),
            ),
          ],
        ),
      ),
    );
    if (mounted && result != null) await _change('/places', 'POST', result);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: AppText(widget.placesOnly ? 'Saved Places' : 'Alerts Settings'),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
    body: FutureBuilder<SafetyData>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snapshot.data;
        if (data == null) {
          return Center(
            child: TextButton(
              onPressed: () =>
                  setState(() => _data = _api.data('/preferences')),
              child: AppText(alertsError(snapshot.error)),
            ),
          );
        }
        final places = safetyRows(data['places']);
        return ListView(
          padding: const EdgeInsets.all(14),
          children: [
            if (_busy) const LinearProgressIndicator(),
            if (_message != null) ListTile(title: AppText(_message!)),
            if (!widget.placesOnly) ...[
              SwitchListTile(
                title: const AppText('Push notifications'),
                value: data['pushEnabled'] == true,
                onChanged: _busy
                    ? null
                    : (value) => _change('', 'PATCH', {'pushEnabled': value}),
              ),
              if (data['pushEnabled'] == true)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _change('', 'PATCH', {'pushEnabled': true}),
                  child: const AppText('Retry device registration'),
                ),
              SwitchListTile(
                title: const AppText('Use location for nearby alerts'),
                value: data['locationEnabled'] == true,
                subtitle: const AppText(
                  'Nearby push uses a location from the last 24 hours. '
                  'Open Alerts and tap Use my location to refresh it.',
                ),
                onChanged: _busy
                    ? null
                    : (value) =>
                          _change('', 'PATCH', {'locationEnabled': value}),
              ),
              const Divider(),
              ListTile(
                title: const AppText('Activity privacy'),
                subtitle: const AppText(
                  'Hide earlier interactions from My Activity. Announcement history and moderation records are retained.',
                ),
              ),
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _change('/history', 'PUT', {
                        'hidden': data['historyHiddenBefore'] == null,
                      }),
                child: AppText(
                  data['historyHiddenBefore'] == null
                      ? 'Hide earlier activity'
                      : 'Restore earlier activity',
                ),
              ),
              const Divider(),
            ],
            AppText(
              'Saved Places',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (places.isEmpty)
              const ListTile(title: AppText('No saved places')),
            for (final place in places)
              ListTile(
                leading: const Icon(Icons.place_outlined),
                title: AppText(place['label'] as String),
                subtitle: AppText(
                  '${place['latitude']}, ${place['longitude']}',
                ),
                trailing: IconButton(
                  onPressed: _busy
                      ? null
                      : () => _change('/places/${place['_id']}', 'DELETE', {}),
                  tooltip: 'Remove saved place'.tr(context),
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
            FilledButton.icon(
              onPressed: _busy || places.length >= 20
                  ? null
                  : () => _addPlace(data['locationEnabled'] == true),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const AppText('Add place'),
            ),
          ],
        );
      },
    ),
  );
}

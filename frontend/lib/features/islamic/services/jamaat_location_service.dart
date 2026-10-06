import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

class JamaatLocationService {
  static const _native = MethodChannel('pakistanone/location');
  static bool usable(Position? position, {DateTime? now}) {
    if (position == null ||
        !position.latitude.isFinite ||
        !position.longitude.isFinite ||
        position.latitude.abs() > 90 ||
        position.longitude.abs() > 180 ||
        !position.accuracy.isFinite ||
        position.accuracy < 0 ||
        position.accuracy > 5000) {
      return false;
    }
    final age = (now ?? DateTime.now()).difference(position.timestamp);
    return age >= const Duration(minutes: -1) &&
        age <= const Duration(minutes: 10);
  }

  static Future<Position> current() async {
    if (!await Geolocator.isLocationServiceEnabled().timeout(
      const Duration(seconds: 3),
    )) {
      throw Exception(
        'Location is turned off. Enable it in Location Settings, then try again.',
      );
    }
    var permission = await Geolocator.checkPermission().timeout(
      const Duration(seconds: 3),
    );
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception(
        'Allow location access in App Permissions, then try again.',
      );
    }

    try {
      final cached = await Geolocator.getLastKnownPosition().timeout(
        const Duration(seconds: 2),
      );
      if (usable(cached)) return cached!;
    } catch (_) {
      /* Continue with a bounded current request. */
    }
    try {
      final current = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 6),
        ),
      );
      if (usable(current)) return current;
    } on PermissionDeniedException {
      throw Exception(
        'Allow location access in App Permissions, then try again.',
      );
    } on LocationServiceDisabledException {
      throw Exception(
        'Location is turned off. Enable it in Location Settings, then try again.',
      );
    } catch (_) {
      /* Android network/GPS can work when fused location cannot. */
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final raw = await _native
            .invokeMapMethod<String, dynamic>('current')
            .timeout(const Duration(seconds: 9));
        if (raw != null) {
          final position = Position(
            latitude: (raw['latitude'] as num).toDouble(),
            longitude: (raw['longitude'] as num).toDouble(),
            accuracy: (raw['accuracy'] as num).toDouble(),
            timestamp: DateTime.fromMillisecondsSinceEpoch(
              (raw['timestamp'] as num).toInt(),
            ),
            altitude: 0,
            altitudeAccuracy: 0,
            heading: 0,
            headingAccuracy: 0,
            speed: 0,
            speedAccuracy: 0,
          );
          if (usable(position)) return position;
        }
      } catch (_) {
        /* Always leave the loading state if all providers fail. */
      }
    }
    throw Exception(
      'Your phone could not provide a location. Enable Precise location in App Permissions and Location accuracy in Location Settings, then try again near a window or outdoors.',
    );
  }
}

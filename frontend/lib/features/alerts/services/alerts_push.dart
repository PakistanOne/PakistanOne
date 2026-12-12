import 'dart:async';

import 'package:flutter/material.dart';
import '../screens/blood_requests_screen.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/alerts/models/community_alert.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';

class AlertsPush {
  static const _channel = MethodChannel('pakistanone/alerts_firebase');
  static const _api = AlertsApi();
  static String? _token;
  static int _generation = 0;
  static Future<bool>? _registering;

  static Future<bool> register({
    bool requestPermission = false,
    LatLng? location,
  }) {
    final current = _registering;
    if (current != null) return current;
    return _registering = _register(
      requestPermission,
      location,
    ).whenComplete(() => _registering = null);
  }

  static Future<bool> _register(
    bool requestPermission,
    LatLng? location,
  ) async {
    final generation = _generation;
    try {
      final token = await _channel
          .invokeMethod<String>('token', requestPermission)
          .timeout(const Duration(seconds: 25));
      if (token == null || generation != _generation) return false;
      final settings = (await _api.request('/preferences', {}))['data'];
      if (settings['pushEnabled'] != true && !await _bloodOptIn()) {
        return false;
      }
      final point = settings['locationEnabled'] == true
          ? location ?? await _currentLocation()
          : null;
      if (generation != _generation) return false;
      final old = _token;
      await _api.request(
        '/devices',
        {},
        method: 'PUT',
        body: {
          'token': token,
          if (point != null)
            'location': {
              'latitude': point.latitude,
              'longitude': point.longitude,
            },
        },
      );
      if (generation != _generation) {
        await _delete(token);
        return false;
      }
      _token = token;
      if (old != null && old != token) await _delete(old);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<LatLng?> _currentLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return null;
      }
      final point = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 5),
        ),
      );
      return LatLng(point.latitude, point.longitude);
    } catch (_) {
      return null;
    }
  }

  static Future<void> _delete(String token) => _api
      .request('/devices', {}, method: 'DELETE', body: {'token': token})
      .timeout(const Duration(seconds: 2));

  static Future<void> unregister() async {
    _generation++;
    final token = _token;
    _token = null;
    if (token != null) {
      try {
        await _delete(token);
      } catch (_) {
        /* The server may be offline. */
      }
    }
    try {
      await _channel
          .invokeMethod<void>('clear')
          .timeout(const Duration(seconds: 2));
    } catch (_) {
      // Sign-out must remain available without Firebase or connectivity.
    }
  }

  static void attach(BuildContext context) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'tokenChanged') await refresh();
      if (call.method == 'openAlert') {
        if (context.mounted) await _open(context, call.arguments);
      }
    });
    unawaited(_consume(context));
    unawaited(refresh());
  }

  static void detach() => _channel.setMethodCallHandler(null);

  static Future<bool> _bloodOptIn() async {
    final result = await _api.request('/blood/profile', {});
    final profile = result['data'];
    return profile['donorAlerts'] == true || profile['shareAlerts'] == true;
  }

  static Future<void> refresh({LatLng? location}) async {
    try {
      final response = await _api.request('/preferences', {});
      if (response['data']['pushEnabled'] == true || await _bloodOptIn()) {
        await register(location: location);
      }
    } catch (_) {
      // The dashboard can load before the user has CNIC approval.
    }
  }

  static Future<void> _consume(BuildContext context) async {
    try {
      final id = await _channel.invokeMethod<String>('takeAlert');
      if (context.mounted) await _open(context, id);
    } catch (_) {
      // Non-Android builds do not have the native channel.
    }
  }

  static Future<void> _open(BuildContext context, Object? id) async {
    if (id is String && RegExp(r'^blood:[a-fA-F0-9]{24}$').hasMatch(id)) {
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => BloodRequestDetailsScreen(id: id.substring(6)),
        ),
      );
      return;
    }
    if (id is! String || !RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(id)) return;
    final generation = _generation;
    LatLng? viewer;
    try {
      final preferences = await _api.request('/preferences', {});
      if (preferences['data']['pushEnabled'] != true) return;
      if (preferences['data']['locationEnabled'] == true) {
        final permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse) {
          final point = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              timeLimit: Duration(seconds: 4),
            ),
          );
          viewer = LatLng(point.latitude, point.longitude);
        }
      }
    } catch (_) {
      // The guarded details API still enforces session and audience eligibility.
    }
    if (context.mounted && generation == _generation) {
      unawaited(
        Navigator.pushNamed(
          context,
          RouteNames.alertDetails,
          arguments: AlertDetailsArguments(id, viewer: viewer),
        ),
      );
    }
  }
}

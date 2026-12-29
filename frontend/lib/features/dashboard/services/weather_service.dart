import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:pakistanone/core/network/api_config.dart';
import 'package:pakistanone/core/utils/secure_storage_util.dart';

class LocationPermissionUnavailable implements Exception {
  const LocationPermissionUnavailable();
}

class WeatherService {
  // Get current GPS location
  static Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw const LocationPermissionUnavailable();
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  // Fetch weather data using lat/lng
  static Future<({String? city, num temperature})> getWeather(
    double lat,
    double lon,
  ) async {
    final token = await SecureStorageUtil.getToken();
    if (token == null || token.isEmpty) {
      throw StateError('Sign in to load weather.');
    }
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/weather/current'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'latitude': double.parse(lat.toStringAsFixed(2)),
            'longitude': double.parse(lon.toStringAsFixed(2)),
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw StateError('Weather unavailable.');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final city = data['city'] as String?;
    return (
      city: city?.trim().isEmpty == true ? null : city,
      temperature: data['temperature'] as num,
    );
  }

  static Future<String?> getLocality(Position position) async {
    try {
      final city = await const MethodChannel('pakistanone/weather_location')
          .invokeMethod<String>('locality', {
            'latitude': double.parse(position.latitude.toStringAsFixed(2)),
            'longitude': double.parse(position.longitude.toStringAsFixed(2)),
          })
          .timeout(const Duration(seconds: 5));
      return city == null || city.trim().isEmpty ? null : city.trim();
    } on Exception {
      return null;
    }
  }
}

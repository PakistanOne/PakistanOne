import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pakistanone/core/network/api_config.dart';

class HealthFacility {
  final String id;
  final String facilityId;
  final String category;
  final String name;
  final String city;
  final String address;
  final String website;
  final String description;
  final String openingHours;
  final List<String> phones;
  final List<String> emails;
  final List<String> departments;
  final List<String> services;
  final List<String> sourceUrls;
  final double? latitude;
  final double? longitude;
  final String locationSourceUrl;
  final DateTime? lastCrawledAt;

  const HealthFacility({
    required this.id,
    required this.facilityId,
    required this.category,
    required this.name,
    required this.city,
    required this.address,
    required this.website,
    required this.description,
    required this.openingHours,
    required this.phones,
    required this.emails,
    required this.departments,
    required this.services,
    required this.sourceUrls,
    required this.latitude,
    required this.longitude,
    required this.locationSourceUrl,
    required this.lastCrawledAt,
  });

  factory HealthFacility.fromJson(Map<String, dynamic> json) {
    return HealthFacility(
      id: json['_id']?.toString() ?? '',
      facilityId: json['facilityId']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Health facility',
      city: json['city']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      website: json['website']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      openingHours: json['openingHours']?.toString() ?? '',
      phones: _strings(json['phones']),
      emails: _strings(json['emails']),
      departments: _strings(json['departments']),
      services: _strings(json['services']),
      sourceUrls: _strings(json['sourceUrls']),
      latitude: double.tryParse('${json['latitude']}'),
      longitude: double.tryParse('${json['longitude']}'),
      locationSourceUrl:
          json['locationSourceUrl']?.toString() ?? '',
      lastCrawledAt:
          DateTime.tryParse('${json['lastCrawledAt']}'),
    );
  }

  static List<String> _strings(dynamic value) {
    if (value is! List) return [];

    return value
        .where((item) => item != null)
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  bool get hasLocation =>
      latitude != null &&
      longitude != null &&
      latitude!.isFinite &&
      longitude!.isFinite &&
      latitude! >= -90 &&
      latitude! <= 90 &&
      longitude! >= -180 &&
      longitude! <= 180;

  bool get hasPhone => phones.isNotEmpty;
  bool get hasEmail => emails.isNotEmpty;
  bool get hasDepartments => departments.isNotEmpty;
  bool get hasServices => services.isNotEmpty;
}

class HealthService {
  static Future<dynamic> _get(Uri uri) async {
    final response = await http.get(uri).timeout(
          Duration(milliseconds: ApiConfig.receiveTimeout),
        );

    dynamic body;

    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw const FormatException(
        'The server returned an invalid response.',
      );
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      final message = body is Map
          ? body['message']?.toString()
          : null;

      throw Exception(
        message ?? 'Unable to load health information.',
      );
    }

    return body;
  }

  static Future<List<HealthFacility>>
      fetchFacilitiesByCategory({
    required String category,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/health/facilities',
    ).replace(
      queryParameters: {'category': category},
    );

    final body = await _get(uri);
    final data = body is List
        ? body
        : body is Map
            ? body['data']
            : null;

    if (data is! List) {
      throw const FormatException(
        'The facility list is missing.',
      );
    }

    return data
        .whereType<Map>()
        .map(
          (item) => HealthFacility.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  static Future<List<HealthFacility>> fetchHospitals() {
    return fetchFacilitiesByCategory(category: 'hospital');
  }

  static Future<HealthFacility> fetchFacilityById(
    String facilityId,
  ) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/health/facilities/'
      '${Uri.encodeComponent(facilityId)}',
    );

    final body = await _get(uri);
    final data = body is Map ? body['data'] : null;

    if (data is! Map) {
      throw const FormatException(
        'Facility details are missing.',
      );
    }

    return HealthFacility.fromJson(
      Map<String, dynamic>.from(data),
    );
  }
}
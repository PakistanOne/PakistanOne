import '../../../core/network/api_config.dart';
import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class Institute {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String address;
  final String city;
  final String province;
  final String country;
  final String contact;
  final String admissionsContact;
  final String website;
  final String email;
  final double latitude;
  final double longitude;
  final String admissionInfo;
  final String admissionStatus;
  final String feeRange;
  final Map<String, dynamic> feeStructure;
  final List<dynamic> programs;
  final List<dynamic> coursesOffered;
  final List<dynamic> scholarships;
  final List<dynamic> admissionUpdates;

  double distanceInMeters;

  Institute({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.category,
    required this.address,
    required this.city,
    required this.province,
    required this.country,
    required this.contact,
    required this.admissionsContact,
    required this.website,
    required this.email,
    required this.latitude,
    required this.longitude,
    required this.admissionInfo,
    required this.admissionStatus,
    required this.feeRange,
    required this.feeStructure,
    required this.programs,
    required this.coursesOffered,
    required this.scholarships,
    required this.admissionUpdates,
    this.distanceInMeters = 0,
  });

  factory Institute.fromJson(
    Map<String, dynamic> json,
  ) {
    return Institute(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown Institute',
      imageUrl: json['imageUrl']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      province: json['province']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      contact: json['contact']?.toString() ?? '',
      admissionsContact:
          json['admissionsContact']?.toString() ?? '',
      website: json['website']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      admissionInfo:
          json['admissionInfo']?.toString() ?? '',
      admissionStatus:
          json['admissionStatus']?.toString() ?? 'unknown',
      feeRange: json['feeRange']?.toString() ?? '',
      feeStructure: json['feeStructure']
              is Map<String, dynamic>
          ? Map<String, dynamic>.from(
              json['feeStructure'],
            )
          : {},
      programs: json['programs'] is List
          ? List<dynamic>.from(json['programs'])
          : [],
      coursesOffered: json['coursesOffered'] is List
          ? List<dynamic>.from(json['coursesOffered'])
          : [],
      scholarships: json['scholarships'] is List
          ? List<dynamic>.from(json['scholarships'])
          : [],
      admissionUpdates:
          json['admissionUpdates'] is List
              ? List<dynamic>.from(
                  json['admissionUpdates'],
                )
              : [],
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value?.toString() ?? '',
        ) ??
        0;
  }

  bool get hasValidLocation {
    return latitude != 0 && longitude != 0;
  }

  String get formattedDistance {
    if (distanceInMeters <= 0) {
      return 'Distance unavailable';
    }

    if (distanceInMeters < 1000) {
      return '${distanceInMeters.round()} m away';
    }

    final kilometres =
        distanceInMeters / 1000;

    return '${kilometres.toStringAsFixed(1)} km away';
  }

  void calculateDistance({
    required double userLatitude,
    required double userLongitude,
  }) {
    if (!hasValidLocation) {
      distanceInMeters = double.infinity;
      return;
    }

    distanceInMeters =
        Geolocator.distanceBetween(
      userLatitude,
      userLongitude,
      latitude,
      longitude,
    );
  }
}

class InstitutesService {
  static const String _baseUrl =
      ApiConfig.gatewayUrl;

  static Future<List<Institute>>
      fetchInstitutesByCategory({
    required String category,
    required double userLatitude,
    required double userLongitude,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/api/institutes?category=$category',
    );

    final response = await http
        .get(
          uri,
          headers: const {
            'Content-Type': 'application/json',
          },
        )
        .timeout(
          const Duration(seconds: 25),
        );

    dynamic decodedBody;

    try {
      decodedBody = jsonDecode(response.body);
    } catch (_) {
      throw const FormatException(
        'The server returned an invalid response.',
      );
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      String message =
          'Unable to load institutes.';

      if (decodedBody is Map<String, dynamic>) {
        message =
            decodedBody['message']?.toString() ??
            decodedBody['error']?.toString() ??
            message;
      }

      throw Exception(message);
    }

    List<dynamic> instituteList;

    if (decodedBody is List) {
      instituteList = decodedBody;
    } else if (decodedBody is Map<String, dynamic>) {
      final possibleList =
          decodedBody['institutes'] ??
          decodedBody['data'] ??
          decodedBody['results'];

      if (possibleList is List) {
        instituteList = possibleList;
      } else {
        instituteList = [];
      }
    } else {
      instituteList = [];
    }

    final institutes = instituteList
        .whereType<Map>()
        .map(
          (item) => Institute.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();

    for (final institute in institutes) {
      institute.calculateDistance(
        userLatitude: userLatitude,
        userLongitude: userLongitude,
      );
    }

    institutes.sort(
      (first, second) =>
          first.distanceInMeters.compareTo(
        second.distanceInMeters,
      ),
    );

    return institutes;
  }

  static Future<Institute> fetchInstituteById(
    String instituteId,
  ) async {
    final uri = Uri.parse(
      '$_baseUrl/api/institutes/$instituteId',
    );

    final response = await http
        .get(uri)
        .timeout(
          const Duration(seconds: 25),
        );

    dynamic decodedBody;

    try {
      decodedBody = jsonDecode(response.body);
    } catch (_) {
      throw const FormatException(
        'The server returned an invalid response.',
      );
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw Exception(
        'Unable to load institute details.',
      );
    }

    if (decodedBody is Map<String, dynamic>) {
      final data =
          decodedBody['institute'] ??
          decodedBody['data'] ??
          decodedBody;

      if (data is Map) {
        return Institute.fromJson(
          Map<String, dynamic>.from(data),
        );
      }
    }

    throw const FormatException(
      'Institute details were not found.',
    );
  }
}

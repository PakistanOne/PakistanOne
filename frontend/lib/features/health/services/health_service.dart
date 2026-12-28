import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pakistanone/core/localization/app_localizations.dart';
import 'package:pakistanone/core/network/api_config.dart';

// ============================================================
// HEALTH FACILITY MODEL
// ============================================================

class HealthFacility {
  final String id;
  final String imageUrl;
  final String imageSourceUrl;
  final String facilityId;
  final String ownership;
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
    this.imageUrl = '',
    this.imageSourceUrl = '',
    required this.facilityId,
    this.ownership = '',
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
      imageUrl: json['imageUrl']?.toString() ?? '',
      imageSourceUrl: json['imageSourceUrl']?.toString() ?? '',
      id: json['_id']?.toString() ?? '',
      facilityId: json['facilityId']?.toString() ?? '',
      ownership: json['ownership']?.toString() ?? '',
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
      locationSourceUrl: json['locationSourceUrl']?.toString() ?? '',
      lastCrawledAt: DateTime.tryParse('${json['lastCrawledAt']}'),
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

// ============================================================
// MEDICINE MODEL
// ============================================================

class Medicine {
  final String id;
  final String imageUrl;
  final String imageSourceUrl;
  final String formula;
  final String productName;
  final String registrationNumber;
  final String manufacturer;
  final String category;
  final String packSize;
  final double? price;
  final String priceText;
  final String effectiveFrom;
  final String source;
  final String sourceUrl;
  final String? barcode;
  final DateTime? crawledAt;

  const Medicine({
    required this.id,
    this.imageUrl = '',
    this.imageSourceUrl = '',
    required this.formula,
    required this.productName,
    required this.registrationNumber,
    required this.manufacturer,
    required this.category,
    required this.packSize,
    required this.price,
    required this.priceText,
    required this.effectiveFrom,
    required this.source,
    required this.sourceUrl,
    required this.barcode,
    required this.crawledAt,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) {
    double? parsedPrice;

    final rawPrice = json['price'];

    if (rawPrice is num) {
      parsedPrice = rawPrice.toDouble();
    } else if (rawPrice != null) {
      parsedPrice = double.tryParse(
        rawPrice.toString().replaceAll(',', '').trim(),
      );
    }

    return Medicine(
      imageUrl: json['imageUrl']?.toString() ?? '',
      imageSourceUrl: json['imageSourceUrl']?.toString() ?? '',
      id: (json['_id'] ?? json['medicineId'])?.toString() ?? '',
      formula: json['formula']?.toString() ?? '',
      productName: json['productName']?.toString() ?? 'Medicine',
      registrationNumber: json['registrationNumber']?.toString() ?? '',
      manufacturer: json['manufacturer']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      packSize: json['packSize']?.toString() ?? '',
      price: parsedPrice,
      priceText: json['priceText']?.toString() ?? '',
      effectiveFrom: json['effectiveFrom']?.toString() ?? '',
      source: json['source']?.toString() ?? '',
      sourceUrl: json['sourceUrl']?.toString() ?? '',
      barcode: json['barcode']?.toString(),
      crawledAt: json['crawledAt'] == null
          ? null
          : DateTime.tryParse(json['crawledAt'].toString()),
    );
  }

  bool get hasBarcode =>
      barcode != null && barcode!.trim().isNotEmpty && barcode != 'null';
}

// ============================================================
// MEDICINE REVIEW MODEL
// ============================================================

class MedicineReview {
  final String id;
  final String imageUrl;
  final String imageSourceUrl;
  final String userId;
  final int rating;
  final String feedback;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const MedicineReview({
    required this.id,
    this.imageUrl = '',
    this.imageSourceUrl = '',
    required this.userId,
    required this.rating,
    required this.feedback,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MedicineReview.fromJson(Map<String, dynamic> json) {
    final rawRating = json['rating'];

    int parsedRating = 0;

    if (rawRating is num) {
      parsedRating = rawRating.toInt();
    } else {
      parsedRating = int.tryParse(rawRating?.toString() ?? '') ?? 0;
    }

    return MedicineReview(
      imageUrl: json['imageUrl']?.toString() ?? '',
      imageSourceUrl: json['imageSourceUrl']?.toString() ?? '',
      id: json['_id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? 'User',
      rating: parsedRating,
      feedback: json['feedback']?.toString() ?? '',
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'].toString()),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.tryParse(json['updatedAt'].toString()),
    );
  }
}

// ============================================================
// MEDICINE FEEDBACK SUMMARY
// ============================================================

class MedicineFeedbackSummary {
  final Medicine medicine;
  final double averageRating;
  final int reviewCount;
  final List<MedicineReview> reviews;

  const MedicineFeedbackSummary({
    required this.medicine,
    required this.averageRating,
    required this.reviewCount,
    required this.reviews,
  });

  factory MedicineFeedbackSummary.fromJson(Map<String, dynamic> json) {
    final medicineJson = json['medicine'];

    final rawAverageRating = json['averageRating'];
    final rawReviewCount = json['reviewCount'];

    double averageRating = 0;

    if (rawAverageRating is num) {
      averageRating = rawAverageRating.toDouble();
    } else {
      averageRating = double.tryParse(rawAverageRating?.toString() ?? '') ?? 0;
    }

    int reviewCount = 0;

    if (rawReviewCount is num) {
      reviewCount = rawReviewCount.toInt();
    } else {
      reviewCount = int.tryParse(rawReviewCount?.toString() ?? '') ?? 0;
    }

    final rawReviews = json['reviews'];

    return MedicineFeedbackSummary(
      medicine: Medicine.fromJson(
        medicineJson is Map
            ? Map<String, dynamic>.from(medicineJson)
            : <String, dynamic>{},
      ),
      averageRating: averageRating,
      reviewCount: reviewCount,
      reviews: rawReviews is List
          ? rawReviews
                .whereType<Map>()
                .map(
                  (item) =>
                      MedicineReview.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : [],
    );
  }
}

// ============================================================
// BEST RATED MEDICINE MODEL
// ============================================================

class BestRatedMedicine {
  final Medicine medicine;
  final double averageRating;
  final int reviewCount;

  const BestRatedMedicine({
    required this.medicine,
    required this.averageRating,
    required this.reviewCount,
  });

  factory BestRatedMedicine.fromJson(Map<String, dynamic> json) {
    final rawRating = json['averageRating'];
    final rawCount = json['reviewCount'];

    double averageRating = 0;

    if (rawRating is num) {
      averageRating = rawRating.toDouble();
    } else {
      averageRating = double.tryParse(rawRating?.toString() ?? '') ?? 0;
    }

    int reviewCount = 0;

    if (rawCount is num) {
      reviewCount = rawCount.toInt();
    } else {
      reviewCount = int.tryParse(rawCount?.toString() ?? '') ?? 0;
    }

    return BestRatedMedicine(
      medicine: Medicine.fromJson(json),
      averageRating: averageRating,
      reviewCount: reviewCount,
    );
  }
}

// ============================================================
// HEALTH SERVICE
// ============================================================

class HealthService {
  // ==========================================================
  // COMMON GET REQUEST
  // ==========================================================

  static Future<dynamic> _get(Uri uri) async {
    final response = await http
        .get(uri)
        .timeout(Duration(milliseconds: ApiConfig.receiveTimeout));

    dynamic body;

    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw const FormatException('The server returned an invalid response.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = body is Map ? body['message']?.toString() : null;

      throw Exception(message ?? 'Unable to load health information.');
    }

    return body;
  }

  // ==========================================================
  // COMMON POST REQUEST
  // ==========================================================

  static Future<dynamic> _post(Uri uri, Map<String, dynamic> data) async {
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(data),
        )
        .timeout(Duration(milliseconds: ApiConfig.receiveTimeout));

    dynamic body;

    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw const FormatException('The server returned an invalid response.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = body is Map ? body['message']?.toString() : null;

      throw Exception(message ?? 'Unable to save health information.');
    }

    return body;
  }

  // ==========================================================
  // HEALTH FACILITIES
  // ==========================================================

  static Future<List<HealthFacility>> fetchFacilitiesByCategory({
    required String category,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/health/facilities',
    ).replace(queryParameters: {'category': category});

    final body = await _get(uri);

    final data = body is List
        ? body
        : body is Map
        ? body['data']
        : null;

    if (data is! List) {
      throw const FormatException('The facility list is missing.');
    }

    return data
        .whereType<Map>()
        .map((item) => HealthFacility.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<List<HealthFacility>> fetchHospitals() {
    return fetchFacilitiesByCategory(category: 'hospital');
  }

  static Future<HealthFacility> fetchFacilityById(String facilityId) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/health/facilities/'
      '${Uri.encodeComponent(facilityId)}',
    );

    final body = await _get(uri);

    final data = body is Map ? body['data'] : null;

    if (data is! Map) {
      throw const FormatException('Facility details are missing.');
    }

    return HealthFacility.fromJson(Map<String, dynamic>.from(data));
  }

  // ==========================================================
  // MEDICINE SEARCH
  // ==========================================================

  static Future<Map<String, dynamic>> askAssistant(String question) async {
    final body = await _post(
      Uri.parse('${ApiConfig.baseUrl}/health/assistant'),
      {'question': question, 'language': AppLocaleState.languageCode},
    );
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Assistant response is missing.');
    }
    return Map<String, dynamic>.from(body['data']);
  }

  static Future<List<Medicine>> searchMedicines(String query) async {
    final search = query.trim();

    if (search.isEmpty) {
      return [];
    }

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/health/medicines/search',
    ).replace(queryParameters: {'q': search});

    final body = await _get(uri);

    final data = body is Map ? body['medicines'] : null;

    if (data is! List) {
      throw const FormatException('The medicine list is missing.');
    }

    return data
        .whereType<Map>()
        .map((item) => Medicine.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  // ==========================================================
  // MEDICINE BARCODE LOOKUP
  // ==========================================================

  static Future<Medicine> fetchMedicineByBarcode(String barcode) async {
    final value = barcode.trim();

    if (value.isEmpty) {
      throw Exception('Barcode is required.');
    }

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/health/medicines/barcode/'
      '${Uri.encodeComponent(value)}',
    );

    final body = await _get(uri);

    final data = body is Map ? body['medicine'] : null;

    if (data is! Map) {
      throw const FormatException('Medicine details are missing.');
    }

    return Medicine.fromJson(Map<String, dynamic>.from(data));
  }

  // ==========================================================
  // GET MEDICINE REVIEWS
  // ==========================================================

  static Future<MedicineFeedbackSummary> fetchMedicineFeedback(
    String medicineId,
  ) async {
    final id = medicineId.trim();

    if (id.isEmpty) {
      throw Exception('Medicine ID is required.');
    }

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/health/medicines/'
      '${Uri.encodeComponent(id)}/feedback',
    );

    final body = await _get(uri);

    if (body is! Map) {
      throw const FormatException('Medicine feedback is missing.');
    }

    return MedicineFeedbackSummary.fromJson(Map<String, dynamic>.from(body));
  }

  // ==========================================================
  // SUBMIT / UPDATE MEDICINE REVIEW
  // ==========================================================

  static Future<void> submitMedicineFeedback({
    required String medicineId,
    required String userId,
    required int rating,
    required String feedback,
  }) async {
    final id = medicineId.trim();
    final user = userId.trim();
    final review = feedback.trim();

    if (id.isEmpty) {
      throw Exception('Medicine ID is required.');
    }

    if (user.isEmpty) {
      throw Exception('User ID is required.');
    }

    if (rating < 1 || rating > 5) {
      throw Exception('Rating must be between 1 and 5.');
    }

    if (review.isEmpty) {
      throw Exception('Please write your feedback.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/health/medicines/feedback');

    await _post(uri, {
      'medicineId': id,
      'userId': user,
      'rating': rating,
      'feedback': review,
    });
  }

  // ==========================================================
  // BEST RATED BY USERS
  // ==========================================================

  static Future<List<BestRatedMedicine>> fetchBestRatedMedicines() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/health/medicines/best-rated');

    final body = await _get(uri);

    final data = body is Map ? body['medicines'] : null;

    if (data is! List) {
      throw const FormatException('Best rated medicines are missing.');
    }

    return data
        .whereType<Map>()
        .map(
          (item) => BestRatedMedicine.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }
}

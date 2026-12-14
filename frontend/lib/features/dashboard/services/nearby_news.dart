import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:pakistanone/core/network/api_config.dart';

enum NewsCategory {
  local('Local news'),
  traffic('Traffic & transport'),
  weather('Weather'),
  safety('Public safety'),
  publicServices('Public services', 'public-services'),
  education('Education'),
  health('Health'),
  utilities('Utilities'),
  app('PakistanOne updates');

  const NewsCategory(this.label, [this.apiId]);
  final String label;
  final String? apiId;
}

class PakistanNewsItem {
  const PakistanNewsItem({
    required this.category,
    required this.headline,
    required this.summary,
    required this.time,
    this.articleUrl = '',
    this.place = '',
    this.source = '',
    this.distanceKm,
    this.cardLabel,
    this.markerCategory,
  });

  final NewsCategory category;
  final String headline, summary, time, articleUrl, place, source;
  final double? distanceKm;
  final String? cardLabel;
  final NewsCategory? markerCategory;
  String get label => (cardLabel ?? category.label).toUpperCase();
  String get caption {
    final distance = distanceKm;
    final locality = distance == null
        ? place
        : '~${distance.toStringAsFixed(1)} km';
    return [locality, time].where((part) => part.isNotEmpty).join(' · ');
  }

  factory PakistanNewsItem.fromJson(Map<String, dynamic> json) {
    final timestamp = DateTime.tryParse(json['timestamp'] as String? ?? '');
    final age = timestamp == null ? null : DateTime.now().difference(timestamp);
    final relative = switch (age) {
      null => '',
      _ when age.inMinutes < 1 => 'just now',
      _ when age.inHours < 1 => '${age.inMinutes} min ago',
      _ => '${age.inHours} h ago',
    };
    return PakistanNewsItem(
      category: NewsCategory.values.firstWhere(
        (value) => (value.apiId ?? value.name) == json['category'],
        orElse: () => NewsCategory.local,
      ),
      headline: json['headline'] as String,
      summary: json['summary'] as String? ?? '',
      time: json['timeKind'] == 'indexed' && relative.isNotEmpty
          ? 'Indexed $relative'
          : relative,
      articleUrl: json['url'] as String,
      place: json['place'] as String? ?? '',
      source: json['source'] as String? ?? '',
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    );
  }
}

const pakistanNewsItems = <PakistanNewsItem>[
  PakistanNewsItem(
    category: NewsCategory.app,
    cardLabel: 'Public services',
    markerCategory: NewsCategory.publicServices,
    headline: 'Digital public services become easier to access',
    summary:
        'Explore identity, passport, licence and citizen services from one organized place inside PakistanOne.',
    time: 'Featured update',
  ),
  PakistanNewsItem(
    category: NewsCategory.app,
    cardLabel: 'Education',
    markerCategory: NewsCategory.education,
    headline: 'Students can explore institutes and compare options',
    summary:
        'Search universities, colleges and schools, or use the guided university matching experience.',
    time: 'PakistanOne guide',
  ),
  PakistanNewsItem(
    category: NewsCategory.app,
    cardLabel: 'Utility bills',
    markerCategory: NewsCategory.utilities,
    headline: 'Keep everyday bill payments organized',
    summary:
        'Find electricity, gas, water, internet and mobile bill services through the new Bills hub.',
    time: 'Service update',
  ),
];

enum NewsArea {
  all('All four cities'),
  abbottabad('Abbottabad'),
  havelian('Havelian'),
  mansehra('Mansehra'),
  haripur('Haripur');

  const NewsArea(this.label);
  final String label;
}

class NearbyNews extends ChangeNotifier {
  static Future<String> loadPreview(String articleUrl) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/news/nearby/preview'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'url': articleUrl}),
          )
          .timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return (json['summary'] as String? ?? '').trim();
      }
    } on Exception {
      // The headline and source link are still available.
    }
    return '';
  }

  static const _storage = FlutterSecureStorage();
  static const _storageKey = 'nearby_news_preferences';
  NewsArea area = NewsArea.all;
  Set<NewsCategory> categories = NewsCategory.values.toSet();
  bool ready = false, loading = false;
  String? failure;
  List<PakistanNewsItem> articles = const [];
  int _requestId = 0;
  bool _disposed = false;
  Future<void> _pendingSave = Future.value();

  List<PakistanNewsItem> get visibleArticles =>
      articles.where((item) => categories.contains(item.category)).toList();
  List<PakistanNewsItem> get updates =>
      categories.contains(NewsCategory.app) ? pakistanNewsItems : const [];

  Future<void> initialize() async {
    try {
      final raw = await _storage.read(key: _storageKey);
      if (raw != null) {
        final saved = jsonDecode(raw) as Map<String, dynamic>;
        area = NewsArea.values.firstWhere(
          (value) => value.name == saved['coverageArea'],
          orElse: () => area,
        );
        final selected = saved['categories'];
        if (selected is List) {
          categories = NewsCategory.values
              .where((value) => selected.contains(value.name))
              .toSet();
        }
      }
    } catch (_) {
      // Use defaults if local preferences cannot be read.
    }
    if (_disposed) return;
    ready = true;
    await refresh();
  }

  Future<void> saveFilters(Set<NewsCategory> selected) async {
    categories = Set.of(selected);
    notifyListeners();
    await _save();
  }

  Future<void> selectArea(NewsArea selected) async {
    area = selected;
    await Future.wait([_save(), refresh(clear: true)]);
  }

  Future<void> _save() {
    final value = jsonEncode({
      'coverageArea': area.name,
      'categories': categories.map((category) => category.name).toList(),
    });
    final write = _pendingSave.then(
      (_) => _storage.write(key: _storageKey, value: value),
    );
    _pendingSave = write.catchError((Object _) {});
    return write;
  }

  Future<void> refresh({bool clear = false}) async {
    if (_disposed) return;
    final request = ++_requestId;
    loading = true;
    failure = null;
    if (clear) articles = const [];
    notifyListeners();
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/news/nearby'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'area': area.name, 'refresh': true}),
          )
          .timeout(const Duration(seconds: 16));
      if (_disposed || request != _requestId) return;
      if (response.statusCode != 200) {
        failure = switch (response.statusCode) {
          400 || 404 => 'This server needs the latest PakistanOne news update.',
          503 => 'Local news sources could not be reached. Try again shortly.',
          _ => 'The news request could not be completed. Try again.',
        };
        return;
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final results = (json['articles'] as List).cast<Map<String, dynamic>>();
      articles = results.map(PakistanNewsItem.fromJson).toList();
      if (json['stale'] == true) {
        failure = 'Showing saved headlines. The sources could not be reached.';
      }
    } catch (_) {
      if (!_disposed && request == _requestId) {
        failure =
            'Could not load news from PakistanOne. Check your connection and try again.';
      }
    } finally {
      if (!_disposed && request == _requestId) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

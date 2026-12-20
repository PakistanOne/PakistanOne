import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class AzkarScreen extends StatefulWidget {
  final http.Client? client;
  const AzkarScreen({super.key, this.client});
  @override
  State<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends State<AzkarScreen> {
  static const _green = Color(0xFF006B3C);
  static const _base = String.fromEnvironment(
    'API_GATEWAY_URL',
    defaultValue: 'https://pakistanone.kpitb.online',
  );
  late final http.Client _client;
  final _search = TextEditingController();
  List<Map<String, dynamic>> _duas = [];
  String _category = 'all';
  bool _loading = true;
  String? _error;
  @override
  void initState() {
    super.initState();
    _client = widget.client ?? http.Client();
    _load();
  }

  @override
  void dispose() {
    if (widget.client == null) _client.close();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await _client
          .get(Uri.parse('$_base/api/islamic/azkar'))
          .timeout(const Duration(seconds: 15));
      final body = jsonDecode(response.body);
      if (response.statusCode != 200 ||
          body is! Map ||
          body['success'] != true ||
          body['data'] is! List) {
        throw const FormatException();
      }
      final duas = (body['data'] as List)
          .map((d) => Map<String, dynamic>.from(d as Map))
          .toList();
      if (mounted) {
        setState(() {
          _duas = duas;
          if (_category != 'all' &&
              !duas.any((d) => d['category'] == _category)) {
            _category = 'all';
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Unable to load duas. Check your connection and try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  String _label(String value) => value
      .split('-')
      .map((s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}')
      .join(' ');
  @override
  Widget build(BuildContext context) {
    final categories =
        _duas.map((d) => d['category'].toString()).toSet().toList()..sort();
    final query = _search.text.trim().toLowerCase();
    final filtered = _duas
        .where(
          (d) =>
              (_category == 'all' || d['category'] == _category) &&
              [
                'title',
                'arabic',
                'transliteration',
                'translationEnglish',
                'translationUrdu',
                'category',
              ].any(
                (key) =>
                    (d[key]?.toString() ?? '').toLowerCase().contains(query),
              ),
        )
        .toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        backgroundColor: _green,
        foregroundColor: Colors.white,
        centerTitle: true,
        toolbarHeight: 64,
        title: const AppText(
          'Azkar & Duas',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(18),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  colors: [_green, Color(0xFF004C2C)],
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.auto_stories_rounded,
                    color: Color(0xFFDCC48A),
                    size: 25,
                  ),
                  const SizedBox(height: 12),
                  const AppText(
                    'أَذْكَارٌ وَأَدْعِيَةٌ',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: Color(0xFFF7E8BE),
                      fontSize: 27,
                      height: 1.8,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const AppText(
                    'Remembrance for your everyday moments',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Search duas or meanings'.tr(context),
                  hintStyle: const TextStyle(fontSize: 12),
                  prefixIcon: const Icon(Icons.search, size: 19, color: _green),
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFDCE8E1)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                children: [
                  for (final category in ['all', ...categories])
                    Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: ChoiceChip(
                        label: AppText(
                          category == 'all' ? 'All Duas' : _label(category),
                          style: const TextStyle(fontSize: 11),
                        ),
                        selected: _category == category,
                        selectedColor: const Color(0xFFDDEFE5),
                        onSelected: (_) => setState(() {
                          _category = category;
                        }),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: _green),
                    )
                  : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppText(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12),
                            ),
                            TextButton(
                              onPressed: _load,
                              child: const AppText('Try again'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : filtered.isEmpty
                  ? const Center(
                      child: AppText(
                        'No duas found.',
                        style: TextStyle(fontSize: 12),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _card(filtered[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(Map<String, dynamic> d) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFDCE8E1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppText(
                _label(d['category'].toString()),
                style: const TextStyle(
                  fontSize: 10,
                  color: _green,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF7F0),
                borderRadius: BorderRadius.circular(9),
              ),
              child: AppText(
                'Repeat ${d['repeatCount'] ?? 1}×',
                style: const TextStyle(fontSize: 10, color: _green),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AppText(
          d['title']?.toString() ?? '',
          style: const TextStyle(
            fontSize: 13,
            height: 1.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF17352A),
          ),
        ),
        const SizedBox(height: 16),
        SelectableText(
          d['arabic']?.toString() ?? '',
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          style: const TextStyle(fontSize: 23, height: 2, color: _green),
        ),
        if ((d['transliteration']?.toString() ?? '').isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: AppText(
              d['transliteration'].toString(),
              style: const TextStyle(
                fontSize: 12,
                height: 1.7,
                fontStyle: FontStyle.italic,
                color: Color(0xFF718078),
              ),
            ),
          ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 13),
          child: Divider(height: 1, color: Color(0xFFE5EDE8)),
        ),
        AppText(
          d['translationEnglish']?.toString() ?? '',
          style: const TextStyle(
            fontSize: 12,
            height: 1.7,
            color: Color(0xFF17352A),
          ),
        ),
        if ((d['translationUrdu']?.toString() ?? '').isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: AppText(
              d['translationUrdu'].toString(),
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 13, height: 1.8),
            ),
          ),
        const SizedBox(height: 13),
        AppText(
          d['reference']?.toString() ?? '',
          style: const TextStyle(
            fontSize: 10,
            height: 1.5,
            color: Color(0xFF8A7958),
          ),
        ),
      ],
    ),
  );
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class IslamicNamesScreen extends StatefulWidget {
  final bool prophet;
  final http.Client? client;
  const IslamicNamesScreen({super.key, this.prophet = false, this.client});
  @override
  State<IslamicNamesScreen> createState() => _IslamicNamesScreenState();
}

class _IslamicNamesScreenState extends State<IslamicNamesScreen> {
  static const _green = Color(0xFF006B3C);
  static const _ink = Color(0xFF17352A);
  static const _gold = Color(0xFFB49658);
  static const _base = String.fromEnvironment(
    'API_GATEWAY_URL',
    defaultValue: 'https://pakistanone.kpitb.online',
  );
  late final http.Client _client;
  final _search = TextEditingController();
  List<Map<String, dynamic>> _names = [];
  bool _loading = true;
  String? _error;
  int _request = 0;
  String get _title => widget.prophet ? 'Prophet Names ﷺ' : 'Asma ul Husna';
  @override
  void initState() {
    super.initState();
    _client = widget.client ?? http.Client();
    _load();
  }

  @override
  void dispose() {
    _request++;
    _search.dispose();
    if (widget.client == null) _client.close();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final endpoint = widget.prophet ? 'prophet-names' : 'asma-ul-husna';
      final response = await _client
          .get(Uri.parse('$_base/api/islamic/$endpoint'))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) throw const FormatException();
      final body = jsonDecode(response.body);
      if (body is! Map || body['success'] != true || body['data'] is! List) {
        throw const FormatException();
      }
      final names = (body['data'] as List)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
      final key = widget.prophet ? 'order' : 'number';
      names.sort(
        (a, b) => ((a[key] as num?) ?? 0).compareTo((b[key] as num?) ?? 0),
      );
      if (mounted && request == _request) {
        setState(() {
          _names = names;
        });
      }
    } catch (_) {
      if (mounted && request == _request) {
        setState(() {
          _error =
              'Unable to load names. Please check your connection and try again.';
        });
      }
    } finally {
      if (mounted && request == _request) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  List<Map<String, dynamic>> get _filtered {
    final query = _search.text.trim().toLowerCase();
    return _names
        .where(
          (row) =>
              [
                'arabic',
                'transliteration',
                'name',
                'meaningEnglish',
                'meaning',
                'meaningUrdu',
                'number',
                'order',
              ].any(
                (key) =>
                    (row[key]?.toString() ?? '').toLowerCase().contains(query),
              ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final names = _filtered;
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        backgroundColor: _green,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        toolbarHeight: 64,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: AppText(
          _title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
              child: _hero(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(fontSize: 12, color: _ink),
                decoration: InputDecoration(
                  hintText: 'Search a name or meaning'.tr(context),
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF718078),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 19,
                    color: _green,
                  ),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _search.clear();
                            setState(() {});
                          },
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFDCE8E1)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFDCE8E1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: _green),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: _green),
                    )
                  : _error != null
                  ? _message(_error!, retry: true)
                  : names.isEmpty
                  ? _message(
                      _names.isEmpty
                          ? 'No names are available yet.'
                          : 'No matching names found.',
                      retry: _names.isEmpty,
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      color: _green,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                        itemCount: names.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, index) => _card(names[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hero() => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF006B3C), Color(0xFF004C2C)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(22),
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      children: [
        Positioned(
          right: -26,
          top: -36,
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                width: 22,
              ),
            ),
          ),
        ),
        Positioned(
          left: -42,
          bottom: -68,
          child: Container(
            width: 155,
            height: 155,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: _gold.withValues(alpha: 0.16),
                width: 1,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 23),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(width: 30, child: Divider(color: _gold)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Icon(Icons.auto_awesome, color: _gold, size: 15),
                    ),
                    SizedBox(width: 30, child: Divider(color: _gold)),
                  ],
                ),
                const SizedBox(height: 9),
                AppText(
                  widget.prophet ? 'مُحَمَّدٌ ﷺ' : 'الأَسْمَاءُ الْحُسْنَىٰ',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFF7E8BE),
                    fontSize: 29,
                    height: 1.8,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                AppText(
                  widget.prophet
                      ? 'The blessed names of Prophet Muhammad ﷺ'
                      : 'The beautiful names of Allah',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 7),
                AppText(
                  _loading
                      ? 'Names & meanings'
                      : '${_names.length} names · Arabic, English & Urdu',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
  Widget _message(String text, {bool retry = false}) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.menu_book_rounded, color: _green, size: 32),
          const SizedBox(height: 14),
          AppText(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF718078),
              height: 1.6,
            ),
          ),
          if (retry)
            TextButton(
              onPressed: _load,
              child: const AppText(
                'Try again',
                style: TextStyle(fontSize: 12, color: _green),
              ),
            ),
        ],
      ),
    ),
  );
  Widget _card(Map<String, dynamic> row) {
    final number = row[widget.prophet ? 'order' : 'number'];
    final name =
        row[widget.prophet ? 'name' : 'transliteration']?.toString() ?? '';
    final meaning =
        row[widget.prophet ? 'meaning' : 'meaningEnglish']?.toString() ?? '';
    final urdu = row['meaningUrdu']?.toString() ?? '';
    final reference = row['reference']?.toString() ?? '';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCE8E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF7F0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AppText(
                  '$number',
                  style: const TextStyle(
                    color: _green,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: AppText(
                    name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppText(
            row['arabic']?.toString() ?? '',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: const TextStyle(color: _green, fontSize: 25, height: 1.8),
          ),
          const SizedBox(height: 7),
          AppText(
            meaning,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: _ink, height: 1.5),
          ),
          if (urdu.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: AppText(
                urdu,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF718078),
                  height: 1.8,
                ),
              ),
            ),
          if (reference.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Divider(height: 1, color: Color(0xFFEAF0EC)),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 9),
              child: AppText(
                reference,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF8A7958),
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

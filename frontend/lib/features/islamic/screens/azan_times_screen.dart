import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class AzanTimesScreen extends StatefulWidget {
  const AzanTimesScreen({super.key});

  @override
  State<AzanTimesScreen> createState() => _AzanTimesScreenState();
}

class _AzanTimesScreenState extends State<AzanTimesScreen> {
  static const Color primaryGreen = Color(0xFF007A4D);
  static const Color darkGreen = Color(0xFF075A40);
  static const Color lightGreen = Color(0xFFEAF6F0);
  static const Color borderGreen = Color(0xFFCFE5DA);
  static const Color textDark = Color(0xFF17231D);
  static const Color textGrey = Color(0xFF7D8983);
  static const String azanHeroImage =
      'https://res.cloudinary.com/njljfdyb/image/upload/v1791109811/image3_pevoxc.jpg';
  // Because you run Flutter with:
  // --dart-define=API_GATEWAY_URL=http://127.0.0.1:3000
  static const String apiGatewayUrl = String.fromEnvironment(
    'API_GATEWAY_URL',
    defaultValue: 'https://pakistanone.kpitb.online',
  );

  bool _isLoading = true;
  String? _errorMessage;

  Map<String, String> _prayerTimes = {};

  Timer? _timer;
  DateTime _now = DateTime.now();

  String _nextPrayerName = '';
  DateTime? _nextPrayerTime;

  @override
  void initState() {
    super.initState();

    _loadPrayerTimes();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;

      setState(() {
        _now = DateTime.now();
        _calculateNextPrayer();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadPrayerTimes() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final now = DateTime.now();

      final uri = Uri.parse(
        '$apiGatewayUrl/api/islamic/prayer-times/${now.month}/${now.day}',
      );

      final response = await http.get(uri);

      if (response.statusCode != 200) {
        throw Exception('Unable to load prayer times (${response.statusCode})');
      }

      final decoded = jsonDecode(response.body);

      Map<String, dynamic> data;

      if (decoded is Map<String, dynamic> &&
          decoded['data'] is Map<String, dynamic>) {
        data = decoded['data'] as Map<String, dynamic>;
      } else if (decoded is Map<String, dynamic>) {
        data = decoded;
      } else {
        throw Exception('Unexpected prayer timing response');
      }

      final loadedTimes = <String, String>{
        'Fajr': _readValue(data, ['subhSadiq', 'fajr']),
        'Sunrise': _readValue(data, ['sunrise']),
        'Dhuhr': _readValue(data, ['zawal', 'dhuhr']),
        'Asr': _readValue(data, ['asr']),
        'Maghrib': _readValue(data, ['maghrib']),
        'Isha': _readValue(data, ['isha', 'isha1']),
      };

      if (!mounted) return;

      setState(() {
        _prayerTimes = loadedTimes;
        _isLoading = false;
        _now = DateTime.now();
        _calculateNextPrayer();
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load today\'s prayer times.';
      });
    }
  }

  String _readValue(Map<String, dynamic> data, List<String> possibleKeys) {
    for (final key in possibleKeys) {
      final value = data[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }

    return '--:--';
  }

  DateTime? _timeToDateTime(String? value, {DateTime? baseDate}) {
    if (value == null || value == '--:--') return null;

    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(value);

    if (match == null) return null;

    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);

    if (hour == null || minute == null) return null;

    final date = baseDate ?? _now;

    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  void _calculateNextPrayer() {
    if (_prayerTimes.isEmpty) {
      _nextPrayerName = '';
      _nextPrayerTime = null;
      return;
    }

    final prayers = <String, String?>{
      'Fajr': _prayerTimes['Fajr'],
      'Dhuhr': _prayerTimes['Dhuhr'],
      'Asr': _prayerTimes['Asr'],
      'Maghrib': _prayerTimes['Maghrib'],
      'Isha': _prayerTimes['Isha'],
    };

    for (final entry in prayers.entries) {
      final prayerDateTime = _timeToDateTime(entry.value);

      if (prayerDateTime != null && prayerDateTime.isAfter(_now)) {
        _nextPrayerName = entry.key;
        _nextPrayerTime = prayerDateTime;
        return;
      }
    }

    // All today's prayers have passed.
    // Show tomorrow's Fajr countdown using the available Fajr clock time.
    final tomorrow = _now.add(const Duration(days: 1));

    final tomorrowFajr = _timeToDateTime(
      _prayerTimes['Fajr'],
      baseDate: tomorrow,
    );

    _nextPrayerName = 'Fajr';
    _nextPrayerTime = tomorrowFajr;
  }

  String get _countdown {
    if (_nextPrayerTime == null) {
      return '--:--:--';
    }

    Duration difference = _nextPrayerTime!.difference(_now);

    if (difference.isNegative) {
      difference = Duration.zero;
    }

    final hours = difference.inHours;
    final minutes = difference.inMinutes.remainder(60);
    final seconds = difference.inSeconds.remainder(60);

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  String _formatTime(String? value) {
    if (value == null || value == '--:--') {
      return '--:--';
    }

    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(value);

    if (match == null) return value;

    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);

    if (hour == null || minute == null) return value;

    final suffix = hour >= 12 ? 'PM' : 'AM';

    var displayHour = hour % 12;

    if (displayHour == 0) {
      displayHour = 12;
    }

    return '$displayHour:${minute.toString().padLeft(2, '0')} $suffix';
  }

  String _formattedDate(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${weekdays[date.weekday - 1]}, '
        '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFCFB),
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryGreen,
          onRefresh: _loadPrayerTimes,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 12),
                      _buildAzanHeroBanner(),
                      const SizedBox(height: 12),

                      if (_isLoading)
                        _buildLoading()
                      else if (_errorMessage != null)
                        _buildError()
                      else ...[
                        _buildSunCards(),
                        const SizedBox(height: 8),
                        _buildDateLocation(),
                        const SizedBox(height: 12),
                        _buildNextPrayerCard(),
                        const SizedBox(height: 18),
                        _buildPrayerSection(),
                      ],

                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 46,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 23,
                color: textDark,
              ),
            ),
          ),
          const AppText(
            'Azan Times',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: textDark,
              letterSpacing: -0.4,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: 'Refresh'.tr(context),
              onPressed: _loadPrayerTimes,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 25,
                color: primaryGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAzanHeroBanner() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 112),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            // =========================================================
            // BACKGROUND IMAGE
            // =========================================================
            Positioned.fill(
              child: Image.network(
                azanHeroImage,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [darkGreen, Color(0xFF16865B)],
                      ),
                    ),
                  );
                },
              ),
            ),

            // =========================================================
            // GREEN OVERLAY
            // Keeps the image subtle like the Education module
            // =========================================================
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      darkGreen.withValues(alpha: 0.92),
                      primaryGreen.withValues(alpha: 0.78),
                      const Color(0xFF16865B).withValues(alpha: 0.58),
                    ],
                  ),
                ),
              ),
            ),

            // =========================================================
            // VERY SUBTLE MOSQUE EFFECT
            // =========================================================
            Positioned(
              right: -12,
              top: -8,
              child: ExcludeSemantics(
                child: Icon(
                  Icons.mosque_rounded,
                  size: 112,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),

            // =========================================================
            // TEXT
            // =========================================================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                    child: const AppText(
                      'DAILY PRAYER',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 9),

                  const AppText(
                    'Answer the Call to Prayer',
                    style: TextStyle(
                      fontSize: 18,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const AppText(
                    'Stay connected with today’s prayer times.',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.4,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFFD7F1E6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const SizedBox(
      height: 450,
      child: Center(child: CircularProgressIndicator(color: primaryGreen)),
    );
  }

  Widget _buildError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderGreen),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: lightGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.wifi_off_rounded,
              color: primaryGreen,
              size: 27,
            ),
          ),
          const SizedBox(height: 15),
          AppText(
            _errorMessage ?? 'Something went wrong.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: textDark,
            ),
          ),
          const SizedBox(height: 15),
          OutlinedButton.icon(
            onPressed: _loadPrayerTimes,
            icon: const Icon(Icons.refresh_rounded),
            label: const AppText('Try Again'),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryGreen,
              side: const BorderSide(color: borderGreen),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateLocation() {
    // Wrap only when the available width or accessibility text size needs it.
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 4,
            children: [
              AppText(
                _formattedDate(_now),
                style: const TextStyle(fontSize: 10, color: textGrey),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 12,
                      color: primaryGreen,
                    ),
                    SizedBox(width: 3),
                    Flexible(
                      child: AppText(
                        'Abbottabad, Pakistan',
                        style: TextStyle(fontSize: 10, color: textGrey),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSunCards() {
    return Row(
      children: [
        Expanded(
          child: _sunCard(
            icon: Icons.wb_sunny_outlined,
            title: 'Sunrise',
            time: _formatTime(_prayerTimes['Sunrise']),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _sunCard(
            icon: Icons.nights_stay_outlined,
            title: 'Sunset',
            time: _formatTime(_prayerTimes['Maghrib']),
          ),
        ),
      ],
    );
  }

  Widget _sunCard({
    required IconData icon,
    required String title,
    required String time,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderGreen, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.90),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: primaryGreen, size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    color: textGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: AppText(
                    time,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: textDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextPrayerCard() {
    return _NextPrayerCard(
      prayerName: _nextPrayerName.isEmpty ? '—' : _nextPrayerName,
      countdown: _countdown,
    );
  }

  Widget _buildPrayerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppText(
          'Today\'s Azan Times',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: textDark,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F8F4),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFDCE9E2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              _prayerRow(
                name: 'Fajr',
                time: _prayerTimes['Fajr'],
                icon: Icons.nights_stay_outlined,
              ),
              _divider(),
              _prayerRow(
                name: 'Dhuhr',
                time: _prayerTimes['Dhuhr'],
                icon: Icons.wb_sunny_outlined,
              ),
              _divider(),
              _prayerRow(
                name: 'Asr',
                time: _prayerTimes['Asr'],
                icon: Icons.light_mode_outlined,
              ),
              _divider(),
              _prayerRow(
                name: 'Maghrib',
                time: _prayerTimes['Maghrib'],
                icon: Icons.wb_twilight_outlined,
              ),
              _divider(),
              _prayerRow(
                name: 'Isha',
                time: _prayerTimes['Isha'],
                icon: Icons.dark_mode_outlined,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return const Divider(height: 1, thickness: 1, color: Color(0xFFEDF2EF));
  }

  Widget _prayerRow({
    required String name,
    required String? time,
    required IconData icon,
  }) {
    final bool isNext = name == _nextPrayerName;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isNext ? lightGreen : Colors.transparent,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: isNext ? Colors.white : const Color(0xFFF4F8F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: primaryGreen),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppText(
              name,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isNext ? FontWeight.w700 : FontWeight.w600,
                color: textDark,
              ),
            ),
          ),
          AppText(
            _formatTime(time),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isNext ? primaryGreen : textDark,
            ),
          ),
          if (isNext) ...[
            const SizedBox(width: 7),
            Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: primaryGreen,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Keep the animation isolated so only its decorative layer repaints per frame.
class _NextPrayerCard extends StatefulWidget {
  const _NextPrayerCard({required this.prayerName, required this.countdown});

  final String prayerName;
  final String countdown;

  @override
  State<_NextPrayerCard> createState() => _NextPrayerCardState();
}

class _NextPrayerCardState extends State<_NextPrayerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _shimmer.stop();
      _shimmer.value = 0;
    } else if (!_shimmer.isAnimating) {
      _shimmer.repeat();
    }
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF004B30), Color(0xFF087B50), Color(0xFF159367)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF006B3C).withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: const Color(0xFF369C76)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: RepaintBoundary(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return AnimatedBuilder(
                          animation: _shimmer,
                          builder: (context, child) => Stack(
                            children: [
                              Positioned(
                                top: -80,
                                bottom: -80,
                                left:
                                    -150 +
                                    _shimmer.value *
                                        (constraints.maxWidth + 300),
                                child: Transform.rotate(
                                  angle: -0.28,
                                  child: child,
                                ),
                              ),
                            ],
                          ),
                          child: Container(
                            width: 54,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0x00FFFFFF),
                                  Color(0x20FFFFFF),
                                  Color(0x00FFFFFF),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final label = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppText(
                        'NEXT PRAYER',
                        style: TextStyle(
                          fontSize: 9,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFD7F1E6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      AppText(
                        widget.prayerName,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  );
                  final timer = Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(
                        widget.countdown,
                        style: const TextStyle(
                          fontSize: 27,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 4),
                      const AppText(
                        'Time remaining',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFFD7F1E6),
                        ),
                      ),
                    ],
                  );
                  if (constraints.maxWidth < 280 ||
                      MediaQuery.textScalerOf(context).scale(27) > 34) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [label, const SizedBox(height: 10), timer],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: label),
                      timer,
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

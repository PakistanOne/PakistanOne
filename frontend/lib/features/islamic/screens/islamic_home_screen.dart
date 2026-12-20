import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pakistanone/shared/widgets/module_assistant_button.dart';
import 'package:pakistanone/features/placeholder_modules/screens/module_service_nav.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/dashboard/services/service_activity_tracker.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class IslamicHomeScreen extends StatelessWidget {
  const IslamicHomeScreen({super.key});

  static const Color _green = Color(0xFF006B3C);

  static const String _heroImage =
      'https://res.cloudinary.com/njljfdyb/image/upload/v1791109795/image1_w87z0h.jpg'
      '?auto=format&fit=crop&w=1200&q=85';

  static const String _jamaatImage =
      'https://res.cloudinary.com/njljfdyb/image/upload/v1791109803/image2_cgh5lt.jpg'
      '?auto=format&fit=crop&w=1200&q=85';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0F1F1A)
          : const Color(0xFFF7FAF8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =====================================================
              // HEADER
              // =====================================================
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Theme.of(context).colorScheme.onSurface,
                        size: 20,
                      ),
                    ),
                    Expanded(
                      child: AppText(
                        'Islamic Services',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const ModuleAssistantButton(
                      module: 'islamic',
                      title: 'Islamic AI Assistant',
                      greeting:
                          'Ask about mosque records, Jamaat timings, Azkar, or general Islamic information. For a schedule, include the mosque name and date.',
                      hint: 'Ask about Islamic services...',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // =====================================================
              // MODULE NAVIGATION
              // =====================================================
              const ModuleServiceNav(selected: 'Islamic', accent: _green),

              const SizedBox(height: 20),

              // =====================================================
              // HERO
              // =====================================================
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: _IslamicHeroCard(imageUrl: _heroImage),
              ),

              const SizedBox(height: 22),

              // =====================================================
              // SECTION TITLE
              // =====================================================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: AppText(
                  'Islamic services',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF17211C),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // =====================================================
              // SERVICE CARDS
              // =====================================================
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: _IslamicServicesGrid(),
              ),

              const SizedBox(height: 22),

              // =====================================================
              // JAMAAT TIMINGS
              // =====================================================
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: _JamaatTimingCard(imageUrl: _jamaatImage),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// HERO CARD
// ============================================================================

class _IslamicHeroCard extends StatelessWidget {
  final String imageUrl;

  const _IslamicHeroCard({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        width: double.infinity,
        height: 185,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xFF006B3C),
                  child: const Center(
                    child: Icon(
                      Icons.mosque_rounded,
                      size: 90,
                      color: Colors.white24,
                    ),
                  ),
                );
              },
            ),

            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xEB006B3C)],
                  ),
                ),
              ),
            ),

            const Positioned(
              left: 18,
              right: 18,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    'DAILY REMINDER',
                    style: TextStyle(
                      color: Color(0xFFBDE8D1),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  SizedBox(height: 5),
                  AppText(
                    'Indeed, in the remembrance of Allah do hearts find rest.',
                    maxLines: 2,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      height: 1.16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  AppText(
                    'Qur\'an 13:28',
                    style: TextStyle(color: Colors.white70, fontSize: 11.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// ISLAMIC SERVICES GRID
// ============================================================================

class _IslamicServicesGrid extends StatelessWidget {
  const _IslamicServicesGrid();

  @override
  Widget build(BuildContext context) {
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.62,
      ),
      children: [
        // ===========================================================
        // AZAN TIMES — CONNECTED
        // ===========================================================
        _IslamicServiceCard(
          title: 'Azan Times',
          subtitle: 'View daily prayer times',
          icon: Icons.access_time_rounded,
          onTap: () => ServiceActivityTracker.openNamed(
            context,
            key: 'islamic:azan-times',
            module: 'Islamic',
            title: 'Azan Times',
            subtitle: 'View daily prayer times',
            routeName: RouteNames.islamicAzanTimes,
            iconKey: 'prayer',
          ),
        ),

        _IslamicServiceCard(
          title: 'Qibla',
          subtitle: 'Find Qibla direction',
          icon: Icons.explore_rounded,
          onTap: () => ServiceActivityTracker.openNamed(
            context,
            key: 'islamic:qibla',
            module: 'Islamic',
            title: 'Qibla',
            subtitle: 'Find Qibla direction',
            routeName: RouteNames.islamicQibla,
            iconKey: 'qibla',
          ),
        ),

        _IslamicServiceCard(
          title: 'Azkar',
          subtitle: 'Read daily Azkar',
          icon: Icons.auto_stories_rounded,
          onTap: () => ServiceActivityTracker.openNamed(
            context,
            key: 'islamic:azkar',
            module: 'Islamic',
            title: 'Azkar',
            subtitle: 'Read daily Azkar',
            routeName: RouteNames.islamicAzkar,
            iconKey: 'azkar',
          ),
        ),

        _IslamicServiceCard(
          title: '99 Names',
          subtitle: 'Explore Asma-ul-Husna',
          icon: Icons.auto_awesome_rounded,
          onTap: () => ServiceActivityTracker.openNamed(
            context,
            key: 'islamic:names',
            module: 'Islamic',
            title: '99 Names',
            subtitle: 'Explore Asma-ul-Husna',
            routeName: RouteNames.islamicNames,
            iconKey: 'names',
          ),
        ),

        _IslamicServiceCard(
          title: 'Prophet Names',
          subtitle: 'Learn the blessed names',
          icon: Icons.menu_book_rounded,
          onTap: () => ServiceActivityTracker.openNamed(
            context,
            key: 'islamic:prophet-names',
            module: 'Islamic',
            title: 'Prophet Names',
            subtitle: 'Learn the blessed names',
            routeName: RouteNames.islamicProphetNames,
            iconKey: 'names',
          ),
        ),

        _IslamicServiceCard(
          title: 'Tasbeeh',
          subtitle: 'Digital dhikr counter',
          icon: Icons.touch_app_rounded,
          onTap: () => ServiceActivityTracker.openNamed(
            context,
            key: 'islamic:tasbeeh',
            module: 'Islamic',
            title: 'Tasbeeh',
            subtitle: 'Digital dhikr counter',
            routeName: RouteNames.islamicTasbeeh,
            iconKey: 'tasbeeh',
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// SERVICE CARD
// ============================================================================

class _IslamicServiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  const _IslamicServiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF006B3C);
    const background = Color(0xFFEAF7F0);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: green.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.028),
                blurRadius: 9,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.76),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: green, size: 24),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: AppText(
                        title,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 12.2,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF17211C),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    AppText(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.2,
                        height: 1.25,
                        color: Color(0xFF66716B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// SPECIAL JAMAAT TIMINGS CARD
// ============================================================================

class _JamaatTimingCard extends StatefulWidget {
  final String imageUrl;

  const _JamaatTimingCard({required this.imageUrl});

  @override
  State<_JamaatTimingCard> createState() => _JamaatTimingCardState();
}

class _JamaatTimingCardState extends State<_JamaatTimingCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _openJamaatTimings() {
    ServiceActivityTracker.openNamed(
      context,
      key: 'islamic:jamaat-timings',
      module: 'Islamic',
      title: 'Jamaat Timings',
      subtitle: 'Find nearby mosques and Jamaat timings',
      routeName: RouteNames.islamicJamaatTimings,
      iconKey: 'prayer',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final value = _animationController.value;

        final arrowOffset = 3.0 * math.sin(value * math.pi * 2);

        return Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            onTap: _openJamaatTimings,
            borderRadius: BorderRadius.circular(24),
            splashColor: Colors.white.withValues(alpha: 0.15),
            child: Container(
              constraints: const BoxConstraints(minHeight: 158),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF006B3C).withValues(alpha: 0.18),
                    blurRadius: 22,
                    offset: const Offset(0, 9),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    // =================================================
                    // MOSQUE IMAGE
                    // =================================================
                    Positioned.fill(
                      child: Image.network(
                        widget.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFF0B6D45),
                            child: const Center(
                              child: Icon(
                                Icons.mosque_rounded,
                                color: Colors.white24,
                                size: 100,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // =================================================
                    // GREEN GRADIENT
                    // =================================================
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xED003C24),
                              Color(0xC9006B3C),
                              Color(0x8F008B50),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                      ),
                    ),

                    // =================================================
                    // MOVING SHIMMER
                    // =================================================
                    Positioned(
                      top: -90,
                      bottom: -90,
                      left: -120 + (value * 560),
                      child: Transform.rotate(
                        angle: -0.28,
                        child: Container(
                          width: 54,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0),
                                Colors.white.withValues(alpha: 0.14),
                                Colors.white.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // =================================================
                    // CONTENT
                    // =================================================
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.18,
                                      ),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.location_on_rounded,
                                        size: 13,
                                        color: Color(0xFFB9FFD4),
                                      ),
                                      SizedBox(width: 6),
                                      AppText(
                                        'NEARBY MOSQUES',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9.5,
                                          letterSpacing: 0.55,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 12),

                                const AppText(
                                  'Jamaat Timings',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    height: 1.15,
                                  ),
                                ),

                                const SizedBox(height: 7),

                                const AppText(
                                  'Find nearby mosques and check their latest Jamaat timings.',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Color(0xFFE6F5EC),
                                    fontSize: 12.5,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 12),

                          // =================================================
                          // MOVING ARROW
                          // =================================================
                          Transform.translate(
                            offset: Offset(arrowOffset, 0),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.14),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.arrow_forward_rounded,
                                color: Color(0xFF006B3C),
                                size: 23,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

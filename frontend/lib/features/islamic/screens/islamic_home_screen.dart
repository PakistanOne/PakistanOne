import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/placeholder_modules/screens/module_service_nav.dart';

class IslamicHomeScreen extends StatelessWidget {
  const IslamicHomeScreen({super.key});

  // ============================================================
  // TEMPORARY IMAGES
  //
  // Replace these URLs later with your own cloud-hosted images.
  // No other UI code will need to change.
  // ============================================================
  static const String _heroImage =
      'https://images.unsplash.com/photo-1564769625905-50e93615e769'
      '?auto=format&fit=crop&w=1200&q=85';

  static const String _jamaatImage =
      'https://images.unsplash.com/photo-1585036156171-384164a8c675'
      '?auto=format&fit=crop&w=1200&q=85';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),

      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),

          child: Padding(
            padding: const EdgeInsets.only(bottom: 30),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ==================================================
                // HEADER
                // ==================================================
                _buildHeader(context),

                const SizedBox(height: 12),

                // ==================================================
                // MODULE SWITCHER
                // ==================================================
                const ModuleServiceNav(
                  selected: 'Islamic',
                  accent: AppColors.primaryGreen,
                ),

                const SizedBox(height: 24),

                // ==================================================
                // ISLAMIC HERO
                // ==================================================
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: _IslamicHeroCard(
                    imageUrl: _heroImage,
                  ),
                ),

                const SizedBox(height: 30),

                // ==================================================
                // SERVICES TITLE
                // ==================================================
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Islamic Services',
                    style: TextStyle(
                      fontSize: 24,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF17211C),
                      letterSpacing: -0.4,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ==================================================
                // SERVICE GRID
                // ==================================================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),

                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),

                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,

                    childAspectRatio: 1.58,

                    children: const [
                      _IslamicServiceCard(
                        title: 'Prayer Times',
                        subtitle: 'Daily prayer schedule',
                        icon: Icons.access_time_rounded,
                      ),

                      _IslamicServiceCard(
                        title: 'Qibla',
                        subtitle: 'Find Qibla direction',
                        icon: Icons.explore_outlined,
                      ),

                      _IslamicServiceCard(
                        title: 'Azkar',
                        subtitle: 'Daily remembrance',
                        icon: Icons.auto_stories_outlined,
                      ),

                      _IslamicServiceCard(
                        title: 'Asma-ul-Husna',
                        subtitle: 'The 99 beautiful names',
                        icon: Icons.auto_awesome_outlined,
                      ),

                      _IslamicServiceCard(
                        title: 'Prophet Names',
                        subtitle: 'Learn the blessed names',
                        icon: Icons.menu_book_outlined,
                      ),

                      _IslamicServiceCard(
                        title: 'Tasbeeh',
                        subtitle: 'Digital dhikr counter',
                        icon: Icons.touch_app_outlined,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                // ==================================================
                // FEATURED JAMAAT TIMINGS
                // ==================================================
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),

                  child: _JamaatFeatureCard(
                    imageUrl: _jamaatImage,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        18,
        14,
        18,
        8,
      ),

      child: Row(
        children: [
          SizedBox(
            width: 42,
            height: 42,

            child: IconButton(
              onPressed: () {
                Navigator.of(context).maybePop();
              },

              padding: EdgeInsets.zero,

              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 22,
                color: Color(0xFF17211C),
              ),
            ),
          ),

          const Expanded(
            child: Text(
              'Islamic Services',
              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF17211C),
                letterSpacing: -0.35,
              ),
            ),
          ),

          // Balances the back button so the title stays centered.
          const SizedBox(
            width: 42,
            height: 42,
          ),
        ],
      ),
    );
  }

}


// ============================================================================
// HERO CARD
// ============================================================================

class _IslamicHeroCard extends StatelessWidget {
  final String imageUrl;

  const _IslamicHeroCard({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 210,

      clipBehavior: Clip.antiAlias,

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        color: AppColors.primaryGreen,
      ),

      child: Stack(
        fit: StackFit.expand,

        children: [
          // Mosque image
          Image.network(
            imageUrl,
            fit: BoxFit.cover,

            errorBuilder: (
              context,
              error,
              stackTrace,
            ) {
              return Container(
                color: AppColors.primaryGreen,
              );
            },
          ),

          // Green image treatment.
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,

                colors: [
                  AppColors.primaryGreen.withValues(
                    alpha: 0.20,
                  ),

                  AppColors.primaryGreen.withValues(
                    alpha: 0.82,
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(
              22,
              22,
              22,
              22,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,

              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),

                  decoration: BoxDecoration(
                    color: Colors.white.withValues(
                      alpha: 0.15,
                    ),

                    borderRadius: BorderRadius.circular(20),

                    border: Border.all(
                      color: Colors.white.withValues(
                        alpha: 0.35,
                      ),
                    ),
                  ),

                  child: const Row(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 15,
                      ),

                      SizedBox(width: 7),

                      Text(
                        'DAILY REMINDER',

                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 13),

                const Text(
                  '“Indeed, in the remembrance\nof Allah do hearts find rest.”',

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    height: 1.28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  'Qur\'an 13:28',

                  style: TextStyle(
                    color: Colors.white.withValues(
                      alpha: 0.82,
                    ),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// ============================================================================
// SMALL ISLAMIC SERVICE CARD
// ============================================================================

class _IslamicServiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _IslamicServiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: const Color(0xFFEAF5EF),

        borderRadius: BorderRadius.circular(23),

        border: Border.all(
          color: const Color(0xFFCDE4D7),
        ),
      ),

      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,

            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: 0.88,
              ),

              borderRadius: BorderRadius.circular(17),
            ),

            child: Icon(
              icon,
              size: 27,
              color: AppColors.primaryGreen,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF17211C),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  subtitle,

                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.25,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF7A837E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// ============================================================================
// JAMAAT FEATURE CARD
// ============================================================================

class _JamaatFeatureCard extends StatelessWidget {
  final String imageUrl;

  const _JamaatFeatureCard({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 205,

      clipBehavior: Clip.antiAlias,

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        color: AppColors.primaryGreen,
      ),

      child: Stack(
        fit: StackFit.expand,

        children: [
          Image.network(
            imageUrl,
            fit: BoxFit.cover,

            errorBuilder: (
              context,
              error,
              stackTrace,
            ) {
              return Container(
                color: AppColors.primaryGreen,
              );
            },
          ),

          // Green overlay similar to Education's
          // featured recommendation card.
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,

                colors: [
                  AppColors.primaryGreen.withValues(
                    alpha: 0.42,
                  ),

                  AppColors.primaryGreen.withValues(
                    alpha: 0.92,
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(
              22,
              20,
              20,
              20,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),

                  decoration: BoxDecoration(
                    color: Colors.white.withValues(
                      alpha: 0.14,
                    ),

                    borderRadius: BorderRadius.circular(20),

                    border: Border.all(
                      color: Colors.white.withValues(
                        alpha: 0.30,
                      ),
                    ),
                  ),

                  child: const Row(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: Colors.white,
                      ),

                      SizedBox(width: 6),

                      Text(
                        'LIVE NEARBY MOSQUES',

                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                const Row(
                  crossAxisAlignment: CrossAxisAlignment.end,

                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          Text(
                            'Jamaat Timings',

                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                          ),

                          SizedBox(height: 6),

                          Text(
                            'Find nearby mosques and check their Jamaat timings.',

                            style: TextStyle(
                              color: Color(0xFFE8F2ED),
                              fontSize: 13.5,
                              height: 1.35,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: 16),

                    _JamaatArrowButton(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// ============================================================================
// JAMAAT ARROW
//
// Static for now.
// Later this will navigate to the Jamaat map.
// ============================================================================

class _JamaatArrowButton extends StatelessWidget {
  const _JamaatArrowButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,

      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),

      child: const Icon(
        Icons.arrow_forward_rounded,
        size: 29,
        color: AppColors.primaryGreen,
      ),
    );
  }
}

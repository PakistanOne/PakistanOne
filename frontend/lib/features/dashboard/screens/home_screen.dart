import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pakistanone/features/alerts/services/alerts_push.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/education/screens/education_location_gate.dart';
import 'package:pakistanone/features/government/screens/government_home_screen.dart';
import 'package:pakistanone/features/placeholder_modules/screens/bills_screen.dart';
import 'package:pakistanone/features/dashboard/services/weather_service.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/dashboard/screens/news_screen.dart';
import 'package:pakistanone/features/dashboard/screens/dashboard_search_screen.dart';
import 'package:pakistanone/features/dashboard/models/service_shortcut.dart';
import 'package:pakistanone/features/dashboard/screens/service_request_screen.dart';
import 'package:pakistanone/features/dashboard/screens/quick_access_screen.dart';
import 'package:pakistanone/features/dashboard/services/personalization_service.dart';
import 'package:pakistanone/features/dashboard/services/service_shortcut_navigation.dart';
import 'package:pakistanone/features/dashboard/services/service_activity_tracker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _selectedIndex = 0;
  String _locationText = 'Fetching location...';
  String _temperatureText = '--°C';
  bool _quickAccessLoading = true;
  List<ServiceShortcut> _recentServices = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadWeather();
    _loadPersonalization();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AlertsPush.attach(context);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AlertsPush.detach();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(AlertsPush.refresh());
  }

  Future<void> _loadPersonalization() async {
    try {
      final snapshot = await PersonalizationService.instance.load();
      if (!mounted) return;
      setState(() {
        _recentServices = snapshot.recent;
      });
    } catch (_) {
      // The rest of the dashboard remains useful if personalization is offline.
    } finally {
      if (mounted) setState(() => _quickAccessLoading = false);
    }
  }

  Future<void> _openShortcut(ServiceShortcut shortcut) async {
    try {
      await PersonalizationService.instance.addToQuickAccess(shortcut);
    } catch (_) {
      // The saved shortcut remains usable during a connection interruption.
    }
    if (!mounted) return;
    await ServiceShortcutNavigation.open(context, shortcut);
    await _loadPersonalization();
  }

  Future<void> _openQuickAccess() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QuickAccessScreen()),
    );
    await _loadPersonalization();
  }

  Future<void> _loadWeather() async {
    try {
      final isLocationOn = await Geolocator.isLocationServiceEnabled();

      if (!isLocationOn) {
        if (!mounted) return;

        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Location is turned off'),
              content: const Text(
                'Please turn on your phone location to show your current city and weather.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Not now'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(dialogContext);
                    await Geolocator.openLocationSettings();
                  },
                  child: const Text('Open Settings'),
                ),
              ],
            );
          },
        );

        if (!mounted) return;
        setState(() {
          _locationText = 'Location unavailable';
          _temperatureText = '--°C';
        });
        return;
      }

      final position = await WeatherService.getCurrentLocation();
      final weatherData = await WeatherService.getWeather(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _locationText = weatherData['name'] ?? 'Unknown location';
        final temperature = weatherData['main']?['temp'];
        _temperatureText = temperature is num
            ? '${temperature.round()}°C'
            : '--°C';
      });
    } catch (e) {
      setState(() {
        _locationText = 'Location unavailable';
        _temperatureText = '--°C';
      });
    }
  }

  void _onNavTap(int index) {
    if (index == 1) {
      Navigator.pushNamed(context, RouteNames.profile);
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final secondaryText = isDark ? const Color(0xFF9FB0A8) : AppColors.textGrey;
    final allServiceItems = [
      _HomeServiceItem(
        icon: Icons.account_balance,
        label: 'Government Services',
        onTap: () async {
          ServiceActivityTracker.record(
            const ServiceShortcut(
              key: 'government:home',
              module: 'Government',
              title: 'Government Services',
              subtitle: 'Browse government services',
              kind: 'namedRoute',
              targetId: RouteNames.governmentServices,
              iconKey: 'government',
            ),
          );
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const GovernmentHomeScreen()),
          );
          await _loadPersonalization();
        },
      ),
      _HomeServiceItem(
        icon: Icons.receipt_long,
        label: 'Bills Payment',
        onTap: () async {
          ServiceActivityTracker.record(
            const ServiceShortcut(
              key: 'bills:home',
              module: 'Bills & Payments',
              title: 'Bills Payment',
              subtitle: 'View and pay bills',
              kind: 'namedRoute',
              targetId: RouteNames.bills,
              iconKey: 'bill',
            ),
          );
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BillsScreen()),
          );
          await _loadPersonalization();
        },
      ),
      _HomeServiceItem(
        icon: Icons.favorite,
        label: 'Health Services',
        onTap: () async {
          await ServiceActivityTracker.openNamed(
            context,
            key: 'health:home',
            module: 'Health',
            title: 'Health Services',
            subtitle: 'Hospitals, clinics and medicine finder',
            routeName: RouteNames.health,
            iconKey: 'health',
          );
          await _loadPersonalization();
        },
      ),
      _HomeServiceItem(
        icon: Icons.school,
        label: 'Education Services',
        onTap: () async {
          ServiceActivityTracker.record(
            const ServiceShortcut(
              key: 'education:home',
              module: 'Education',
              title: 'Education Services',
              subtitle: 'Explore education services',
              kind: 'namedRoute',
              targetId: RouteNames.education,
              iconKey: 'education',
            ),
          );
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => EducationLocationGate()),
          );
          await _loadPersonalization();
        },
      ),
      _HomeServiceItem(
        icon: Icons.mosque,
        label: 'Islamic Services',
        onTap: () async {
          await Navigator.pushNamed(context, RouteNames.islamicServices);
          await _loadPersonalization();
        },
      ),
      _HomeServiceItem(
        icon: Icons.security,
        label: 'Alerts & Safety',
        onTap: () => ServiceActivityTracker.openNamed(
          context,
          key: 'alerts:home',
          module: 'Alerts & Safety',
          title: 'Alerts & Safety',
          subtitle: 'Reports, announcements and safety map',
          routeName: RouteNames.alerts,
          iconKey: 'alerts',
        ),
      ),
      _HomeServiceItem(
        icon: Icons.apps,
        label: 'More Services',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ServiceRequestScreen()),
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---------- Top Row: Clean Logo ----------
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/pakistanone_logo.png',
                          height: 26,
                          width: 26,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.circle,
                            color: AppColors.primaryGreen,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'PakistanOne',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ---------- Welcome Text ----------
                  Text(
                    'Assalam-o-Alaikum!',
                    style: TextStyle(fontSize: 13, color: secondaryText),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Welcome Back',
                    style: TextStyle(
                      fontSize: 24,
                      height: 1.1,
                      fontWeight: FontWeight.bold,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'How can we help you today?',
                    style: TextStyle(fontSize: 13, color: secondaryText),
                  ),

                  const SizedBox(height: 10),

                  // ---------- Location + Weather ----------
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: AppColors.primaryGreen,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 170),
                            child: Text(
                              _locationText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.wb_cloudy_outlined,
                            size: 18,
                            color: secondaryText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _temperatureText,
                            style: TextStyle(
                              fontSize: 13,
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  const _NewsCarousel(),

                  const SizedBox(height: 16),

                  // ---------- Search Bar ----------
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF355047)
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: secondaryText),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const DashboardSearchScreen(),
                              ),
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search services, places...',
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ---------- Quick Access ----------
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Quick Access',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _openQuickAccess,
                        child: const Text('View all'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _QuickAccessSection(
                    loading: _quickAccessLoading,
                    items: _recentServices,
                    onOpen: _openShortcut,
                  ),

                  const SizedBox(height: 20),

                  // ---------- All Services Heading ----------
                  Text(
                    'All Services',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: scheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ---------- Grid of Service Cards ----------
                  _IconServiceGrid(items: allServiceItems),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),

      // ---------- Bottom Navigation Bar ----------
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: isDark
            ? const Color(0xFF10241D)
            : scheme.surfaceContainerLow,
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        selectedItemColor: isDark
            ? const Color(0xFF64D5A4)
            : AppColors.primaryGreen,
        unselectedItemColor: secondaryText,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class _HomeServiceItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HomeServiceItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

class _NewsCarousel extends StatefulWidget {
  const _NewsCarousel();
  @override
  State<_NewsCarousel> createState() => _NewsCarouselState();
}

class _NewsCarouselState extends State<_NewsCarousel> {
  final PageController _pageController = PageController();
  Timer? _timer;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_current + 1) % pakistanNewsItems.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'News & updates',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NewsListScreen()),
            ),
            child: const Text('View all'),
          ),
        ],
      ),
      SizedBox(
        height: 142,
        child: PageView.builder(
          controller: _pageController,
          itemCount: pakistanNewsItems.length,
          onPageChanged: (value) => setState(() => _current = value),
          itemBuilder: (context, index) {
            final item = pakistanNewsItems[index];
            return Padding(
              padding: const EdgeInsets.only(right: 2),
              child: Material(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NewsDetailScreen(item: item),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF355047)
                            : const Color(0xFFE0E7E3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .04),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            item.image,
                            width: 112,
                            height: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                item.category,
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: AppColors.primaryGreen,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: .5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.headline,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.22,
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.time,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color:
                                            Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? const Color(0xFF9FB0A8)
                                            : AppColors.textGrey,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 17,
                                    color: AppColors.primaryGreen,
                                  ),
                                ],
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
        ),
      ),
      const SizedBox(height: 9),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          pakistanNewsItems.length,
          (index) => AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: index == _current ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: index == _current
                  ? AppColors.primaryGreen
                  : Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF355047)
                  : const Color(0xFFD3DDD8),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    ],
  );
}

class _QuickAccessSection extends StatelessWidget {
  final bool loading;
  final List<ServiceShortcut> items;
  final Future<void> Function(ServiceShortcut) onOpen;

  const _QuickAccessSection({
    required this.loading,
    required this.items,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox(
        height: 92,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        height: 82,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: .55),
          ),
        ),
        child: const Row(
          children: [
            Icon(Icons.bolt_outlined, color: AppColors.primaryGreen, size: 25),
            SizedBox(width: 11),
            Expanded(
              child: Text(
                'Open a service to see it here, or use View all to manage shortcuts.',
                style: TextStyle(fontSize: 11.5, height: 1.3),
              ),
            ),
          ],
        ),
      );
    }
    return SizedBox(
      height: 91,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          return SizedBox(
            width: 82,
            child: Material(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onOpen(item),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(5, 7, 5, 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).dividerColor.withValues(alpha: .55),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE8F5EF),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          item.icon,
                          size: 20,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9.5,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _IconServiceGrid extends StatelessWidget {
  final List<_HomeServiceItem> items;

  const _IconServiceGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.92,
      ),
      itemBuilder: (context, index) {
        final item = items[index];

        return _IconServiceCard(
          icon: item.icon,
          label: item.label,
          onTap: item.onTap,
        );
      },
    );
  }
}

class _IconServiceCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _IconServiceCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: isDark ? const Color(0xFF172E26) : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(5, 7, 5, 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? const Color(0xFF355047) : const Color(0xFFE0E7E3),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF224D3D)
                      : const Color(0xFFEAF7F0),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 23,
                  color: isDark
                      ? const Color(0xFF70DDAE)
                      : AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Center(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 9.6,
                      height: 1.1,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

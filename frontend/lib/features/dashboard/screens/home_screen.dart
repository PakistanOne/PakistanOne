import 'package:pakistanone/shared/widgets/app_text.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pakistanone/features/alerts/services/alerts_push.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/education/screens/education_location_gate.dart';
import 'package:pakistanone/features/government/screens/government_home_screen.dart';
import 'package:pakistanone/features/placeholder_modules/screens/bills_screen.dart';
import 'package:pakistanone/features/dashboard/services/weather_service.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/dashboard/screens/news_screen.dart';
import 'package:pakistanone/features/dashboard/services/nearby_news.dart';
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

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _locationText = 'Location';
  String _temperatureText = '--°C';
  bool _weatherLoading = false;
  final _newsKey = GlobalKey<_NewsCarouselState>();
  bool _quickAccessLoading = true;
  List<ServiceShortcut> _recentServices = const [];

  @override
  void initState() {
    super.initState();
    _loadWeather();
    _loadPersonalization();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AlertsPush.attach(context);
    });
  }

  @override
  void dispose() {
    AlertsPush.detach();
    super.dispose();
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
    if (_weatherLoading) return;
    _weatherLoading = true;
    try {
      final isLocationOn = await Geolocator.isLocationServiceEnabled();

      if (!isLocationOn) {
        if (!mounted) return;

        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) {
            return AlertDialog(
              title: const AppText('Location is turned off'),
              content: const AppText(
                'Please turn on your phone location to show your current city and weather.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const AppText('Not now'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(dialogContext);
                    await Geolocator.openLocationSettings();
                  },
                  child: const AppText('Open Settings'),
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
      if (!mounted) return;
      await _loadWeatherReading(position);
    } on LocationPermissionUnavailable {
      if (mounted) setState(() => _locationText = 'Allow location access');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locationText = 'Location unavailable';
        _temperatureText = '--°C';
      });
    } finally {
      _weatherLoading = false;
    }
  }

  Future<void> _loadWeatherReading(Position position) async {
    final locality = WeatherService.getLocality(position);
    try {
      final reading = await WeatherService.getWeather(
        position.latitude,
        position.longitude,
      );
      final city = reading.city ?? await locality;
      if (!mounted) return;
      setState(() {
        _locationText = city ?? 'Location found';
        _temperatureText = '${reading.temperature.round()}°C';
      });
    } catch (_) {
      final city = await locality;
      if (!mounted) return;
      setState(() {
        _locationText = city ?? 'Location found';
        _temperatureText = 'Weather unavailable';
      });
    }
  }

  Future<void> _refreshDashboard() async {
    await Future.wait([
      _loadWeather(),
      _loadPersonalization(),
      if (_newsKey.currentState case final news?) news.refresh(),
    ]);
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
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(statusBarColor: Colors.transparent),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: RefreshIndicator.noSpinner(
                onRefresh: _refreshDashboard,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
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
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(
                                    Icons.circle,
                                    color: AppColors.primaryGreen,
                                    size: 26,
                                  ),
                            ),
                            const SizedBox(width: 7),
                            AppText(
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
                      AppText(
                        'Assalam-o-Alaikum!',
                        style: TextStyle(fontSize: 13, color: secondaryText),
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        'Welcome Back',
                        style: TextStyle(
                          fontSize: 24,
                          height: 1.1,
                          fontWeight: FontWeight.bold,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 3),
                      AppText(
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
                                constraints: const BoxConstraints(
                                  maxWidth: 170,
                                ),
                                child: AppText(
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
                              AppText(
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

                      _NewsCarousel(key: _newsKey),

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
                                    builder: (_) =>
                                        const DashboardSearchScreen(),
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
                            child: AppText(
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
                            child: const AppText('View all'),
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
                      AppText(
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
  const _NewsCarousel({super.key});

  @override
  State<_NewsCarousel> createState() => _NewsCarouselState();
}

class _NewsCarouselState extends State<_NewsCarousel> {
  final NearbyNews _news = NearbyNews();
  final PageController _pageController = PageController(keepPage: false);
  List<PakistanNewsItem> _items = const [];
  Timer? _timer;
  int _current = 0;

  Future<void> refresh() async {
    if (_news.ready && !_news.loading) await _news.refresh();
  }

  @override
  void initState() {
    super.initState();
    _news.addListener(_updateItems);
    unawaited(_news.initialize());
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted ||
          !_pageController.hasClients ||
          _items.length < 2 ||
          ModalRoute.of(context)?.isCurrent == false ||
          _pageController.position.isScrollingNotifier.value) {
        return;
      }
      _pageController.animateToPage(
        (_current + 1) % _items.length,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _updateItems() {
    final articles = _news.visibleArticles;
    final items = (articles.isNotEmpty ? articles : _news.updates)
        .take(5)
        .toList();
    final resetPage =
        items.length != _items.length ||
        (items.isNotEmpty && items.first.headline != _items.first.headline);
    setState(() {
      _items = items;
      if (resetPage) _current = 0;
    });
    if (resetPage && items.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pageController.hasClients) {
          _pageController.jumpToPage(0);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _news.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppText(
                'PakistanOne updates',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: () {
                if (_news.ready && !_news.loading) unawaited(_news.refresh());
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NewsListScreen(news: _news),
                  ),
                );
              },
              child: const AppText('View all'),
            ),
          ],
        ),
        if (_items.isEmpty)
          AppText(
            _news.loading || !_news.ready
                ? 'Loading nearby news.'
                : _news.categories.isEmpty
                ? 'Choose news categories in View all.'
                : _news.failure ??
                      'No recent stories in your selected categories.',
          )
        else
          SizedBox(
            height: 142,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _items.length,
              onPageChanged: (page) => setState(() => _current = page),
              itemBuilder: (context, index) =>
                  NewsListCard.carousel(item: _items[index]),
            ),
          ),
        if (_items.length > 1) ...[
          const SizedBox(height: 9),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _items.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: index == _current ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: index == _current
                      ? colors.primary
                      : colors.onSurface.withValues(alpha: .22),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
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
              child: AppText(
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
                      AppText(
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
                  child: AppText(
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

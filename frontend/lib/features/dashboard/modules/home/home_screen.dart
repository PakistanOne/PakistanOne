import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/placeholder_screen.dart';
import '../../../../screens/education_location_gate.dart';
import '../../core/services/weather_service.dart';
import '../../../../../routes/route_names.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _locationText = 'Fetching location...';
  String _temperatureText = '--Â°C';

  @override
  void initState() {
    super.initState();
    _loadWeather();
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
        _temperatureText = '°C';
      });
    } catch (e) {
      setState(() {
        _locationText = 'Location unavailable';
        _temperatureText = '--°C';
      });
    }
  }
  void _onNavTap(int index) {
    if (index == 2) {
      Navigator.pushNamed(context, RouteNames.profile);
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  void _openPlaceholder(BuildContext context, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlaceholderScreen(title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quickAccessItems = [
      _HomeServiceItem(
        icon: Icons.local_atm,
        label: 'Nearby ATMs',
        onTap: () => _openPlaceholder(context, 'Nearby ATMs'),
      ),
      _HomeServiceItem(
        icon: Icons.medical_services,
        label: 'Pharmacies',
        onTap: () => _openPlaceholder(context, 'Pharmacies'),
      ),
      _HomeServiceItem(
        icon: Icons.local_gas_station,
        label: 'Petrol Pumps',
        onTap: () => _openPlaceholder(context, 'Petrol Pumps'),
      ),
      _HomeServiceItem(
        icon: Icons.local_hospital,
        label: 'Hospitals',
        onTap: () => _openPlaceholder(context, 'Hospitals'),
      ),
    ];

    final allServiceItems = [
      _HomeServiceItem(
        icon: Icons.account_balance,
        label: 'Government Services',
        onTap: () => _openPlaceholder(context, 'Government Services'),
      ),
      _HomeServiceItem(
        icon: Icons.receipt_long,
        label: 'Bills Payment',
        onTap: () => _openPlaceholder(context, 'Bills Payment'),
      ),
      _HomeServiceItem(
        icon: Icons.favorite,
        label: 'Health Services',
        onTap: () => _openPlaceholder(context, 'Health Services'),
      ),
      _HomeServiceItem(
        icon: Icons.directions_bus,
        label: 'Transport Services',
        onTap: () => _openPlaceholder(context, 'Transport Services'),
      ),
      _HomeServiceItem(
        icon: Icons.school,
        label: 'Education Services',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EducationLocationGate())),
      ),
      _HomeServiceItem(
        icon: Icons.mosque,
        label: 'Islamic Services',
        onTap: () => _openPlaceholder(context, 'Islamic Services'),
      ),
      _HomeServiceItem(
        icon: Icons.shopping_bag,
        label: 'Daily Life Services',
        onTap: () => _openPlaceholder(context, 'Daily Life Services'),
      ),
      _HomeServiceItem(
        icon: Icons.home_work,
        label: 'Real Estate Services',
        onTap: () => _openPlaceholder(context, 'Real Estate Services'),
      ),
      _HomeServiceItem(
        icon: Icons.security,
        label: 'Alerts & Safety',
        onTap: () => _openPlaceholder(context, 'Alerts & Safety'),
      ),
      _HomeServiceItem(
        icon: Icons.apps,
        label: 'More Services',
        onTap: () => _openPlaceholder(context, 'More Services'),
      ),
    ];

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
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
                            color: AppTheme.primaryGreen,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 7),
                        const Text(
                          'PakistanOne',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ---------- Welcome Text ----------
                  const Text(
                    'Assalam-o-Alaikum!',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textGrey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Welcome Back',
                    style: TextStyle(
                      fontSize: 24,
                      height: 1.1,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'How can we help you today?',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textGrey,
                    ),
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
                            color: AppTheme.primaryGreen,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 170,
                            ),
                            child: Text(
                              _locationText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wb_cloudy_outlined,
                            size: 18,
                            color: AppTheme.textGrey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _temperatureText,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ---------- Pakistan Banner Image ----------
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/images/dashboard/pakistan_banner.jpg',
                      width: double.infinity,
                      height: 140,
                      fit: BoxFit.cover,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ---------- Search Bar ----------
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, color: AppTheme.textGrey),
                        SizedBox(width: 8),
                        Expanded(
                          child: TextField(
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
                  const Text(
                    'Quick Access',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  _IconServiceGrid(items: quickAccessItems),

                  const SizedBox(height: 20),

                  // ---------- All Services Heading ----------
                  const Text(
                    'All Services',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        selectedItemColor: AppTheme.primaryGreen,
        unselectedItemColor: AppTheme.textGrey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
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

class _IconServiceGrid extends StatelessWidget {
  final List<_HomeServiceItem> items;

  const _IconServiceGrid({
    required this.items,
  });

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
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(5, 7, 5, 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFE0E7E3),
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
                width: 31,
                height: 31,
                decoration: const BoxDecoration(
                  color: Color(0xFFEAF7F0),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 17,
                  color: AppTheme.primaryGreen,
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
                    style: const TextStyle(
                      fontSize: 9.2,
                      height: 1.1,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textDark,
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







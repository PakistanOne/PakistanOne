import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/module_card.dart';
import '../../core/widgets/placeholder_screen.dart';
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
  String _temperatureText = '--°C';

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    try {
      final position = await WeatherService.getCurrentLocation();
      final weatherData = await WeatherService.getWeather(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _locationText = weatherData['name'] ?? 'Unknown location';
        _temperatureText = '${weatherData['main']['temp'].round()}°C';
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
      MaterialPageRoute(builder: (context) => PlaceholderScreen(title: title)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---------- Top Row: Drawer + Logo + Bell ----------
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu),
                        onPressed: () {
                          // TODO: open drawer later
                        },
                      ),
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/pakistanone_logo.png',
                            height: 24,
                            width: 24,
                            errorBuilder: (context, error, stackTrace) => Icon(Icons.circle, color: AppTheme.primaryGreen, size: 24),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'PakistanOne',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.notifications_none),
                        onPressed: () {},
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // ---------- Welcome Text ----------
                  const Text(
                    'Assalam-o-Alaikum!',
                    style: TextStyle(fontSize: 14, color: AppTheme.textGrey),
                  ),
                  const Text(
                    'Welcome Back',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'How can we help you today?',
                    style: TextStyle(fontSize: 14, color: AppTheme.textGrey),
                  ),

                  const SizedBox(height: 10),

                  // ---------- Location + Weather Row ----------
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: AppTheme.primaryGreen, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        _locationText,
                        style: const TextStyle(fontSize: 13, color: AppTheme.textDark),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.wb_cloudy_outlined, size: 18, color: AppTheme.textGrey),
                      const SizedBox(width: 4),
                      Text(
                        _temperatureText,
                        style: const TextStyle(fontSize: 13, color: AppTheme.textDark),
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

                  // ---------- Search Bar + Scan button ----------
                  Row(
                    children: [
                      Expanded(
                        child: Container(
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
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.qr_code_scanner, color: Colors.white),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ---------- Quick Access ----------
                  const Text(
                    'Quick Access',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.95,
                    children: [
                      ModuleCard(
                        icon: Icons.local_atm,
                        label: 'Nearby ATMs',
                        onTap: () => _openPlaceholder(context, 'Nearby ATMs'),
                      ),
                      ModuleCard(
                        icon: Icons.medical_services,
                        label: 'Pharmacies',
                        onTap: () => _openPlaceholder(context, 'Pharmacies'),
                      ),
                      ModuleCard(
                        icon: Icons.local_gas_station,
                        label: 'Petrol Pumps',
                        onTap: () => _openPlaceholder(context, 'Petrol Pumps'),
                      ),
                      ModuleCard(
                        icon: Icons.local_hospital,
                        label: 'Hospitals',
                        onTap: () => _openPlaceholder(context, 'Hospitals'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ---------- All Services Heading ----------
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'All Services',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'View All',
                        style: TextStyle(color: AppTheme.primaryGreen),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // ---------- Grid of Module Cards ----------
                  GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.95,
                    children: [
                      ModuleCard(
                        icon: Icons.account_balance,
                        label: 'Government Services',
                        onTap: () => _openPlaceholder(context, 'Government Services'),
                      ),
                      ModuleCard(
                        icon: Icons.receipt_long,
                        label: 'Bills Payment',
                        onTap: () => _openPlaceholder(context, 'Bills Payment'),
                      ),
                      ModuleCard(
                        icon: Icons.favorite,
                        label: 'Health Services',
                        onTap: () => _openPlaceholder(context, 'Health Services'),
                      ),
                      ModuleCard(
                        icon: Icons.directions_bus,
                        label: 'Transport Services',
                        onTap: () => _openPlaceholder(context, 'Transport Services'),
                      ),
                      ModuleCard(
                        icon: Icons.school,
                        label: 'Education Services',
                        onTap: () => _openPlaceholder(context, 'Education Services'),
                      ),
                      ModuleCard(
                        icon: Icons.mosque,
                        label: 'Islamic Services',
                        onTap: () => _openPlaceholder(context, 'Islamic Services'),
                      ),
                      ModuleCard(
                        icon: Icons.shopping_bag,
                        label: 'Daily Life Services',
                        onTap: () => _openPlaceholder(context, 'Daily Life Services'),
                      ),
                      ModuleCard(
                        icon: Icons.home_work,
                        label: 'Real Estate Services',
                        onTap: () => _openPlaceholder(context, 'Real Estate Services'),
                      ),
                      ModuleCard(
                        icon: Icons.security,
                        label: 'Alerts & Safety',
                        onTap: () => _openPlaceholder(context, 'Alerts & Safety'),
                      ),
                      ModuleCard(
                        icon: Icons.apps,
                        label: 'More Services',
                        onTap: () => _openPlaceholder(context, 'More Services'),
                      ),
                    ],
                  ),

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
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

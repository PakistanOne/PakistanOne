import 'package:flutter/material.dart';

import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/dashboard/widgets/placeholder_screen.dart';

class DashboardSearchScreen extends StatefulWidget {
  const DashboardSearchScreen({super.key});
  @override
  State<DashboardSearchScreen> createState() => _DashboardSearchScreenState();
}

class _DashboardSearchScreenState extends State<DashboardSearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  static const _items = <_SearchItem>[
    _SearchItem(
      'Government Services',
      'CNIC, passport, tax, licence, vehicles and land records',
      Icons.account_balance_outlined,
      RouteNames.governmentServices,
      [
        'cnic',
        'nadra',
        'passport',
        'driving licence',
        'license',
        'fbr',
        'tax',
        'vehicle',
        'land record',
      ],
    ),
    _SearchItem(
      'Bills & Payments',
      'Electricity, gas, water, internet and mobile bills',
      Icons.receipt_long_outlined,
      RouteNames.bills,
      [
        'bill',
        'payment',
        'electricity',
        'iesco',
        'lesco',
        'k electric',
        'gas',
        'sngpl',
        'ssgc',
        'water',
        'internet',
        'mobile',
      ],
    ),
    _SearchItem(
      'Education Services',
      'Universities, colleges, schools and smart matching',
      Icons.school_outlined,
      RouteNames.education,
      [
        'education',
        'university',
        'college',
        'school',
        'institute',
        'scholarship',
        'admission',
      ],
    ),
    _SearchItem(
      'Health Services',
      'Hospitals, doctors and health resources',
      Icons.favorite_outline_rounded,
      RouteNames.health,
      ['health', 'hospital', 'doctor', 'clinic', 'pharmacy', 'medicine'],
    ),
    _SearchItem(
      'Transport Services',
      'Public transport and travel services',
      Icons.directions_bus_outlined,
      RouteNames.transport,
      ['transport', 'bus', 'train', 'travel', 'route'],
    ),
    _SearchItem(
      'Islamic Services',
      'Prayer, mosque and Islamic resources',
      Icons.mosque_outlined,
      RouteNames.islamicServices,
      ['islamic', 'prayer', 'namaz', 'mosque', 'qibla'],
    ),
    _SearchItem(
      'Daily Life Services',
      'Useful everyday services near you',
      Icons.shopping_bag_outlined,
      RouteNames.dailyLife,
      ['daily life', 'shopping', 'nearby', 'service'],
    ),
    _SearchItem(
      'Nearby ATMs',
      'Find cash machines around your location',
      Icons.local_atm_outlined,
      null,
      ['atm', 'bank', 'cash'],
    ),
    _SearchItem(
      'Pharmacies',
      'Find nearby medicine and pharmacy services',
      Icons.medical_services_outlined,
      null,
      ['pharmacy', 'medical store', 'medicine'],
    ),
    _SearchItem(
      'Petrol Pumps',
      'Find fuel stations near you',
      Icons.local_gas_station_outlined,
      null,
      ['petrol', 'fuel', 'gas station'],
    ),
    _SearchItem(
      'Hospitals',
      'Find hospitals and emergency care',
      Icons.local_hospital_outlined,
      null,
      ['hospital', 'emergency', 'clinic'],
    ),
    _SearchItem(
      'Profile & Settings',
      'Account, appearance, privacy and security',
      Icons.manage_accounts_outlined,
      RouteNames.profile,
      [
        'profile',
        'account',
        'setting',
        'dark mode',
        'theme',
        'privacy',
        'security',
        'password',
      ],
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_SearchItem> get _results {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _items.take(6).toList();
    return _items
        .where(
          (item) =>
              item.title.toLowerCase().contains(q) ||
              item.subtitle.toLowerCase().contains(q) ||
              item.keywords.any(
                (keyword) => keyword.contains(q) || q.contains(keyword),
              ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final results = _results;
    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Search PakistanOne'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search services, bills, education...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                filled: true,
                fillColor: dark ? const Color(0xFF172E26) : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(17),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? _NoResults(query: _query)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => _ResultCard(
                      item: results[index],
                      onTap: () => _open(results[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _open(_SearchItem item) {
    if (item.route != null) {
      Navigator.pushNamed(context, item.route!);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlaceholderScreen(title: item.title)),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final _SearchItem item;
  final VoidCallback onTap;
  const _ResultCard({required this.item, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: dark ? const Color(0xFF172E26) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: dark ? const Color(0xFF355047) : const Color(0xFFE1E8E4),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: dark
                      ? const Color(0xFF224D3D)
                      : const Color(0xFFEAF7F0),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  item.icon,
                  color: dark
                      ? const Color(0xFF70DDAE)
                      : const Color(0xFF087A57),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.35,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: .62),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF95A19A)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  final String query;
  const _NoResults({required this.query});
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: const Color(0xFF087A57).withValues(alpha: .10),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: Color(0xFF087A57),
              size: 36,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'No service found',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            'There is no service matching “${query.trim()}”. Try a category such as CNIC, bills, university, hospital or transport.',
            textAlign: TextAlign.center,
            style: TextStyle(
              height: 1.5,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: .62),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SearchItem {
  final String title, subtitle;
  final IconData icon;
  final String? route;
  final List<String> keywords;
  const _SearchItem(
    this.title,
    this.subtitle,
    this.icon,
    this.route,
    this.keywords,
  );
}

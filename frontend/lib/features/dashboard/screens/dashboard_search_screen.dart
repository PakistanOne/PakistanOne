import 'dart:async';

import 'package:flutter/material.dart';

import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/dashboard/widgets/placeholder_screen.dart';
import 'package:pakistanone/features/dashboard/models/service_shortcut.dart';
import 'package:pakistanone/features/dashboard/services/service_activity_tracker.dart';
import 'package:pakistanone/features/dashboard/services/service_shortcut_navigation.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:pakistanone/features/government/screens/service_detail_screen.dart';
import 'package:pakistanone/features/government/services/government_api_service.dart';
import 'package:pakistanone/features/government/widgets/government_widgets.dart';

class DashboardSearchScreen extends StatefulWidget {
  const DashboardSearchScreen({super.key});
  @override
  State<DashboardSearchScreen> createState() => _DashboardSearchScreenState();
}

class _DashboardSearchScreenState extends State<DashboardSearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  Timer? _governmentSearchDelay;
  List<GovernmentServiceItem> _governmentResults = const [];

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
      'Hospitals, clinics, medicine finder and health resources',
      Icons.favorite_outline_rounded,
      RouteNames.health,
      [
        'health',
        'hospital',
        'doctor',
        'clinic',
        'pharmacy',
        'medicine',
        'healthcare',
      ],
      iconKey: 'health',
    ),
    _SearchItem(
      'Hospitals',
      'Find hospitals, departments, services and maps',
      Icons.local_hospital_outlined,
      null,
      ['hospital', 'hospitals', 'emergency', 'medical centre', 'healthcare'],
      kind: 'healthCategory',
      targetId: 'hospital',
      iconKey: 'hospital',
    ),
    _SearchItem(
      'Clinics',
      'Find clinics and care around you',
      Icons.medical_services_outlined,
      null,
      ['clinic', 'clinics', 'doctor', 'medical care', 'nearby clinic'],
      kind: 'healthCategory',
      targetId: 'clinic',
      iconKey: 'clinic',
    ),
    _SearchItem(
      'Medicine Finder',
      'Find, scan and compare medicines',
      Icons.medication_outlined,
      null,
      [
        'medicine',
        'medicines',
        'best medicine',
        'find medicine',
        'scan medicine',
        'barcode',
        'pharmacy',
      ],
      kind: 'healthMedicines',
      targetId: 'medicine-finder',
      iconKey: 'medicine',
    ),
    _SearchItem(
      'AI Health Assistant',
      'Ask about health records and general health information',
      Icons.chat_bubble_outline_rounded,
      null,
      [
        'health assistant',
        'medical assistant',
        'health question',
        'doctor help',
      ],
      kind: 'healthAssistant',
      targetId: 'health-assistant',
      iconKey: 'assistant',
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
      'Azan Times',
      'View daily prayer times',
      Icons.access_time_rounded,
      RouteNames.islamicAzanTimes,
      ['azan', 'azan time', 'prayer time', 'namaz time', 'salah time'],
    ),
    _SearchItem(
      'Qibla',
      'Find the Qibla direction',
      Icons.explore_rounded,
      RouteNames.islamicQibla,
      ['qibla', 'qiblah', 'direction', 'kaaba'],
    ),
    _SearchItem(
      'Azkar',
      'Read daily Azkar and duas',
      Icons.auto_stories_rounded,
      RouteNames.islamicAzkar,
      ['azkar', 'azkar', 'dua', 'duas', 'dhikr'],
    ),
    _SearchItem(
      '99 Names of Allah',
      'Explore Asma-ul-Husna and meanings',
      Icons.auto_awesome_rounded,
      RouteNames.islamicNames,
      ['99 names', 'allah names', 'asma ul husna', 'asma-ul-husna'],
    ),
    _SearchItem(
      'Prophet Names',
      'Learn the blessed names of the Prophets',
      Icons.menu_book_rounded,
      RouteNames.islamicProphetNames,
      ['prophet', 'prophet names', 'anbiya'],
    ),
    _SearchItem(
      'Tasbeeh',
      'Use the digital dhikr counter',
      Icons.touch_app_rounded,
      RouteNames.islamicTasbeeh,
      ['tasbeeh', 'tasbih', 'counter', 'dhikr'],
    ),
    _SearchItem(
      'Jamaat Timings',
      'Find nearby mosques and Jamaat timings',
      Icons.mosque_rounded,
      RouteNames.islamicJamaatTimings,
      ['jamaat', 'jamaat timing', 'jamah', 'mosque timing', 'masjid timing'],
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
      'Petrol Pumps',
      'Find fuel stations near you',
      Icons.local_gas_station_outlined,
      null,
      ['petrol', 'fuel', 'gas station'],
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
    _governmentSearchDelay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    _governmentSearchDelay?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      setState(() => _governmentResults = const []);
      return;
    }
    _governmentSearchDelay = Timer(const Duration(milliseconds: 250), () async {
      try {
        final results = await GovernmentApiService().listServices(
          search: query,
        );
        if (!mounted || _query.trim() != query) return;
        setState(() => _governmentResults = results);
      } catch (_) {
        // Keep the dashboard's local results available if the service is offline.
      }
    });
  }

  List<_SearchItem> get _results {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _items.take(6).toList();
    final modules = _items
        .where(
          (item) =>
              item.title.toLowerCase().contains(q) ||
              item.subtitle.toLowerCase().contains(q) ||
              item.keywords.any(
                (keyword) => keyword.contains(q) || q.contains(keyword),
              ),
        )
        .toList();
    final government = _governmentResults
        .map((service) => _SearchItem.government(service))
        .toList();
    return [...government, ...modules];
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
              onChanged: _onQueryChanged,
              decoration: InputDecoration(
                hintText: 'Search services, bills, education...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _controller.clear();
                          _onQueryChanged('');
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
    if (item.governmentService != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ServiceDetailScreen(service: item.governmentService!),
        ),
      );
      return;
    }
    final shortcut = item.shortcut;
    if (shortcut != null) {
      ServiceActivityTracker.record(shortcut);
      ServiceShortcutNavigation.open(context, shortcut);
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
  final String kind;
  final String? targetId;
  final String iconKey;
  final GovernmentServiceItem? governmentService;
  const _SearchItem(
    this.title,
    this.subtitle,
    this.icon,
    this.route,
    this.keywords, {
    this.kind = 'namedRoute',
    this.targetId,
    this.iconKey = 'service',
  }) : governmentService = null;

  ServiceShortcut? get shortcut {
    final destination = targetId ?? route;
    if (destination == null) return null;
    return ServiceShortcut(
      key:
          '${kind == 'namedRoute' ? 'search' : 'health'}:${destination.replaceAll('/', '-')}',
      module: kind.startsWith('health') || route == RouteNames.health
          ? 'Health'
          : 'PakistanOne',
      title: title,
      subtitle: subtitle,
      kind: kind,
      targetId: destination,
      iconKey: iconKey,
    );
  }

  _SearchItem.government(GovernmentServiceItem service)
    : title = service.title,
      subtitle = service.shortDescription.isNotEmpty
          ? service.shortDescription
          : service.department,
      icon = governmentIconFor(service.category),
      route = null,
      keywords = const [],
      kind = 'governmentService',
      targetId = service.id,
      iconKey = 'government',
      governmentService = service;
}

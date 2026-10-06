import 'package:flutter/material.dart';
import 'package:pakistanone/features/dashboard/models/service_shortcut.dart';
import 'package:pakistanone/features/dashboard/services/service_activity_tracker.dart';
import 'package:pakistanone/features/placeholder_modules/screens/module_service_nav.dart';
import 'health_screen.dart';
import 'medicine_screen.dart';
import 'health_assistant_screen.dart';

const _green = Color(0xFF006B3C);

class HealthHomeScreen extends StatefulWidget {
  const HealthHomeScreen({super.key});
  @override
  State<HealthHomeScreen> createState() => _HealthHomeScreenState();
}

class _HealthHomeScreenState extends State<HealthHomeScreen> {
  final _search = TextEditingController();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(String category, {String search = ''}) {
    final isClinic = category == 'clinic';
    final isAll = category == 'all';
    ServiceActivityTracker.record(
      ServiceShortcut(
        key: isAll
            ? 'health:search'
            : 'health:${isClinic ? 'clinics' : 'hospitals'}',
        module: 'Health',
        title: isAll
            ? 'Hospitals & Clinics'
            : isClinic
            ? 'Clinics'
            : 'Hospitals',
        subtitle: isAll
            ? 'Search hospitals and clinics'
            : isClinic
            ? 'Find clinics around you'
            : 'Find hospitals, departments and maps',
        kind: 'healthCategory',
        targetId: category,
        iconKey: isClinic ? 'clinic' : 'hospital',
      ),
    );
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HealthScreen(category: category, initialSearch: search),
      ),
    );
  }

  Future<void> _medicines() {
    ServiceActivityTracker.record(
      const ServiceShortcut(
        key: 'health:medicine-finder',
        module: 'Health',
        title: 'Medicine Finder',
        subtitle: 'Search or scan medicines',
        kind: 'healthMedicines',
        targetId: 'medicine-finder',
        iconKey: 'medicine',
      ),
    );
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MedicineScreen()),
    );
  }

  Future<void> _assistant() {
    ServiceActivityTracker.record(
      const ServiceShortcut(
        key: 'health:assistant',
        module: 'Health',
        title: 'AI Health Assistant',
        subtitle: 'Ask about health records and information',
        kind: 'healthAssistant',
        targetId: 'health-assistant',
        iconKey: 'assistant',
      ),
    );
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HealthAssistantScreen()),
    );
  }

  void _runSearch() {
    final query = _search.text.trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please type something to search.')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    _open('all', search: query);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = Theme.of(context).colorScheme.onSurface;
    return Scaffold(
      backgroundColor: dark ? const Color(0xFF0F1F1A) : const Color(0xFFF7FAF8),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.only(bottom: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: foreground,
                        size: 20,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Health Services',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const ModuleServiceNav(selected: 'Health', accent: _green),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      Image.asset(
                        'assets/images/health_care_photo.jpg',
                        width: double.infinity,
                        height: 185,
                        fit: BoxFit.cover,
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                _green.withValues(alpha: .94),
                              ],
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
                            Text(
                              'HEALTH PORTAL',
                              style: TextStyle(
                                color: Color(0xFFBDE8D1),
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Find care, closer to you',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Hospitals, clinics and healthcare in Abbottabad',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _runSearch(),
                  decoration: InputDecoration(
                    hintText: 'Search hospitals, clinics and services...',
                    hintStyle: const TextStyle(
                      color: Color(0xFF7B8580),
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(Icons.search, color: _green),
                    suffixIcon: IconButton(
                      onPressed: _runSearch,
                      icon: const Icon(
                        Icons.arrow_forward_rounded,
                        color: _green,
                      ),
                    ),
                    filled: true,
                    fillColor: dark ? const Color(0xFF172E26) : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE0E7E3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE0E7E3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: _green, width: 1.4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Text(
                  'Hospital Care',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: foreground,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: LayoutBuilder(
                  builder: (context, constraints) => GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: constraints.maxWidth < 330 ? 114 : 104,
                    ),
                    children: [
                      _CareCard(
                        title: 'Hospitals',
                        subtitle: 'Departments, services and maps',
                        icon: Icons.local_hospital_rounded,
                        onTap: () => _open('hospital'),
                      ),
                      _CareCard(
                        title: 'Clinics',
                        subtitle: 'Find care around you',
                        icon: Icons.medical_services_rounded,
                        onTap: () => _open('clinic'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: _MedicineFinder(onTap: _medicines),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Material(
                  color: dark ? const Color(0xFF172E26) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: _assistant,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _green.withValues(alpha: .12),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF7F0),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              color: _green,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'AI Health Assistant',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: foreground,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Ask about our records or general health information',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    height: 1.4,
                                    color: dark
                                        ? Colors.white70
                                        : const Color(0xFF66716B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: _green,
                            size: 22,
                          ),
                        ],
                      ),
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

class _CareCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  const _CareCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: dark ? const Color(0xFF172E26) : const Color(0xFFEAF7F0),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _green.withValues(alpha: .12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .028),
                blurRadius: 9,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .76),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: _green, size: 24),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12.2,
                        fontWeight: FontWeight.w700,
                        color: dark ? Colors.white : const Color(0xFF17211C),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.2,
                        height: 1.25,
                        color: dark ? Colors.white70 : const Color(0xFF66716B),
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

class _MedicineFinder extends StatelessWidget {
  final VoidCallback onTap;
  const _MedicineFinder({required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    borderRadius: BorderRadius.circular(24),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: _green.withValues(alpha: .18),
              blurRadius: 22,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/health_medicine_photo.jpg',
                  fit: BoxFit.cover,
                ),
              ),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .16),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: .18),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.medication_rounded,
                                  color: Color(0xFFB9FFD4),
                                  size: 13,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'MEDICINE FINDER',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9.5,
                                    letterSpacing: .55,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Find the best medicine',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Search medicines, scan a barcode and explore community feedback.',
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
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: _green,
                        size: 23,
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
}

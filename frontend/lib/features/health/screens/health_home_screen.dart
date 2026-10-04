import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/placeholder_modules/screens/module_service_nav.dart';

import '../widgets/health_ui.dart';
import 'health_screen.dart';

class HealthHomeScreen extends StatefulWidget {
  const HealthHomeScreen({super.key});

  @override
  State<HealthHomeScreen> createState() => _HealthHomeScreenState();
}

class _HealthHomeScreenState extends State<HealthHomeScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(String category, {String search = ''}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HealthScreen(
          category: category,
          initialSearch: search,
        ),
      ),
    );
  }

  void _searchFacilities() {
    FocusScope.of(context).unfocus();

    _open(
      'all',
      search: _search.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text(
          'Health Services',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              const SizedBox(height: 16),

              const ModuleServiceNav(
                selected: 'Health',
                accent: healthGreen,
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Main Health Banner
                    const HealthBanner(
                      label: 'HEALTH PORTAL',
                      title: 'Find care, closer to you',
                      subtitle:
                          'Find hospitals, clinics and healthcare services in Abbottabad',
                    ),

                    const SizedBox(height: 20),

                    // Search Section
                    _buildSearchBox(theme),

                    const SizedBox(height: 30),

                    // Section Heading
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 5,
                          height: 28,
                          decoration: BoxDecoration(
                            color: healthGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Health Services',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Choose a service to find healthcare facilities and contact information.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark
                            ? Colors.white70
                            : AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Health Categories
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 650;

                        return GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: isWide ? 3 : 2,
                          mainAxisExtent: isWide ? 175 : 180,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          children: [
                            _category(
                              title: 'Hospitals',
                              subtitle:
                                  'Explore hospitals, departments and services',
                              icon: Icons.local_hospital_outlined,
                              category: 'hospital',
                            ),
                            _category(
                              title: 'Clinics',
                              subtitle:
                                  'Find clinics and available healthcare services',
                              icon: Icons.medical_services_outlined,
                              category: 'clinic',
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 28),

                    // Nearby Care Section
                    Text(
                      'Explore Care',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    InkWell(
                      onTap: () => _open('all'),
                      borderRadius: BorderRadius.circular(24),
                      child: const HealthBanner(
                        label: 'NEARBY CARE',
                        title: 'Explore hospitals and clinics',
                        subtitle:
                            'View healthcare facilities and their contact details',
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Helpful Information
                    HealthPanel(
                      title: 'Healthcare Information',
                      icon: Icons.info_outline_rounded,
                      children: [
                        Text(
                          'Facility information is collected for Abbottabad. '
                          'Available contact details, services and departments '
                          'are shown for each healthcare facility.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                            color: isDark
                                ? Colors.white70
                                : AppColors.textSecondary,
                          ),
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
    );
  }

  Widget _buildSearchBox(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : healthGreen.withValues(alpha: 0.12),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: TextField(
        controller: _search,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _searchFacilities(),
        decoration: InputDecoration(
          hintText: 'Search hospitals or clinics...',
          hintStyle: TextStyle(
            color: isDark ? Colors.white54 : AppColors.textSecondary,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: healthGreen,
          ),
          suffixIcon: Padding(
            padding: const EdgeInsets.all(6),
            child: Material(
              color: healthGreen,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: _searchFacilities,
                borderRadius: BorderRadius.circular(14),
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
              ),
            ),
          ),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }

  Widget _category({
    required String title,
    required String subtitle,
    required IconData icon,
    required String category,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _open(category),
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark
                ? theme.colorScheme.surface
                : AppColors.lightGreenBackground,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : healthGreen.withValues(alpha: 0.15),
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.035),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: healthGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      icon,
                      color: healthGreen,
                      size: 27,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: healthGreen.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: healthGreen,
                      size: 18,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: isDark ? Colors.white : AppColors.darkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Expanded(
                child: Text(
                  subtitle,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color:
                        isDark ? Colors.white70 : AppColors.textSecondary,
                    height: 1.35,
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
import 'package:flutter/material.dart';
import 'package:pakistanone/shared/widgets/floating_assistant_button.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:pakistanone/features/government/screens/application_tracking_screen.dart';
import 'package:pakistanone/features/government/screens/assistant_chat_screen.dart';
import 'package:pakistanone/features/government/screens/category_browse_screen.dart';
import 'package:pakistanone/features/government/screens/government_service_map_screen.dart';
import 'package:pakistanone/features/government/services/government_api_service.dart';
import 'package:pakistanone/features/government/widgets/government_widgets.dart';
import 'package:pakistanone/features/dashboard/models/service_shortcut.dart';
import 'package:pakistanone/features/dashboard/services/personalization_service.dart';
import 'package:pakistanone/features/placeholder_modules/screens/module_service_nav.dart';
import 'package:pakistanone/shared/widgets/loading_indicator.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class GovernmentHomeScreen extends StatefulWidget {
  const GovernmentHomeScreen({super.key});

  @override
  State<GovernmentHomeScreen> createState() => _GovernmentHomeScreenState();
}

class _GovernmentHomeScreenState extends State<GovernmentHomeScreen> {
  final _api = GovernmentApiService();
  final _searchController = TextEditingController();
  List<GovernmentServiceItem> _services = const [];
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final services = await _api.listServices();
      if (mounted) setState(() => _services = services);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  Future<void> _openCategory(String category) async {
    final shortcut = ServiceShortcut(
      key: 'government:${category.toLowerCase()}',
      module: 'Government',
      title: category,
      subtitle: 'Government services',
      kind: 'governmentCategory',
      targetId: category,
      iconKey: category.toLowerCase().contains('certificate')
          ? 'certificate'
          : 'government',
    );
    try {
      await PersonalizationService.instance.addToQuickAccess(shortcut);
    } catch (_) {
      // The category should still open if personalization is unavailable.
    }
    if (!mounted) return;
    _open(CategoryBrowseScreen(category: category));
  }

  void _search() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Please type a service to search.')),
      );
      return;
    }
    _open(CategoryBrowseScreen(title: 'Search results', initialSearch: query));
  }

  @override
  Widget build(BuildContext context) {
    final categories =
        _services.map((service) => service.category).toSet().toList()..sort();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _header()),
              const SliverToBoxAdapter(
                child: ModuleServiceNav(
                  selected: 'Government',
                  accent: AppColors.primary,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 14)),
              SliverToBoxAdapter(
                child: GovernmentViewSwitch(
                  onSwitch: () =>
                      _open(GovernmentServiceMapScreen(services: _services)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
                sliver: SliverToBoxAdapter(child: _hero()),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                sliver: SliverToBoxAdapter(child: _searchField()),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                sliver: SliverToBoxAdapter(child: _governmentTools()),
              ),
              if (_loading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: LoadingIndicator(),
                )
              else if (_error != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorState(message: _error!, onRetry: _load),
                )
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 13),
                  sliver: SliverToBoxAdapter(
                    child: AppText(
                      'Government services',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.58,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final category = categories[index];
                      final count = _services
                          .where((service) => service.category == category)
                          .length;
                      return _CategoryCard(
                        category: category,
                        count: count,
                        onTap: () => _openCategory(category),
                      );
                    }, childCount: categories.length),
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 30)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        const Expanded(
          child: AppText(
            'Government Services',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
        ),
        FloatingAssistantButton(
          label: 'Government AI Assistant',
          onPressed: () => _open(const AssistantChatScreen()),
        ),
      ],
    ),
  );

  Widget _hero() => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: Stack(
      children: [
        Image.asset(
          'assets/images/dashboard/citizen_services.png',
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
                  AppColors.primary.withValues(alpha: .94),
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
              AppText(
                'GOVERNMENT PORTAL',
                style: TextStyle(
                  color: AppColors.secondaryLight,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              SizedBox(height: 5),
              AppText(
                'Access public services with confidence',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 4),
              AppText(
                'Requirements, official links and nearby offices',
                style: TextStyle(color: Colors.white70, fontSize: 11.5),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _searchField() => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(17),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: .05),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _search(),
      decoration: InputDecoration(
        hintText: 'Search services, documents or departments'.tr(context),
        hintStyle: const TextStyle(fontSize: 12.5),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
        suffixIcon: IconButton(
          onPressed: _search,
          icon: const Icon(Icons.arrow_forward_rounded),
          color: AppColors.primary,
        ),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide(color: governmentBorder(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide(color: governmentBorder(context)),
        ),
      ),
    ),
  );

  Widget _governmentTools() => _QuickAction(
    icon: Icons.timeline_rounded,
    label: 'Track applications',
    onTap: () => _open(const ApplicationTrackingScreen()),
  );
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: governmentBorder(context)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: governmentTint(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary, size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppText(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _CategoryCard extends StatelessWidget {
  final String category;
  final int count;
  final VoidCallback onTap;
  const _CategoryCard({
    required this.category,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: governmentTint(context),
    borderRadius: BorderRadius.circular(19),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: governmentBorder(context)),
        ),
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                governmentIconFor(category),
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    category,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  AppText(
                    '$count ${count == 1 ? 'service' : 'services'}',
                    style: TextStyle(
                      fontSize: 10,
                      color: governmentMutedText(context),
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

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 58,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          AppText(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const AppText('Try again'),
          ),
        ],
      ),
    ),
  );
}

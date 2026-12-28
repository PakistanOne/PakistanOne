import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/dashboard/models/service_shortcut.dart';
import 'package:pakistanone/features/dashboard/services/personalization_service.dart';
import 'package:pakistanone/features/dashboard/services/service_shortcut_navigation.dart';
import 'package:pakistanone/features/government/services/government_api_service.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class QuickAccessScreen extends StatefulWidget {
  const QuickAccessScreen({super.key});

  @override
  State<QuickAccessScreen> createState() => _QuickAccessScreenState();
}

class _QuickAccessScreenState extends State<QuickAccessScreen> {
  bool _loading = true;
  String? _error;
  List<ServiceShortcut> _recent = const [];
  List<ServiceShortcut> _catalog = const [];

  static final _builtInServices = [
    ServiceShortcut(
      key: 'education:university',
      module: 'Education',
      title: 'Universities',
      subtitle: 'Compare programs and fees',
      kind: 'educationCategory',
      targetId: 'university',
      iconKey: 'university',
    ),
    ServiceShortcut(
      key: 'education:college',
      module: 'Education',
      title: 'Colleges',
      subtitle: 'Explore nearby colleges',
      kind: 'educationCategory',
      targetId: 'college',
      iconKey: 'college',
    ),
    ServiceShortcut(
      key: 'education:school',
      module: 'Education',
      title: 'Schools',
      subtitle: 'Find schools around you',
      kind: 'educationCategory',
      targetId: 'school',
      iconKey: 'school',
    ),
    ServiceShortcut(
      key: 'education:coaching',
      module: 'Education',
      title: 'Coaching Centres',
      subtitle: 'Discover coaching academies',
      kind: 'educationCategory',
      targetId: 'coaching',
      iconKey: 'coaching',
    ),
    const ServiceShortcut(
      key: 'islamic:azan-times',
      module: 'Islamic',
      title: 'Azan Times',
      subtitle: 'View daily prayer times',
      kind: 'namedRoute',
      targetId: RouteNames.islamicAzanTimes,
      iconKey: 'prayer',
    ),
    const ServiceShortcut(
      key: 'islamic:qibla',
      module: 'Islamic',
      title: 'Qibla',
      subtitle: 'Find Qibla direction',
      kind: 'namedRoute',
      targetId: RouteNames.islamicQibla,
      iconKey: 'qibla',
    ),
    const ServiceShortcut(
      key: 'islamic:azkar',
      module: 'Islamic',
      title: 'Azkar',
      subtitle: 'Read daily Azkar',
      kind: 'namedRoute',
      targetId: RouteNames.islamicAzkar,
      iconKey: 'azkar',
    ),
    const ServiceShortcut(
      key: 'islamic:names',
      module: 'Islamic',
      title: '99 Names',
      subtitle: 'Explore Asma-ul-Husna',
      kind: 'namedRoute',
      targetId: RouteNames.islamicNames,
      iconKey: 'names',
    ),
    const ServiceShortcut(
      key: 'islamic:jamaat-timings',
      module: 'Islamic',
      title: 'Jamaat Timings',
      subtitle: 'Find nearby mosques and Jamaat timings',
      kind: 'namedRoute',
      targetId: RouteNames.islamicJamaatTimings,
      iconKey: 'prayer',
    ),
    const ServiceShortcut(
      key: 'health:hospitals',
      module: 'Health',
      title: 'Hospitals',
      subtitle: 'Find hospitals, departments and maps',
      kind: 'healthCategory',
      targetId: 'hospital',
      iconKey: 'hospital',
    ),
    const ServiceShortcut(
      key: 'health:clinics',
      module: 'Health',
      title: 'Clinics',
      subtitle: 'Find clinics around you',
      kind: 'healthCategory',
      targetId: 'clinic',
      iconKey: 'clinic',
    ),
    const ServiceShortcut(
      key: 'health:medicine-finder',
      module: 'Health',
      title: 'Medicine Finder',
      subtitle: 'Search or scan medicines',
      kind: 'healthMedicines',
      targetId: 'medicine-finder',
      iconKey: 'medicine',
    ),
    const ServiceShortcut(
      key: 'health:assistant',
      module: 'Health',
      title: 'AI Health Assistant',
      subtitle: 'Ask about health records and information',
      kind: 'healthAssistant',
      targetId: 'health-assistant',
      iconKey: 'assistant',
    ),
    ...[
      'Electricity',
      'Gas',
      'Water',
      'Internet',
      'Mobile',
      'Education Fee',
    ].map(
      (title) => ServiceShortcut(
        key: 'bills:${title.toLowerCase()}',
        module: 'Bills & Payments',
        title: title,
        subtitle: 'View and pay $title bills',
        kind: 'namedRoute',
        targetId: RouteNames.billLookup(title),
        iconKey: 'bill',
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final snapshot = await PersonalizationService.instance.load();
      List<ServiceShortcut> government = const [];
      try {
        final services = await GovernmentApiService().listServices();
        final categories =
            services
                .map((item) => item.category)
                .where((item) => item.isNotEmpty)
                .toSet()
                .toList()
              ..sort();
        government = categories
            .map(
              (category) => ServiceShortcut(
                key: 'government:${category.toLowerCase()}',
                module: 'Government',
                title: category,
                subtitle: 'Government services',
                kind: 'governmentCategory',
                targetId: category,
                iconKey: category.toLowerCase().contains('certificate')
                    ? 'certificate'
                    : 'government',
              ),
            )
            .toList();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _recent = snapshot.recent;
        _catalog = [..._builtInServices, ...government];
      });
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

  Future<void> _remove(ServiceShortcut item) async {
    await PersonalizationService.instance.removeFromQuickAccess(item.key);
    await _load();
  }

  Future<void> _save(ServiceShortcut item) async {
    try {
      await PersonalizationService.instance.save(item);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText('${item.title} saved to your profile.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    }
  }

  Future<void> _openAddServices() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => _AddServicesScreen(
          catalog: _catalog,
          addedKeys: _recent.map((item) => item.key).toSet(),
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const AppText('Quick Access'),
      actions: [
        TextButton.icon(
          onPressed: _openAddServices,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFFFFFFFF),
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
          ),
          icon: const Icon(Icons.add_circle_outline_rounded),
          label: const AppText('Add services'),
        ),
        const SizedBox(width: 4),
      ],
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? _ErrorState(message: _error!, onRetry: _load)
        : _ShortcutList(
            items: _recent,
            emptyIcon: Icons.bolt_outlined,
            emptyTitle: 'No Quick Access services',
            emptyMessage:
                'Open a service or use Add services to create a shortcut.',
            onOpen: (item) => ServiceShortcutNavigation.open(context, item),
            onRemove: _remove,
            onSave: _save,
          ),
  );
}

class _ShortcutList extends StatelessWidget {
  final List<ServiceShortcut> items;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final ValueChanged<ServiceShortcut> onOpen;
  final Future<void> Function(ServiceShortcut) onRemove;
  final Future<void> Function(ServiceShortcut) onSave;

  const _ShortcutList({
    required this.items,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onOpen,
    required this.onRemove,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return _EmptyState(
        icon: emptyIcon,
        title: emptyTitle,
        message: emptyMessage,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 9),
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(14, 7, 4, 7),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFE7F5EE),
              child: Icon(item.icon, color: AppColors.primaryGreen),
            ),
            title: AppText(
              item.title,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            subtitle: AppText(
              item.subtitle.isEmpty ? item.module : item.subtitle,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            onTap: () => onOpen(item),
            trailing: PopupMenuButton<String>(
              tooltip: 'Manage service'.tr(context),
              onSelected: (value) async {
                if (value == 'save') await onSave(item);
                if (value == 'remove') await onRemove(item);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'save',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.bookmark_add_outlined),
                    title: AppText('Save service'),
                  ),
                ),
                PopupMenuItem(
                  value: 'remove',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.remove_circle_outline_rounded),
                    title: AppText('Remove from Quick Access'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AddServicesScreen extends StatefulWidget {
  final List<ServiceShortcut> catalog;
  final Set<String> addedKeys;
  const _AddServicesScreen({required this.catalog, required this.addedKeys});

  @override
  State<_AddServicesScreen> createState() => _AddServicesScreenState();
}

class _AddServicesScreenState extends State<_AddServicesScreen> {
  late final Set<String> _addedKeys = {...widget.addedKeys};
  String? _addingKey;

  Future<void> _add(ServiceShortcut item) async {
    setState(() => _addingKey = item.key);
    try {
      await PersonalizationService.instance.addToQuickAccess(item);
      if (mounted) setState(() => _addedKeys.add(item.key));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _addingKey = null);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const AppText('Add Services')),
    body: _CatalogList(
      items: widget.catalog,
      addedKeys: _addedKeys,
      addingKey: _addingKey,
      onAdd: _add,
    ),
  );
}

class _CatalogList extends StatelessWidget {
  final List<ServiceShortcut> items;
  final Set<String> addedKeys;
  final String? addingKey;
  final Future<void> Function(ServiceShortcut) onAdd;

  const _CatalogList({
    required this.items,
    required this.addedKeys,
    required this.addingKey,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Services unavailable',
        message: 'Please try again when the service connection is available.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = items[index];
        final added = addedKeys.contains(item.key);
        return ListTile(
          leading: CircleAvatar(child: Icon(item.icon)),
          title: AppText(
            item.title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: AppText(item.module),
          trailing: added
              ? const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primaryGreen,
                )
              : addingKey == item.key
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : IconButton(
                  tooltip: 'Add to Quick Access'.tr(context),
                  onPressed: () => onAdd(item),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 55, color: AppColors.primaryGreen),
          const SizedBox(height: 13),
          AppText(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 5),
          AppText(message, textAlign: TextAlign.center),
        ],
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
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 50),
          const SizedBox(height: 12),
          AppText(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const AppText('Try again')),
        ],
      ),
    ),
  );
}

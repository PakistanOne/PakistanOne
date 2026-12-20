import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/dashboard/models/service_shortcut.dart';
import 'package:pakistanone/features/dashboard/services/personalization_service.dart';
import 'package:pakistanone/features/dashboard/services/service_shortcut_navigation.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class SavedServicesScreen extends StatefulWidget {
  const SavedServicesScreen({super.key});

  @override
  State<SavedServicesScreen> createState() => _SavedServicesScreenState();
}

class _SavedServicesScreenState extends State<SavedServicesScreen> {
  bool _loading = true;
  String? _error;
  List<ServiceShortcut> _services = const [];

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
      final data = await PersonalizationService.instance.load();
      if (mounted) setState(() => _services = data.saved);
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
    await PersonalizationService.instance.removeSaved(item.key);
    if (mounted) {
      setState(
        () => _services = _services
            .where((service) => service.key != item.key)
            .toList(),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const AppText('Saved Services')),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    size: 48,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  AppText(_error!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _load,
                    child: const AppText('Try again'),
                  ),
                ],
              ),
            ),
          )
        : _services.isEmpty
        ? const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bookmark_add_outlined,
                    size: 58,
                    color: AppColors.primaryGreen,
                  ),
                  SizedBox(height: 14),
                  AppText(
                    'No saved services yet',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 6),
                  AppText(
                    'Use the bookmark option in Quick Access to keep important services here.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        : ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _services.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = _services[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFE8F5EF),
                    child: Icon(item.icon, color: AppColors.primaryGreen),
                  ),
                  title: AppText(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: AppText(
                    item.subtitle.isEmpty ? item.module : item.subtitle,
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove saved service'.tr(context),
                    onPressed: () => _remove(item),
                    icon: const Icon(Icons.bookmark_remove_outlined),
                  ),
                  onTap: () => ServiceShortcutNavigation.open(context, item),
                ),
              );
            },
          ),
  );
}

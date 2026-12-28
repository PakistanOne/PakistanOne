import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pakistanone/core/providers/app_settings_provider.dart';
import 'package:pakistanone/shared/widgets/app_text.dart';

class LanguageSelectorTile extends StatelessWidget {
  const LanguageSelectorTile({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsProvider>();
    return ListTile(
      leading: const Icon(Icons.language_rounded),
      title: const AppText('Language'),
      subtitle: AppText(settings.isUrdu ? 'Urdu (اردو)' : 'English'),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: AppText(
                  'Choose language',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              ListTile(
                title: const AppText('English'),
                trailing: settings.locale.languageCode == 'en'
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => _select(sheetContext, 'en'),
              ),
              ListTile(
                title: const AppText('Urdu (اردو)'),
                trailing: settings.locale.languageCode == 'ur'
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => _select(sheetContext, 'ur'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _select(BuildContext context, String? value) async {
    if (value == null) return;
    await context.read<AppSettingsProvider>().setLocale(Locale(value));
    if (context.mounted) Navigator.pop(context);
  }
}

class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsProvider>();
    return PopupMenuButton<String>(
      tooltip: settings.isUrdu ? 'زبان تبدیل کریں' : 'Change language',
      initialValue: settings.locale.languageCode,
      onSelected: (value) =>
          context.read<AppSettingsProvider>().setLocale(Locale(value)),
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'en', child: AppText('English')),
        PopupMenuItem(value: 'ur', child: AppText('Urdu (اردو)')),
      ],
      child: Semantics(
        button: true,
        label: settings.isUrdu ? 'زبان تبدیل کریں' : 'Change language',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.language_rounded, size: 18),
              const SizedBox(width: 6),
              AppText(settings.isUrdu ? 'اردو' : 'EN'),
            ],
          ),
        ),
      ),
    );
  }
}

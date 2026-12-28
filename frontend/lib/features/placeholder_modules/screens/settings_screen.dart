import 'package:flutter/material.dart';
import 'package:pakistanone/core/routing/route_names.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:pakistanone/shared/widgets/language_selector.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppText('Settings Screen')),
      body: ListView(
        children: [
          const LanguageSelectorTile(),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.contacts_outlined),
            title: const AppText('Emergency Contacts'),
            subtitle: const AppText(
              'Official helplines and your Safety Network',
            ),
            onTap: () =>
                Navigator.pushNamed(context, RouteNames.emergencyContacts),
          ),
        ],
      ),
    );
  }
}

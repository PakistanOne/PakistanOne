import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:pakistanone/core/routing/route_names.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppText('Settings Screen')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.contacts_outlined),
            title: const AppText('Emergency Contacts'),
            subtitle: const AppText('Official helplines and your Safety Network'),
            onTap: () =>
                Navigator.pushNamed(context, RouteNames.emergencyContacts),
          ),
        ],
      ),
    );
  }
}

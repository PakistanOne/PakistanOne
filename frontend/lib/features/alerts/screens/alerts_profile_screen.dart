import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/screens/alerts_activity.dart';
import 'package:pakistanone/features/auth/providers/auth_provider.dart';

class AlertsProfileScreen extends StatelessWidget {
  const AlertsProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      appBar: AppBar(
        title: const AppText('Profile'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
              title: AppText(user?.fullName ?? 'PakistanOne account'),
              subtitle: AppText(user?.email ?? ''),
              onTap: () => Navigator.pushNamed(context, RouteNames.profile),
            ),
          ),
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: .09),
            child: ListTile(
              leading: const Icon(Icons.history_rounded),
              title: const AppText('My Activity'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => const _ActivityWithBack()),
              ),
            ),
          ),
          for (final (label, icon, route) in [
            (
              'Emergency Contacts',
              Icons.contacts_outlined,
              RouteNames.emergencyContacts,
            ),
            (
              'Notifications, Location & Privacy',
              Icons.settings_outlined,
              RouteNames.alertsSettings,
            ),
            ('Help & Support', Icons.help_outline, RouteNames.alertsSupport),
            if (user?.role == 'admin')
              (
                'Alerts Admin',
                Icons.admin_panel_settings_outlined,
                RouteNames.alertsAdmin,
              ),
          ])
            ListTile(
              leading: Icon(icon),
              title: AppText(label),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, route),
            ),
        ],
      ),
    );
  }
}

class _ActivityWithBack extends StatelessWidget {
  const _ActivityWithBack();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const AppText('My Activity')),
    body: const AlertsActivity(),
  );
}

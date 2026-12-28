import 'package:flutter/material.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class DashboardHomeScreen extends StatelessWidget {
  const DashboardHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppText('Dashboard Home Screen')),
      body: const Center(child: AppText('Dashboard Home Screen Placeholder')),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppText('Health Screen')),
      body: const Center(child: AppText('Health Screen Placeholder')),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class DailyLifeScreen extends StatelessWidget {
  const DailyLifeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppText('Daily Life Screen')),
      body: const Center(child: AppText('Daily Life Screen Placeholder')),
    );
  }
}

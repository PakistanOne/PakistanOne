import 'package:flutter/material.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class IslamicServicesScreen extends StatelessWidget {
  const IslamicServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppText('Islamic Services Screen')),
      body: const Center(child: AppText('Islamic Services Screen Placeholder')),
    );
  }
}

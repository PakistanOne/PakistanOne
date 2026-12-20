import 'package:flutter/material.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class TourismScreen extends StatelessWidget {
  const TourismScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppText('Tourism Screen')),
      body: const Center(child: AppText('Tourism Screen Placeholder')),
    );
  }
}

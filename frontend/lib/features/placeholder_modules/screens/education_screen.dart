import 'package:flutter/material.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class EducationScreen extends StatelessWidget {
  const EducationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppText('Education Screen')),
      body: const Center(child: AppText('Education Screen Placeholder')),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class TransportScreen extends StatelessWidget {
  const TransportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppText('Transport Screen')),
      body: const Center(child: AppText('Transport Screen Placeholder')),
    );
  }
}

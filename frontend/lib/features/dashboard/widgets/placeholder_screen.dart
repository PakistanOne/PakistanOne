import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: AppText(title),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: AppText(
          'This is the $title',
          style: const TextStyle(fontSize: 18, color: AppColors.textDark),
        ),
      ),
    );
  }
}

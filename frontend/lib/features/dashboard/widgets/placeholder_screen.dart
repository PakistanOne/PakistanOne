import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Text(
          'This is the $title',
          style: const TextStyle(fontSize: 18, color: AppColors.textDark),
        ),
      ),
    );
  }
}
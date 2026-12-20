import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pakistanone/core/theme/app_colors.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

const healthGreen = AppColors.primaryGreen;

Future<Position> healthPosition() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw Exception('Please turn on location.');
  }

  var permission = await Geolocator.checkPermission();

  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw Exception('Location permission is unavailable.');
  }

  return Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
  ).timeout(const Duration(seconds: 15));
}

class HospitalOwnershipLabel extends StatelessWidget {
  const HospitalOwnershipLabel({super.key, required this.ownership});
  final String ownership;

  @override
  Widget build(BuildContext context) {
    final label = switch (ownership) {
      'government' => 'Government hospital',
      'private' => 'Private hospital',
      _ => 'Hospital ownership unverified',
    };
    return AppText(
      label,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: Theme.of(context).colorScheme.error,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class HealthBanner extends StatelessWidget {
  final String label;
  final String title;
  final String subtitle;

  const HealthBanner({
    super.key,
    required this.label,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.primaryLight, AppColors.primaryDark],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  label,
                  style: text.labelLarge?.copyWith(
                    color: AppColors.buttonText,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const Icon(
                Icons.health_and_safety_outlined,
                color: AppColors.buttonText,
                size: 36,
              ),
            ],
          ),
          const SizedBox(height: 24),
          AppText(
            title,
            style: text.headlineSmall?.copyWith(
              color: AppColors.buttonText,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          AppText(
            subtitle,
            style: text.bodyMedium?.copyWith(color: AppColors.buttonText),
          ),
        ],
      ),
    );
  }
}

class HealthPanel extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const HealthPanel({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderColor),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.lightGreenBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: healthGreen),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppText(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

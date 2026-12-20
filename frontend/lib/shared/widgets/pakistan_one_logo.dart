import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class PakistanOneLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const PakistanOneLogo({super.key, this.size = 60, this.showText = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // The asset logo
        Image.asset(
          'assets/images/pakistanone_logo.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return AppText(
              'PakistanOne',
              style: TextStyle(
                color: AppColors.primaryGreen,
                fontSize: size * 0.4,
                fontWeight: FontWeight.bold,
              ),
            );
          },
        ),
        if (showText) ...[
          const SizedBox(width: 12),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'PakistanOne',
                style: TextStyle(
                  fontSize: size * 0.45,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryGreen,
                  letterSpacing: -0.5,
                ),
              ),
              AppText(
                'One Nation, One App',
                style: TextStyle(
                  fontSize: size * 0.20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primaryGreen.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

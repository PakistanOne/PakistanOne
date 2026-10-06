import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';

const hospitalIllustrationAssets = <String, String>{
  'abbott-surgical-hospital-abbottabad':
      'assets/images/health_illustration_abbott-surgical-hospital-abbottabad.png',
  'abdur-rauf-medical-center-abbottabad':
      'assets/images/health_illustration_abdur-rauf-medical-center-abbottabad.png',
  'al-azam-hospital-abbottabad':
      'assets/images/health_illustration_al-azam-hospital-abbottabad.png',
  'al-falah-international-hospital-abbottabad':
      'assets/images/health_illustration_al-falah-international-hospital-abbottabad.png',
  'al-rasheed-hospital-and-kidney-center-abbottabad':
      'assets/images/health_illustration_al-rasheed-hospital-and-kidney-center-abbottabad.png',
  'chinar-hospital-and-dialysis-center-abbottabad':
      'assets/images/health_illustration_chinar-hospital-and-dialysis-center-abbottabad.png',
  'ehsun-general-hospital-abbottabad':
      'assets/images/health_illustration_ehsun-general-hospital-abbottabad.png',
  'nighat-medical-center-abbottabad':
      'assets/images/health_illustration_nighat-medical-center-abbottabad.png',
  'valley-medical-complex-abbottabad':
      'assets/images/health_illustration_valley-medical-complex-abbottabad.png',
};

/// Prefers verified photos; named illustrations cover selected missing hospitals.
class HealthImage extends StatelessWidget {
  final String url;
  final String? illustrationAsset;
  final BoxFit fit;
  final String label;
  final IconData fallback;
  const HealthImage({
    super.key,
    required this.url,
    this.illustrationAsset,
    this.fit = BoxFit.cover,
    required this.label,
    required this.fallback,
  });
  @override
  Widget build(BuildContext context) {
    final iconPlaceholder = ColoredBox(
      color: AppColors.lightGreenBackground,
      child: Center(
        child: Icon(fallback, color: AppColors.primaryGreen, size: 40),
      ),
    );
    final placeholder = illustrationAsset == null
        ? iconPlaceholder
        : ColoredBox(
            color: const Color(0xFFF7FAF8),
            child: Image.asset(
              illustrationAsset!,
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
              semanticLabel: '$label — AI-generated hospital illustration',
              errorBuilder: (_, __, ___) => iconPlaceholder,
            ),
          );
    if (url.startsWith('assets/images/') && !url.contains('..')) {
      return Image.asset(
        url,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: label,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !['https', 'http'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      return placeholder;
    }
    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      semanticLabel: label,
      errorBuilder: (_, __, ___) => placeholder,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : placeholder,
    );
  }
}

import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';

import 'package:pakistanone/shared/widgets/pakistan_one_logo.dart';

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showBackButton;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
        child: Column(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 38),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: showBackButton ? 42 : 0,
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: PakistanOneLogo(size: 38, showText: true),
                    ),
                  ),
                  if (showBackButton)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 38,
                          height: 38,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: dark ? Colors.white : const Color(0xFF27352F),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppText(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                height: 1.15,
                fontWeight: FontWeight.w800,
                letterSpacing: -.35,
                color: dark ? Colors.white : const Color(0xFF17231E),
              ),
            ),
            const SizedBox(height: 7),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 330),
              child: AppText(
                subtitle.replaceAll('\n', ' '),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: dark
                      ? const Color(0xFF9FB0A8)
                      : const Color(0xFF6B7871),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

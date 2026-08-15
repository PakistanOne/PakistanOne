import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pakistanone/features/auth/providers/auth_provider.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/auth/services/google_auth_service.dart';
import 'package:pakistanone/core/routing/route_names.dart';

class GoogleButton extends StatelessWidget {
  final String text;

  const GoogleButton({super.key, this.text = 'Continue with Google'});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () async {
          final result = await GoogleAuthService.signInWithGoogle();

          if (!context.mounted) return;

          if (result == "cancelled") {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Google Sign-In cancelled'),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.red,
              ),
            );
          } else if (result.startsWith("Error") ||
              result.startsWith("PlatformException") ||
              result.startsWith("GoogleSignInException")) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.red,
              ),
            );
          } else {
            // result is the idToken, let's authenticate with the backend
            final success = await context.read<AuthProvider>().loginWithGoogle(
              result,
            );

            if (!context.mounted) return;

            if (success) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Google Sign-In successful!'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.primaryGreen,
                ),
              );
              Navigator.pushReplacementNamed(context, RouteNames.dashboard);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    context.read<AuthProvider>().errorMessage ??
                        'Backend login failed',
                  ),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: const BorderSide(color: AppColors.borderColor),
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF172E26)
              : AppColors.cardBackground,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/google_logo.png',
              height: 24,
              width: 24,
              errorBuilder: (context, error, stackTrace) {
                return const Text(
                  'G',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

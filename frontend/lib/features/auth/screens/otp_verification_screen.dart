import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/shared/widgets/custom_text_field.dart';
import 'package:pakistanone/shared/widgets/primary_button.dart';
import 'package:pakistanone/features/auth/providers/auth_provider.dart';
import 'package:pakistanone/shared/widgets/auth_header.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/core/utils/snackbar_util.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:pakistanone/core/localization/app_localizations.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  String? _validateOtp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'OTP is required'.trCurrent;
    }
    if (value.trim().length != 6) {
      return 'OTP must be exactly 6 digits'.trCurrent;
    }
    if (int.tryParse(value.trim()) == null) {
      return 'OTP must be numeric'.trCurrent;
    }
    return null;
  }

  void _handleVerifyOtp() async {
    if (_formKey.currentState?.validate() ?? false) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      FocusScope.of(context).unfocus();

      final success = await authProvider.verifyOtp(_otpController.text.trim());

      if (!mounted) return;

      if (success) {
        SnackbarUtil.showSuccess(context, 'OTP verified successfully');
        Navigator.pushReplacementNamed(context, RouteNames.resetPassword);
      } else {
        SnackbarUtil.showError(
          context,
          authProvider.errorMessage ?? 'OTP verification failed',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final recoveryEmail = context.read<AuthProvider>().recoveryEmail;

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF0F1F1A)
          : AppColors.lightGreenBackground,
      body: SingleChildScrollView(
        child: Column(
          children: [
            AuthHeader(
              title: 'Verify OTP',
              subtitle: recoveryEmail != null && recoveryEmail.isNotEmpty
                  ? 'Enter the 6-digit OTP sent to\n$recoveryEmail'
                  : 'Enter the 6-digit OTP sent to your email',
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      label: 'OTP Code',
                      hintText: 'e.g. 123456'.tr(context),
                      controller: _otpController,
                      prefixIcon: Icons.password,
                      keyboardType: TextInputType.number,
                      validator: _validateOtp,
                    ),
                    const SizedBox(height: 32),

                    Consumer<AuthProvider>(
                      builder: (context, authProvider, child) {
                        return PrimaryButton(
                          text: 'Verify OTP',
                          isLoading: authProvider.isLoading,
                          onPressed: _handleVerifyOtp,
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          color: AppColors.primaryGreen,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        AppText(
                          'Secure and private.',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                        const AppText(
                          ' Your data is protected.',
                          style: TextStyle(
                            color: AppColors.primaryGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

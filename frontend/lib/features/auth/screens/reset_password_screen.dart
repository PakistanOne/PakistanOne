import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/shared/widgets/password_text_field.dart';
import 'package:pakistanone/shared/widgets/primary_button.dart';
import 'package:pakistanone/features/auth/providers/auth_provider.dart';
import 'package:pakistanone/shared/widgets/auth_header.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/core/utils/snackbar_util.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:pakistanone/core/localization/app_localizations.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required'.trCurrent;
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters'.trCurrent;
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password'.trCurrent;
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match'.trCurrent;
    }
    return null;
  }

  void _handleResetPassword() async {
    if (_formKey.currentState?.validate() ?? false) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      FocusScope.of(context).unfocus();

      final success = await authProvider.resetPassword(
        _passwordController.text,
      );

      if (!mounted) return;

      if (success) {
        SnackbarUtil.showSuccess(
          context,
          'Password reset successfully! Please login.',
        );
        Navigator.popUntil(context, ModalRoute.withName(RouteNames.login));
      } else {
        SnackbarUtil.showError(
          context,
          authProvider.errorMessage ?? 'Password reset failed',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF0F1F1A)
          : AppColors.lightGreenBackground,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthHeader(
              title: 'Create New Password',
              subtitle:
                  'Your new password must be different\nfrom previously used passwords.',
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PasswordTextField(
                      label: 'New Password',
                      hintText: 'New Password'.tr(context),
                      controller: _passwordController,
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: 16),
                    PasswordTextField(
                      label: 'Confirm New Password',
                      hintText: 'Confirm New Password'.tr(context),
                      controller: _confirmPasswordController,
                      validator: _validateConfirmPassword,
                    ),
                    const SizedBox(height: 32),

                    Consumer<AuthProvider>(
                      builder: (context, authProvider, child) {
                        return PrimaryButton(
                          text: 'Reset Password',
                          isLoading: authProvider.isLoading,
                          onPressed: _handleResetPassword,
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

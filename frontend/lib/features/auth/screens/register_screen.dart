import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pakistanone/shared/widgets/custom_text_field.dart';
import 'package:pakistanone/shared/widgets/password_text_field.dart';
import 'package:pakistanone/shared/widgets/primary_button.dart';
import 'package:pakistanone/features/auth/providers/auth_provider.dart';
import 'package:pakistanone/shared/widgets/auth_header.dart';
import 'package:pakistanone/shared/widgets/auth_divider.dart';
import 'package:pakistanone/shared/widgets/google_button.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/core/utils/snackbar_util.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:pakistanone/core/localization/app_localizations.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _agreedToTerms = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full Name is required'.trCurrent;
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required'.trCurrent;
    }
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address'.trCurrent;
    }
    return null;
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

  void _handleRegister() async {
    if (!_agreedToTerms) {
      SnackbarUtil.showWarning(
        context,
        'Please agree to the Terms & Conditions',
      );
      return;
    }

    if (_formKey.currentState?.validate() ?? false) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      FocusScope.of(context).unfocus();

      final success = await authProvider.register(
        _fullNameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      if (success) {
        SnackbarUtil.showSuccess(context, 'Registration successful');
        Navigator.pop(context); // Go back to login screen
      } else {
        SnackbarUtil.showError(
          context,
          authProvider.errorMessage ?? 'Registration failed',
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
              title: 'Create Account',
              subtitle: 'Join PakistanOne and\nget access to all services',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      label: 'Full Name',
                      hintText: 'Full Name'.tr(context),
                      controller: _fullNameController,
                      prefixIcon: Icons.person_outline,
                      keyboardType: TextInputType.name,
                      validator: _validateFullName,
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      label: 'Email Address',
                      hintText: 'Email Address'.tr(context),
                      controller: _emailController,
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 10),
                    PasswordTextField(
                      label: 'Password',
                      hintText: 'Password'.tr(context),
                      controller: _passwordController,
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: 10),
                    PasswordTextField(
                      label: 'Confirm Password',
                      hintText: 'Confirm Password'.tr(context),
                      controller: _confirmPasswordController,
                      validator: _validateConfirmPassword,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _agreedToTerms,
                            activeColor: AppColors.primaryGreen,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            onChanged: (val) {
                              setState(() {
                                _agreedToTerms = val ?? false;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: .62),
                              ),
                              children: [
                                TextSpan(text: 'I agree to the '.tr(context)),
                                TextSpan(
                                  text: 'Terms & Conditions'.tr(context),
                                  style: const TextStyle(
                                    color: AppColors.primaryGreen,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {},
                                ),
                                TextSpan(text: ' and '.tr(context)),
                                TextSpan(
                                  text: 'Privacy Policy'.tr(context),
                                  style: const TextStyle(
                                    color: AppColors.primaryGreen,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {},
                                ),
                                TextSpan(
                                  text: AppLocalizations.of(context).isUrdu
                                      ? ' سے متفق ہوں'
                                      : '',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Consumer<AuthProvider>(
                      builder: (context, authProvider, child) {
                        return PrimaryButton(
                          text: 'Create Account',
                          isLoading: authProvider.isLoading,
                          onPressed: _handleRegister,
                        );
                      },
                    ),
                    const AuthDivider(text: 'or continue with'),
                    const GoogleButton(text: 'Sign up with Google'),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppText(
                          "Already have an account?",
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: .58),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: AppText(
                            'Login',
                            style: const TextStyle(
                              color: AppColors.primaryGreen,
                              fontWeight: FontWeight.bold,
                            ),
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

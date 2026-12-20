import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/shared/widgets/custom_text_field.dart';
import 'package:pakistanone/shared/widgets/password_text_field.dart';
import 'package:pakistanone/shared/widgets/primary_button.dart';
import 'package:pakistanone/features/auth/providers/auth_provider.dart';
import 'package:pakistanone/shared/widgets/auth_divider.dart';
import 'package:pakistanone/shared/widgets/google_button.dart';
import 'package:pakistanone/shared/widgets/pakistan_one_logo.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/core/utils/snackbar_util.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:pakistanone/shared/widgets/language_selector.dart';
import 'package:pakistanone/core/localization/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _rememberMe = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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
    return null;
  }

  void _handleLogin() async {
    if (_formKey.currentState?.validate() ?? false) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      FocusScope.of(context).unfocus();

      final success = await authProvider.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      if (success) {
        SnackbarUtil.showSuccess(context, 'Login successful');
        Navigator.pushReplacementNamed(context, RouteNames.dashboard);
      } else {
        SnackbarUtil.showError(
          context,
          authProvider.errorMessage ?? 'Login failed',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF0F1F1A)
          : AppColors.lightGreenBackground,
      body: SafeArea(
        child: Stack(
          children: [
            const PositionedDirectional(
              top: 12,
              end: 16,
              child: LanguageMenuButton(),
            ),
            LayoutBuilder(
              builder: (context, constraints) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(
                            child: PakistanOneLogo(size: 62, showText: true),
                          ),
                          const SizedBox(height: 30),
                          AppText(
                            'Welcome back',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.35,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 7),
                          AppText(
                            'Sign in to continue to PakistanOne',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: .58),
                            ),
                          ),
                          const SizedBox(height: 26),
                          CustomTextField(
                            label: 'Email Address',
                            hintText: 'Email Address'.tr(context),
                            controller: _emailController,
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: _validateEmail,
                          ),
                          const SizedBox(height: 12),
                          PasswordTextField(
                            label: 'Password',
                            hintText: 'Password'.tr(context),
                            controller: _passwordController,
                            validator: _validatePassword,
                          ),
                          const SizedBox(height: 7),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  SizedBox(
                                    width: 21,
                                    height: 21,
                                    child: Checkbox(
                                      value: _rememberMe,
                                      activeColor: AppColors.primaryGreen,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      onChanged: (val) {
                                        setState(() {
                                          _rememberMe = val ?? false;
                                        });
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const AppText(
                                    'Remember Me',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              TextButton(
                                onPressed: () => Navigator.pushNamed(
                                  context,
                                  RouteNames.forgotPassword,
                                ),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(50, 30),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: AppText(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: AppColors.primaryGreen,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Consumer<AuthProvider>(
                            builder: (context, authProvider, child) {
                              return PrimaryButton(
                                text: 'Login',
                                isLoading: authProvider.isLoading,
                                onPressed: _handleLogin,
                              );
                            },
                          ),
                          const AuthDivider(text: 'or continue with'),
                          const GoogleButton(text: 'Sign in with Google'),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppText(
                                "Don't have an account?",
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: .58),
                                  fontSize: 12.5,
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pushNamed(
                                  context,
                                  RouteNames.register,
                                ),
                                child: AppText(
                                  'Register',
                                  style: TextStyle(
                                    color: AppColors.primaryGreen,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/otp_verification_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import 'package:pakistanone/features/dashboard/modules/home/home_screen.dart';
import '../screens/modules/bills_screen.dart';
import '../screens/modules/daily_life_screen.dart';
import '../screens/modules/education_screen.dart';
import '../screens/modules/government_services_screen.dart';
import '../screens/modules/health_screen.dart';
import '../screens/modules/islamic_services_screen.dart';
import '../screens/modules/profile_screen.dart';
import '../screens/modules/settings_screen.dart';
import '../screens/modules/tourism_screen.dart';
import '../screens/modules/transport_screen.dart';
import '../screens/splash/splash_screen.dart';
import 'route_names.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // Authentication
      case RouteNames.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen(), settings: settings);
      case RouteNames.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen(), settings: settings);
      case RouteNames.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen(), settings: settings);
      case RouteNames.forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen(), settings: settings);
      case RouteNames.otpVerification:
        return MaterialPageRoute(builder: (_) => const OtpVerificationScreen(), settings: settings);
      case RouteNames.resetPassword:
        return MaterialPageRoute(builder: (_) => const ResetPasswordScreen(), settings: settings);

      // Dashboard
      case RouteNames.dashboard:
        return MaterialPageRoute(builder: (_) => const HomeScreen(), settings: settings);

      // Future Modules
      case RouteNames.education:
        return MaterialPageRoute(builder: (_) => const EducationScreen(), settings: settings);
      case RouteNames.health:
        return MaterialPageRoute(builder: (_) => const HealthScreen(), settings: settings);
      case RouteNames.governmentServices:
        return MaterialPageRoute(builder: (_) => const GovernmentServicesScreen(), settings: settings);
      case RouteNames.bills:
        return MaterialPageRoute(builder: (_) => const BillsScreen(), settings: settings);
      case RouteNames.transport:
        return MaterialPageRoute(builder: (_) => const TransportScreen(), settings: settings);
      case RouteNames.islamicServices:
        return MaterialPageRoute(builder: (_) => const IslamicServicesScreen(), settings: settings);
      case RouteNames.dailyLife:
        return MaterialPageRoute(builder: (_) => const DailyLifeScreen(), settings: settings);
      case RouteNames.tourism:
        return MaterialPageRoute(builder: (_) => const TourismScreen(), settings: settings);
      case RouteNames.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen(), settings: settings);
      case RouteNames.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen(), settings: settings);

      // Default/Fallback Route
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}


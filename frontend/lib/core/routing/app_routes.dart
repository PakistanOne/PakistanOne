import 'package:flutter/material.dart';

import 'package:pakistanone/features/auth/screens/login_screen.dart';
import 'package:pakistanone/features/auth/screens/register_screen.dart';
import 'package:pakistanone/features/auth/screens/forgot_password_screen.dart';
import 'package:pakistanone/features/auth/screens/otp_verification_screen.dart';
import 'package:pakistanone/features/auth/screens/reset_password_screen.dart';
import 'package:pakistanone/features/dashboard/screens/home_screen.dart';
import 'package:pakistanone/features/placeholder_modules/screens/bills_screen.dart';
import 'package:pakistanone/features/placeholder_modules/screens/daily_life_screen.dart';
import 'package:pakistanone/features/government/screens/government_home_screen.dart';
import 'package:pakistanone/features/placeholder_modules/screens/health_screen.dart';
import 'package:pakistanone/features/islamic/screens/islamic_home_screen.dart';
import 'package:pakistanone/features/islamic/screens/azan_times_screen.dart';
import 'package:pakistanone/features/islamic/screens/azkar_screen.dart';
import 'package:pakistanone/features/islamic/screens/islamic_names_screen.dart';
import 'package:pakistanone/features/islamic/screens/qibla_screen.dart';
import 'package:pakistanone/features/islamic/screens/tasbeeh_screen.dart';
import 'package:pakistanone/features/islamic/screens/jamaat_map_screen.dart';
import 'package:pakistanone/features/placeholder_modules/screens/profile_screen.dart';
import 'package:pakistanone/features/placeholder_modules/screens/settings_screen.dart';
import 'package:pakistanone/features/placeholder_modules/screens/tourism_screen.dart';
import 'package:pakistanone/features/placeholder_modules/screens/transport_screen.dart';
import 'package:pakistanone/features/education/screens/education_location_gate.dart';
import 'package:pakistanone/features/e_identity/screens/e_identity_screen.dart';
import 'package:pakistanone/features/splash/screens/splash_screen.dart';
import 'package:pakistanone/core/routing/route_names.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // Authentication
      case RouteNames.splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
      case RouteNames.login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      case RouteNames.register:
        return MaterialPageRoute(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );
      case RouteNames.forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordScreen(),
          settings: settings,
        );
      case RouteNames.otpVerification:
        return MaterialPageRoute(
          builder: (_) => const OtpVerificationScreen(),
          settings: settings,
        );
      case RouteNames.resetPassword:
        return MaterialPageRoute(
          builder: (_) => const ResetPasswordScreen(),
          settings: settings,
        );

      // Dashboard
      case RouteNames.dashboard:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );

      // Future Modules
      case RouteNames.education:
        return MaterialPageRoute(
          builder: (_) => const EducationLocationGate(),
          settings: settings,
        );
      case RouteNames.health:
        return MaterialPageRoute(
          builder: (_) => const HealthScreen(),
          settings: settings,
        );
      case RouteNames.governmentServices:
        return MaterialPageRoute(
          builder: (_) => const GovernmentHomeScreen(),
          settings: settings,
        );
      case RouteNames.bills:
        return MaterialPageRoute(
          builder: (_) => const BillsScreen(),
          settings: settings,
        );
      case RouteNames.transport:
        return MaterialPageRoute(
          builder: (_) => const TransportScreen(),
          settings: settings,
        );
      case RouteNames.islamicServices:
        return MaterialPageRoute(
          builder: (_) => const IslamicHomeScreen(),
          settings: settings,
        );
      case RouteNames.islamicAzanTimes:
        return MaterialPageRoute(
          builder: (_) => const AzanTimesScreen(),
          settings: settings,
        );
      case RouteNames.islamicQibla:
        return MaterialPageRoute(
          builder: (_) => const QiblaScreen(),
          settings: settings,
        );
      case RouteNames.islamicAzkar:
        return MaterialPageRoute(
          builder: (_) => const AzkarScreen(),
          settings: settings,
        );
      case RouteNames.islamicNames:
        return MaterialPageRoute(
          builder: (_) => const IslamicNamesScreen(),
          settings: settings,
        );
      case RouteNames.islamicProphetNames:
        return MaterialPageRoute(
          builder: (_) => const IslamicNamesScreen(prophet: true),
          settings: settings,
        );
      case RouteNames.islamicTasbeeh:
        return MaterialPageRoute(
          builder: (_) => const TasbeehScreen(),
          settings: settings,
        );
      case RouteNames.islamicJamaatTimings:
        return MaterialPageRoute(
          builder: (_) => const JamaatMapScreen(),
          settings: settings,
        );
      case RouteNames.dailyLife:
        return MaterialPageRoute(
          builder: (_) => const DailyLifeScreen(),
          settings: settings,
        );
      case RouteNames.tourism:
        return MaterialPageRoute(
          builder: (_) => const TourismScreen(),
          settings: settings,
        );
      case RouteNames.profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
          settings: settings,
        );
      case RouteNames.eIdentity:
        return MaterialPageRoute(
          builder: (_) => const EIdentityScreen(),
          settings: settings,
        );
      case RouteNames.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );

      // Default/Fallback Route
      default:
        const billPrefix = '/bills/lookup/';
        if (settings.name?.startsWith(billPrefix) == true) {
          final provider = Uri.decodeComponent(
            settings.name!.substring(billPrefix.length),
          );
          return MaterialPageRoute(
            builder: (_) => BillsScreen.lookup(provider),
            settings: settings,
          );
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pakistanone/core/theme/app_theme.dart';
import 'package:pakistanone/core/routing/app_routes.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/auth/providers/auth_provider.dart';
import 'package:pakistanone/core/providers/app_settings_provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:pakistanone/core/localization/app_localizations.dart';

void main() {
  runApp(const PakistanOneApp());
}

class PakistanOneApp extends StatelessWidget {
  const PakistanOneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AppSettingsProvider()),
      ],
      child: Consumer<AppSettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
          title: 'PakistanOne',
          debugShowCheckedModeBanner: false,
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: settings.themeMode,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          initialRoute: RouteNames.splash,
          onGenerateRoute: AppRoutes.generateRoute,
        ),
      ),
    );
  }
}

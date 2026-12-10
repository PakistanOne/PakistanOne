class RouteNames {
  // Authentication
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';
  static const String resetPassword = '/reset-password';

  // Dashboard
  static const String dashboard = '/dashboard';
  static const String alerts = '/alerts';
  static const String alertDetails = '/alerts/details';
  static const String emergencyContacts = '/alerts/emergency-contacts';
  static const String safetyNetwork = '/alerts/safety-network';
  static const String emergencySos = '/alerts/sos';
  static const String sosHistory = '/alerts/sos/history';
  static const String alertsProfile = '/alerts/profile';
  static const String alertsSettings = '/alerts/settings';
  static const String alertsSavedPlaces = '/alerts/places';
  static const String alertsSupport = '/alerts/support';
  static const String alertsAdmin = '/alerts/admin';

  // Future Modules
  static const String education = '/education';
  static const String health = '/health';
  static const String governmentServices = '/government-services';
  static const String bills = '/bills';
  static const String transport = '/transport';
  static const String islamicServices = '/islamic-services';
  static const String islamicAzanTimes = '/islamic-services/azan-times';
  static const String islamicQibla = '/islamic-services/qibla';
  static const String islamicAzkar = '/islamic-services/azkar';
  static const String islamicNames = '/islamic-services/names';
  static const String islamicProphetNames = '/islamic-services/prophet-names';
  static const String islamicTasbeeh = '/islamic-services/tasbeeh';
  static const String islamicJamaatTimings = '/islamic-services/jamaat-timings';
  static String billLookup(String provider) =>
      '/bills/lookup/${Uri.encodeComponent(provider)}';
  static const String dailyLife = '/daily-life';
  static const String tourism = '/tourism';
  static const String profile = '/profile';
  static const String eIdentity = '/e-identity';
  static const String settings = '/settings';
}

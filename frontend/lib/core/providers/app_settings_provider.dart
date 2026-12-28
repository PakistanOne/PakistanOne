import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pakistanone/core/localization/app_localizations.dart';

class AppSettingsProvider extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  static const _themeKey = 'app_theme_mode';
  static const _languageKey = 'app_language_code';

  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = const Locale('en');
  bool _pushNotifications = true;
  bool _serviceUpdates = true;
  bool _billReminders = true;
  bool _biometricLock = false;
  bool _profileDiscoverable = false;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get isUrdu => _locale.languageCode == 'ur';
  bool get pushNotifications => _pushNotifications;
  bool get serviceUpdates => _serviceUpdates;
  bool get billReminders => _billReminders;
  bool get biometricLock => _biometricLock;
  bool get profileDiscoverable => _profileDiscoverable;

  AppSettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final values = await Future.wait([
      _storage.read(key: _themeKey),
      _storage.read(key: _languageKey),
    ]);
    _themeMode = switch (values[0]) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _locale = Locale(values[1] == 'ur' ? 'ur' : 'en');
    AppLocaleState.setLocale(_locale);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _storage.write(key: _themeKey, value: mode.name);
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    final languageCode = locale.languageCode == 'ur' ? 'ur' : 'en';
    _locale = Locale(languageCode);
    AppLocaleState.setLocale(_locale);
    await _storage.write(key: _languageKey, value: languageCode);
    notifyListeners();
  }

  void setPushNotifications(bool value) {
    _pushNotifications = value;
    notifyListeners();
  }

  void setServiceUpdates(bool value) {
    _serviceUpdates = value;
    notifyListeners();
  }

  void setBillReminders(bool value) {
    _billReminders = value;
    notifyListeners();
  }

  void setBiometricLock(bool value) {
    _biometricLock = value;
    notifyListeners();
  }

  void setProfileDiscoverable(bool value) {
    _profileDiscoverable = value;
    notifyListeners();
  }
}

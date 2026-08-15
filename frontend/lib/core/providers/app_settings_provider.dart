import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppSettingsProvider extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  static const _themeKey = 'app_theme_mode';

  ThemeMode _themeMode = ThemeMode.system;
  bool _pushNotifications = true;
  bool _serviceUpdates = true;
  bool _billReminders = true;
  bool _biometricLock = false;
  bool _profileDiscoverable = false;

  ThemeMode get themeMode => _themeMode;
  bool get pushNotifications => _pushNotifications;
  bool get serviceUpdates => _serviceUpdates;
  bool get billReminders => _billReminders;
  bool get biometricLock => _biometricLock;
  bool get profileDiscoverable => _profileDiscoverable;

  AppSettingsProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final saved = await _storage.read(key: _themeKey);
    _themeMode = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _storage.write(key: _themeKey, value: mode.name);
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

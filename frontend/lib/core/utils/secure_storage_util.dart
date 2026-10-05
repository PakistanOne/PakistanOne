import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pakistanone/features/islamic/services/jamaat_reminder_service.dart';

class SecureStorageUtil {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'auth_token';

  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  static Future<void> deleteToken() async {
    try {
      await JamaatReminderService.clear();
    } finally {
      await _storage.delete(key: _tokenKey);
    }
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Android owns reminders and notification actions, including restoration when
/// the Flutter app is not running. No token is stored in native alarm settings.
class JamaatReminderService {
  static const _channel = MethodChannel('pakistanone/jamaat_reminders');
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> permissions() async {
    if (!supported) {
      throw UnsupportedError(
        'Phone silent reminders are available on Android.',
      );
    }
    await _channel.invokeMethod<bool>('permissions');
  }

  static Future<bool> ready(String mosqueId) async {
    if (!supported) return false;
    final status = await _channel.invokeMapMethod<String, dynamic>('status', {
      'mosqueId': mosqueId,
    });
    return status?['ready'] == true;
  }

  static Future<bool> automatic(String mosqueId) async {
    if (!supported) return false;
    final status = await _channel.invokeMapMethod<String, dynamic>('status', {
      'mosqueId': mosqueId,
    });
    return status?['automatic'] == true;
  }

  static Future<void> setAutomatic(String mosqueId, bool automatic) async {
    if (!supported) {
      throw UnsupportedError(
        'Phone silent reminders are available on Android.',
      );
    }
    await _channel.invokeMethod<void>('setAutomatic', {
      'mosqueId': mosqueId,
      'automatic': automatic,
    });
  }

  static Future<int> enable(
    String mosqueId,
    String name,
    String base, {
    bool automatic = false,
  }) async {
    return await _channel.invokeMethod<int>('enable', {
          'mosqueId': mosqueId,
          'name': name,
          'base': base,
          'automatic': automatic,
        }) ??
        0;
  }

  static Future<void> disable(String mosqueId) async {
    if (supported) {
      await _channel.invokeMethod<void>('disable', {'mosqueId': mosqueId});
    }
  }

  static Future<void> refresh() async {
    if (supported) await _channel.invokeMethod<int>('refresh');
  }

  static Future<void> clear() async {
    if (supported) await _channel.invokeMethod<void>('clear');
  }
}

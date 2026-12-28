import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PhoneContacts {
  static const _channel = MethodChannel('pakistanone/phone_contacts');
  static bool get available =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<({String name, String phone})?> pick() async {
    final contact = await _channel.invokeMapMethod<String, String>('pick');
    final phone = contact?['phone']?.trim() ?? '';
    if (phone.isEmpty) return null;
    final name = contact?['name']?.trim() ?? '';
    return (name: name.isEmpty ? phone : name, phone: phone);
  }
}

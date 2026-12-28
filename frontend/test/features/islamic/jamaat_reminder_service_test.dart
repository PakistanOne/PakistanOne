import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/islamic/services/jamaat_reminder_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('pakistanone/jamaat_reminders');
  final calls = <MethodCall>[];
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (call.method == 'status') {
            return {'enabled': true, 'ready': true, 'automatic': true};
          }
          if (call.method == 'enable') return 4;
          return null;
        });
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });
  test('uses persisted native readiness', () async {
    expect(await JamaatReminderService.ready('mosque-1'), true);
    expect(calls.single.arguments['mosqueId'], 'mosque-1');
  });
  test('enable selects mosque and gateway without an auth token', () async {
    expect(
      await JamaatReminderService.enable(
        'mosque-1',
        'Test Masjid',
        'http://localhost:3000',
      ),
      4,
    );
    expect(calls.single.arguments, {
      'mosqueId': 'mosque-1',
      'name': 'Test Masjid',
      'base': 'http://localhost:3000',
      'automatic': false,
    });
  });
  test('old native preferences without a mode remain manual', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          channel,
          (_) async => {'enabled': true, 'ready': true},
        );
    expect(await JamaatReminderService.automatic('legacy-mosque'), false);
  });
  test('automatic preference is persisted natively per mosque', () async {
    expect(await JamaatReminderService.automatic('mosque-1'), true);
    await JamaatReminderService.setAutomatic('mosque-1', false);
    expect(calls.last.method, 'setAutomatic');
    expect(calls.last.arguments, {'mosqueId': 'mosque-1', 'automatic': false});
    await JamaatReminderService.enable(
      'mosque-2',
      'Masjid',
      'http://localhost:3000',
      automatic: true,
    );
    expect(calls.last.arguments['automatic'], true);
  });
  test('disable is mosque-specific and logout clears reminders', () async {
    await JamaatReminderService.disable('mosque-1');
    await JamaatReminderService.clear();
    expect(calls.map((call) => call.method), ['disable', 'clear']);
    expect(calls.first.arguments['mosqueId'], 'mosque-1');
  });
  test('iOS does not claim phone sound control', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(await JamaatReminderService.ready('mosque-1'), false);
    await expectLater(
      JamaatReminderService.permissions(),
      throwsUnsupportedError,
    );
    expect(calls, isEmpty);
  });
}

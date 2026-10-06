import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/health/widgets/health_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter.baseflow.com/geolocator');
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null),
  );
  test(
    'disabled GPS returns a usable error without requesting permission',
    () async {
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            if (call.method == 'isLocationServiceEnabled') return false;
            return null;
          });
      await expectLater(healthPosition(), throwsA(isA<Exception>()));
      expect(calls, ['isLocationServiceEnabled']);
    },
  );
  test('permanently denied location does not request a position', () async {
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          if (call.method == 'isLocationServiceEnabled') return true;
          if (call.method == 'checkPermission') return 1;
          return null;
        });
    await expectLater(healthPosition(), throwsA(isA<Exception>()));
    expect(calls, ['isLocationServiceEnabled', 'checkPermission']);
  });
}

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pakistanone/features/islamic/services/jamaat_location_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const geo = MethodChannel('flutter.baseflow.com/geolocator');
  const native = MethodChannel('pakistanone/location');
  final methods = <String>[];
  Map<String, dynamic> point({
    Duration age = Duration.zero,
    double accuracy = 100,
  }) => {
    'latitude': 34.1688,
    'longitude': 73.2215,
    'accuracy': accuracy,
    'timestamp': DateTime.now().subtract(age).millisecondsSinceEpoch,
    'altitude': 0.0,
    'altitude_accuracy': 0.0,
    'heading': 0.0,
    'heading_accuracy': 0.0,
    'speed': 0.0,
    'speed_accuracy': 0.0,
  };
  Future<dynamic> Function(MethodCall)? custom;
  dynamic cached;
  dynamic fallback;
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    methods.clear();
    custom = null;
    cached = null;
    fallback = point();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(geo, (call) async {
          methods.add(call.method);
          if (custom != null) return custom!(call);
          if (call.method == 'isLocationServiceEnabled') return true;
          if (call.method == 'checkPermission') return 2;
          if (call.method == 'getLastKnownPosition') return cached;
          if (call.method == 'getCurrentPosition') {
            throw PlatformException(code: 'POSITION_UNAVAILABLE');
          }
          return null;
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(native, (call) async {
          methods.add('native:${call.method}');
          return fallback;
        });
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(geo, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(native, null);
  });
  test('uses recent cached fix without waiting for a new GPS fix', () async {
    cached = point(age: const Duration(minutes: 2));
    expect((await JamaatLocationService.current()).latitude, 34.1688);
    expect(methods, isNot(contains('getCurrentPosition')));
  });
  test(
    'stale cache is rejected and native provider used when fused fails',
    () async {
      cached = point(age: const Duration(hours: 2));
      expect((await JamaatLocationService.current()).longitude, 73.2215);
      expect(methods, contains('native:current'));
    },
  );
  test(
    'no provider fix yields actionable error rather than invented coordinates',
    () async {
      fallback = null;
      await expectLater(
        JamaatLocationService.current(),
        throwsA(
          predicate(
            (error) =>
                error.toString().contains('could not provide a location'),
          ),
        ),
      );
    },
  );
  test('disabled service stops before requesting coordinates', () async {
    custom = (call) async =>
        call.method == 'isLocationServiceEnabled' ? false : null;
    await expectLater(
      JamaatLocationService.current(),
      throwsA(
        predicate(
          (error) => error.toString().contains('Location is turned off'),
        ),
      ),
    );
    expect(methods, ['isLocationServiceEnabled']);
  });
  test('permanently denied permission does not use cached location', () async {
    custom = (call) async =>
        call.method == 'isLocationServiceEnabled' ? true : 1;
    await expectLater(
      JamaatLocationService.current(),
      throwsA(
        predicate((error) => error.toString().contains('App Permissions')),
      ),
    );
    expect(methods, isNot(contains('getLastKnownPosition')));
  });
  test('invalid and excessively inaccurate positions are rejected', () {
    expect(
      JamaatLocationService.usable(Position.fromMap(point(accuracy: 10_000))),
      false,
    );
    expect(
      JamaatLocationService.usable(
        Position.fromMap({...point(), 'latitude': 100.0}),
      ),
      false,
    );
    expect(
      JamaatLocationService.usable(
        Position.fromMap(point(age: const Duration(minutes: 11))),
      ),
      false,
    );
  });
  testWidgets('a stalled fused request times out and falls back', (
    tester,
  ) async {
    final stalled = Completer<dynamic>();
    custom = (call) async {
      if (call.method == 'isLocationServiceEnabled') return true;
      if (call.method == 'checkPermission') return 2;
      if (call.method == 'getLastKnownPosition') return null;
      if (call.method == 'getCurrentPosition') return stalled.future;
      return null;
    };
    final result = JamaatLocationService.current();
    await tester.pump();
    await tester.pump(const Duration(seconds: 7));
    expect((await result).latitude, 34.1688);
    expect(methods, contains('native:current'));
    stalled.complete(point());
    debugDefaultTargetPlatformOverride = null;
  });
}

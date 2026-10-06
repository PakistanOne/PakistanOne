import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/health/screens/health_facility_detail_screen.dart';
import 'package:pakistanone/features/health/services/health_service.dart';

void main() {
  const gps = MethodChannel('flutter.baseflow.com/geolocator');
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          gps,
          (call) async =>
              call.method == 'isLocationServiceEnabled' ? false : null,
        );
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(gps, null),
  );
  testWidgets('saved facility map remains usable when user GPS is off', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final facility = HealthFacility.fromJson({
      'facilityId': 'ayub-dental-clinic-abbottabad',
      'name': 'Ayub Dental Clinic',
      'category': 'clinic',
      'city': 'Abbottabad',
      'address': 'Jinnah Road',
      'latitude': 34.14485,
      'longitude': 73.2122367,
      'phones': ['+92 314 5032533'],
    });
    await tester.pumpWidget(
      MaterialApp(home: HealthFacilityDetailScreen(facility: facility)),
    );
    await tester.pump();
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('Map unavailable'), findsNothing);
    expect(find.text('Email'), findsNothing);
    expect(find.text('Email unavailable'), findsNothing);
    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(map.options.initialCenter.latitude, 34.14485);
    expect(map.options.initialCenter.longitude, 73.2122367);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets(
    'missing contact actions are hidden while address map search stays available',
    (tester) async {
      tester.view.physicalSize = const Size(412, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final facility = HealthFacility.fromJson({
        'facilityId': 'abbott-poly-clinic-abbottabad',
        'name': 'Abbott Poly Clinic',
        'category': 'clinic',
        'city': 'Abbottabad',
        'address': 'Jugian Murree Road',
      });
      await tester.pumpWidget(
        MaterialApp(home: HealthFacilityDetailScreen(facility: facility)),
      );
      await tester.pump();
      expect(find.text('Call'), findsNothing);
      expect(find.text('Website'), findsNothing);
      expect(find.text('Phone unavailable'), findsNothing);
      expect(find.text('Email'), findsNothing);
      expect(find.text('Email unavailable'), findsNothing);
      expect(find.byType(FlutterMap), findsNothing);
      expect(find.text('Map unavailable'), findsOneWidget);
      expect(find.text('View in Google Maps'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'opening stale details refreshes contacts and maps before actions',
    (tester) async {
      tester.view.physicalSize = const Size(412, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final stale = HealthFacility.fromJson({
        'facilityId': 'test-hospital',
        'name': 'Test Hospital',
        'category': 'hospital',
        'city': 'Abbottabad',
        'address': 'INOR Road',
      });
      final fresh = HealthFacility.fromJson({
        'facilityId': 'test-hospital',
        'name': 'Test Hospital',
        'category': 'hospital',
        'city': 'Abbottabad',
        'address': 'INOR Road',
        'phones': ['0992-384218'],
        'emails': ['contact@example.org'],
        'latitude': 34.2028733,
        'longitude': 73.23584,
      });
      final links = <Uri>[];
      await tester.pumpWidget(
        MaterialApp(
          home: HealthFacilityDetailScreen(
            facility: stale,
            loadFacility: (id) async {
              expect(id, 'test-hospital');
              return fresh;
            },
            openLink: (uri) async {
              links.add(uri);
              return true;
            },
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Phone unavailable'), findsNothing);
      expect(find.text('Email unavailable'), findsNothing);
      expect(find.byType(FlutterMap), findsOneWidget);
      await tester.tap(
        find
            .ancestor(
              of: find.text('Call'),
              matching: find.byWidgetPredicate(
                (widget) => widget is ButtonStyleButton,
              ),
            )
            .first,
      );
      await tester.pump();
      expect(links.last.toString(), 'tel:0992384218');
      await tester.tap(
        find
            .ancestor(
              of: find.text('Email'),
              matching: find.byWidgetPredicate(
                (widget) => widget is ButtonStyleButton,
              ),
            )
            .first,
      );
      await tester.pump();
      expect(links.last.toString(), 'mailto:contact@example.org');
      await tester.ensureVisible(find.text('View in Google Maps'));
      await tester.tap(find.text('View in Google Maps'));
      await tester.pump();
      expect(links.last.host, 'www.google.com');
      expect(links.last.queryParameters['query'], '34.2028733,73.23584');
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

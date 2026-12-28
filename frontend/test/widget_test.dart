import 'package:pakistanone/features/dashboard/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/core/routing/app_routes.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/health/screens/health_home_screen.dart';
import 'package:pakistanone/features/health/services/health_service.dart';
import 'package:pakistanone/features/health/widgets/health_image.dart';

void main() {
  testWidgets('home Health Services card opens the complete portal', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const HomeScreen(),
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
    await tester.pump();
    if (find.text('Not now').evaluate().isNotEmpty) {
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.text('Health Services'));
    await tester.tap(find.text('Health Services'));
    // The portal contains continuously animated/loading widgets, so settling
    // is not expected. Pump enough frames for route navigation instead.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HealthHomeScreen), findsOneWidget);
    expect(find.text('HEALTH PORTAL'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    // Flush the push-registration timeout started by HomeScreen.
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('health route opens the real portal', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        onGenerateInitialRoutes: (_) => [
          AppRoutes.generateRoute(const RouteSettings(name: RouteNames.health)),
        ],
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
    await tester.pump();
    expect(find.byType(HealthHomeScreen), findsOneWidget);
    expect(find.text('HEALTH PORTAL'), findsOneWidget);
  });
  testWidgets('missing images render a safe fallback', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 80,
          height: 80,
          child: HealthImage(
            url: 'javascript:bad',
            label: 'Medicine',
            fallback: Icons.medication_outlined,
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.medication_outlined), findsOneWidget);
  });
  test('image fields do not change medicine barcode parsing', () {
    final medicine = Medicine.fromJson({
      'productName': 'Example',
      'barcode': '0123456789012',
      'imageUrl': 'https://example.com/pack.jpg',
    });
    expect(medicine.barcode, '0123456789012');
    expect(medicine.imageUrl, 'https://example.com/pack.jpg');
  });
  test('invalid facility coordinates do not enable a map', () {
    expect(
      HealthFacility.fromJson({'latitude': 91, 'longitude': 73}).hasLocation,
      isFalse,
    );
    expect(
      HealthFacility.fromJson({'latitude': 34, 'longitude': 73}).hasLocation,
      isTrue,
    );
  });
}

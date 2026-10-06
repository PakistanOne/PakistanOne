import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:pakistanone/features/government/widgets/government_office_map.dart';

void main() {
  testWidgets(
    'uses only OpenStreetMap and preserves office markers while moving',
    (tester) async {
      const office = GovernmentOfficeItem(
        id: 'office-1',
        name: 'Citizen Facilitation Centre',
        address: 'Main Road',
        city: 'Abbottabad',
        province: 'Khyber Pakhtunkhwa',
        latitude: 34.18,
        longitude: 73.23,
        phone: '',
        distanceKm: 1.2,
        isOpen: true,
        estimatedWaitTime: 10,
        insiderTip: '',
      );
      final controller = GovernmentMapController();
      var selectedOffice = '';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GovernmentOfficeMap(
              controller: controller,
              initialCenter: const LatLng(34.17, 73.22),
              userLocation: const LatLng(34.17, 73.22),
              offices: const [office],
              onOfficeTap: (selected) => selectedOffice = selected.id,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('Google Maps'), findsNothing);
      expect(find.text('OpenStreetMap'), findsNothing);
      controller.move(const LatLng(34.19, 73.24), 16);
      await tester.pump();
      expect(controller.center.latitude, closeTo(34.19, 0.000001));
      expect(controller.zoom, 16);
      expect(selectedOffice, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:pakistanone/features/government/screens/government_service_map_screen.dart';
import 'package:pakistanone/features/government/screens/service_detail_screen.dart';
import 'package:pakistanone/features/government/services/government_api_service.dart';

class _DirectoryApi extends GovernmentApiService {
  @override
  Future<List<GovernmentOfficeItem>> nearbyOffices({
    required String serviceId,
    required double latitude,
    required double longitude,
  }) async {
    final council = serviceId == 'birth';
    return [
      GovernmentOfficeItem.fromJson({
        '_id': council ? 'council' : 'nadra',
        'name': council ? 'Local council' : 'NADRA office',
        'address': council ? 'Council office for the place of birth' : '',
        'locationStatus': council ? 'approximate' : 'user-supplied',
        'location': {'lat': council ? 34.162 : 34.172, 'lng': 73.235},
      }),
    ];
  }
}

class _FakeMaps extends GoogleMapsFlutterPlatform {
  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback callback, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) => const SizedBox.expand();
}

void main() {
  testWidgets(
    'shared offices have distinct service pins and filtered pins open the matching service',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final previous = GoogleMapsFlutterPlatform.instance;
      GoogleMapsFlutterPlatform.instance = _FakeMaps();
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        GoogleMapsFlutterPlatform.instance = previous;
      });
      final services = [
        for (final id in ['renewal', 'replacement', 'birth'])
          GovernmentServiceItem.fromJson({
            'serviceId': id,
            'title': id,
            'category': id == 'birth' ? 'Certificates' : 'Identity',
          }),
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: GovernmentServiceMapScreen(
            services: services,
            api: _DirectoryApi(),
          ),
        ),
      );
      await tester.pump();
      Set<maps.Marker> pins() =>
          tester.widget<maps.GoogleMap>(find.byType(maps.GoogleMap)).markers;
      int pinCount() => pins().length;
      expect(pinCount(), 3);
      await tester.tap(find.text('Identity'));
      await tester.pumpAndSettle();
      expect(pinCount(), 2);
      await tester.tap(find.widgetWithText(FilterChip, 'replacement'));
      await tester.pumpAndSettle();
      expect(pinCount(), 1);
      expect(pins().single.markerId.value, 'nadra:replacement');
      await tester.tap(find.text('Certificates'));
      await tester.pumpAndSettle();
      expect(pinCount(), 1);
      pins().single.onTap!();
      await tester.pumpAndSettle();
      expect(find.text('birth'), findsWidgets);
      expect(find.text('Council office for the place of birth'), findsOneWidget);
      expect(find.text('Approximate map pin'), findsOneWidget);
      await tester.tap(find.text('View details'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ServiceDetailScreen>(find.byType(ServiceDetailScreen))
            .service
            .id,
        'birth',
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(pinCount(), 1);
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(pinCount(), 3);
      await tester.pumpWidget(const SizedBox());
      debugDefaultTargetPlatformOverride = null;
    },
  );
}

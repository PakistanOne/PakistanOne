import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as google;
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart'
    hide LatLng;
import 'package:latlong2/latlong.dart';
import 'package:pakistanone/features/islamic/widgets/switchable_mosque_map.dart';

class FakeMaps extends GoogleMapsFlutterPlatform {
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
  testWidgets('Google-only mosque map preserves markers and satellite option', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final old = GoogleMapsFlutterPlatform.instance;
    GoogleMapsFlutterPlatform.instance = FakeMaps();
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      GoogleMapsFlutterPlatform.instance = old;
    });
    final controller = MosqueMapController();
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SwitchableMosqueMap(
            controller: controller,
            initialCenter: const LatLng(34.17, 73.22),
            userLocation: const LatLng(34.17, 73.22),
            pins: [
              MosqueMapPin(
                id: 'mosque',
                name: 'My mosque',
                point: const LatLng(34.18, 73.23),
                child: const Icon(Icons.mosque),
                onTap: () => selected++,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('OpenStreetMap'), findsNothing);
    expect(find.byType(google.GoogleMap), findsOneWidget);
    final map = tester.widget<google.GoogleMap>(find.byType(google.GoogleMap));
    expect(map.initialCameraPosition.target.latitude, closeTo(34.17, .000001));
    expect(map.myLocationEnabled, true);
    map.markers.single.onTap!();
    expect(selected, 1);

    await tester.tap(find.text('Satellite view'));
    await tester.pump();
    expect(
      tester.widget<google.GoogleMap>(find.byType(google.GoogleMap)).mapType,
      google.MapType.hybrid,
    );
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
    debugDefaultTargetPlatformOverride = null;
  });
}

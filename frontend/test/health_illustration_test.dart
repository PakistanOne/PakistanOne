import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/health/widgets/health_image.dart';

void main() {
  testWidgets('every named hospital illustration loads without cropping', (
    tester,
  ) async {
    for (final entry in hospitalIllustrationAssets.entries) {
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 90,
            height: 90,
            child: HealthImage(
              url: '',
              illustrationAsset: entry.value,
              label: entry.key,
              fallback: Icons.local_hospital,
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        await precacheImage(
          AssetImage(entry.value),
          tester.element(find.byType(HealthImage)),
        );
      });
      await tester.pump();
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, AssetImage(entry.value));
      expect(image.fit, BoxFit.contain);
      expect(
        image.semanticLabel,
        contains('AI-generated hospital illustration'),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a genuine hospital photo has priority over an illustration', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 90,
          height: 90,
          child: HealthImage(
            url: 'https://example.com/hospital.jpg',
            illustrationAsset: hospitalIllustrationAssets.values.first,
            label: 'Hospital',
            fallback: Icons.local_hospital,
          ),
        ),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<NetworkImage>());
    expect(
      (image.image as NetworkImage).url,
      'https://example.com/hospital.jpg',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

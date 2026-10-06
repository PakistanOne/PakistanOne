import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/health/widgets/health_image.dart';
void main() {
  testWidgets('provided clinic assets decode and render as photos', (tester) async {
    for (final name in ['asma_farid', 'habib_ullah', 'hamdan', 'mustafa_ahmad', 'dental_town', 'asia_dental', 'allied_specialist']) {
      final path = 'assets/images/health_clinic_$name.jpg';
      await tester.pumpWidget(MaterialApp(home: SizedBox(width: 100, height: 100, child: HealthImage(url: path, label: name, fallback: Icons.local_hospital))));
      await tester.runAsync(() async { await precacheImage(AssetImage(path), tester.element(find.byType(HealthImage))); });
      await tester.pump();
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, AssetImage(path));
      expect(image.semanticLabel, name);
      expect(tester.takeException(), isNull);
    }
  });
}

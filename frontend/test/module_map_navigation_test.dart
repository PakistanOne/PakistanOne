import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/education/screens/education_home_screen.dart';
import 'package:pakistanone/features/education/screens/education_map_screen.dart';
import 'package:pakistanone/features/health/screens/health_home_screen.dart';
import 'package:pakistanone/features/health/screens/health_map_screen.dart';

void main() {
  final modules = <(String, Widget, Type)>[
    ('Education', const EducationHomeScreen(), EducationMapScreen),
    ('Health', const HealthHomeScreen(), HealthMapScreen),
  ];

  for (final (name, home, map) in modules) {
    testWidgets('$name home opens its map from the Dashboard and Map switch', (
      tester,
    ) async {
      await tester.pumpWidget(MaterialApp(home: home));
      expect(find.text('Dashboard'), findsOneWidget);
      final mapButton = find.text('$name map');
      expect(mapButton, findsOneWidget);
      await tester.ensureVisible(mapButton);
      await tester.tap(mapButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(map), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}

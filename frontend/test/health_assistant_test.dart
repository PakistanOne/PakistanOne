import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/health/screens/health_assistant_screen.dart';

void main() {
  testWidgets(
    'assistant submits question and renders answer with database sources',
    (tester) async {
      String? submitted;
      await tester.pumpWidget(
        MaterialApp(
          home: HealthAssistantScreen(
            askQuestion: (q) async {
              submitted = q;
              return {
                'answer': 'Ayub has listed services.',
                'sources': [
                  {'name': 'Ayub Hospital'},
                ],
                'disclaimer': 'Educational information only.',
              };
            },
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '  Ayub services  ');
      await tester.tap(find.text('Ask assistant'));
      await tester.pumpAndSettle();
      expect(submitted, 'Ayub services');
      expect(find.text('Ayub has listed services.'), findsOneWidget);
      expect(find.text('Ayub Hospital'), findsOneWidget);
      expect(find.text('Educational information only.'), findsOneWidget);
    },
  );
  testWidgets(
    'assistant rejects empty input and can retry after a backend failure',
    (tester) async {
      int calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: HealthAssistantScreen(
            askQuestion: (q) async {
              calls++;
              if (calls == 1) {
                throw Exception(
                  'Assistant usage limit reached. Please try later.',
                );
              }
              return {'answer': 'General information.', 'sources': []};
            },
          ),
        ),
      );
      await tester.tap(find.text('Ask assistant'));
      await tester.pump();
      expect(calls, 0);
      await tester.enterText(find.byType(TextField), 'What is hydration?');
      await tester.tap(find.text('Ask assistant'));
      await tester.pumpAndSettle();
      expect(
        find.text('Assistant usage limit reached. Please try later.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Ask assistant'));
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.text('General information.'), findsOneWidget);
      expect(
        find.text('Assistant usage limit reached. Please try later.'),
        findsNothing,
      );
    },
  );
}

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
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      expect(submitted, 'Ayub services');
      expect(find.textContaining('Ayub has listed services.'), findsOneWidget);
      expect(find.textContaining('Ayub Hospital'), findsOneWidget);
      expect(
        find.textContaining('Educational information only.'),
        findsOneWidget,
      );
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
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();
      expect(calls, 0);
      await tester.enterText(find.byType(TextField), 'What is hydration?');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Assistant usage limit reached. Please try later.'),
        findsOneWidget,
      );
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.textContaining('General information.'), findsOneWidget);
      expect(
        find.textContaining('Assistant usage limit reached. Please try later.'),
        findsOneWidget,
      );
    },
  );
}

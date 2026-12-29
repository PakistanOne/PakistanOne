import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pakistanone/features/alerts/models/community_alert.dart';
import 'package:pakistanone/features/alerts/screens/alert_details_screen.dart';
import 'package:pakistanone/features/alerts/screens/alerts_preferences_screen.dart';

void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (_) async => 'fixture-token',
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('pakistanone/alerts_firebase'),
          (_) async => null,
        );
  });

  testWidgets('a saved alert review refreshes the confirmed state', (
    tester,
  ) async {
    const id = '0123456789abcdef01234567';
    String? vote;
    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          const MaterialApp(
            home: AlertDetailsScreen(
              arguments: AlertDetailsArguments(id, review: true),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Confirm'));
        await tester.pumpAndSettle();

        expect(vote, 'confirmed');
        expect(find.text('Your review: Confirmed'), findsOneWidget);
        expect(find.text('Your review was saved.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
      () => MockClient((request) async {
        if (request.url.path.endsWith('/comments')) return _data([]);
        if (request.method == 'PUT') {
          expect(request.url.path, endsWith('/verification'));
          vote =
              (jsonDecode(request.body) as Map<String, dynamic>)['vote']
                  as String;
          return _data({'myVote': vote});
        }
        return _data({
          'id': id,
          'title': 'Test accident',
          'description': 'Review fixture',
          'category': 'accident',
          'status': 'published',
          'canReview': true,
          'myVote': vote,
          'verification': {'confirmed': vote == 'confirmed' ? 1 : 0},
        });
      }),
    );
  });

  testWidgets(
    'saved notification settings update the switch in both directions',
    (tester) async {
      var enabled = false;
      await http.runWithClient(
        () async {
          await tester.pumpWidget(
            const MaterialApp(home: AlertsPreferencesScreen()),
          );
          await tester.pumpAndSettle();
          final tile = find.widgetWithText(
            SwitchListTile,
            'Push notifications',
          );

          for (final value in [true, false]) {
            await tester.tap(tile);
            await tester.pumpAndSettle();
            expect(enabled, value);
            expect(tester.widget<SwitchListTile>(tile).value, value);
            expect(
              find.text('Alerts are temporarily unavailable. Try again.'),
              findsNothing,
            );
          }
          expect(tester.takeException(), isNull);
        },
        () => MockClient((request) async {
          if (request.method == 'PATCH') {
            enabled =
                (jsonDecode(request.body)
                        as Map<String, dynamic>)['pushEnabled']
                    as bool;
          }
          return _data({
            'pushEnabled': enabled,
            'locationEnabled': false,
            'places': [],
          });
        }),
      );
    },
  );
}

http.Response _data(Object data) =>
    http.Response(jsonEncode({'data': data}), 200);

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/alerts/screens/emergency_contacts_screen.dart';
import 'package:pakistanone/features/alerts/screens/emergency_sos_screen.dart';
import 'package:pakistanone/features/alerts/services/safety_api.dart';

class _SafetyApiFixture extends SafetyApi {
  _SafetyApiFixture({this.contacts = const [], this.statusUnavailable = false});

  List<SafetyData> contacts;
  bool statusUnavailable;
  int writes = 0;

  @override
  Future<SafetyData> data(String path) async {
    expect(path, '/safety-network');
    return {'contacts': contacts, 'revision': 1};
  }

  @override
  Future<SafetyData> get(
    String path, [
    Map<String, String> query = const {},
  ]) async {
    expect(path, '/sos/history');
    if (statusUnavailable) throw StateError('Status unavailable');
    return {'data': []};
  }

  @override
  Future<SafetyData> write(
    String path,
    String method,
    SafetyData body, {
    String? key,
  }) async {
    writes++;
    expect(path, '/safety-network');
    expect(method, 'PUT');
    expect(body['revision'], 1);
    contacts = safetyRows(body['contacts']);
    return {'contacts': contacts, 'revision': 2};
  }
}

void main() {
  const picker = MethodChannel('pakistanone/phone_contacts');
  const twoContacts = <SafetyData>[
    {'id': 'one', 'name': 'First fixture', 'phone': '+923001234567'},
    {'id': 'two', 'name': 'Second fixture', 'phone': '+923001234568'},
  ];

  testWidgets(
    'Android picks a saved contact and adds it without a manual form',
    (tester) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(picker, (call) async {
        expect(call.method, 'pick');
        return {'name': 'Picker fixture', 'phone': '0300 123 4567'};
      });
      addTearDown(() => messenger.setMockMethodCallHandler(picker, null));
      final api = _SafetyApiFixture();
      await tester.pumpWidget(
        MaterialApp(home: EmergencyContactsScreen(api: api)),
      );
      await tester.pumpAndSettle();

      final add = find.text('Choose from phone contacts');
      await tester.scrollUntilVisible(add, 150);
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(api.writes, 1);
      expect(api.contacts.single, {
        'name': 'Picker fixture',
        'phone': '+923001234567',
      });
      expect(find.byType(AlertDialog), findsNothing);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  testWidgets('SOS with one contact explains why holding cannot start it', (
    tester,
  ) async {
    final api = _SafetyApiFixture(contacts: twoContacts.take(1).toList());
    await tester.pumpWidget(
      MaterialApp(
        home: EmergencySosScreen(api: api),
        routes: {
          RouteNames.emergencyContacts: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                api.contacts = twoContacts;
                Navigator.pop(context);
              },
              child: const Text('Return with two contacts'),
            ),
          ),
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Add at least two trusted contacts to start SOS.'),
      findsOneWidget,
    );
    expect(find.text('Add trusted contacts'), findsOneWidget);
    await tester.longPress(find.text('SOS'));
    await tester.pump();
    expect(find.text('Sending SOS in 3 seconds'), findsNothing);
    expect(api.writes, 0);
    await tester.tap(find.text('Add trusted contacts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Return with two contacts'));
    await tester.pumpAndSettle();
    final button = find.widgetWithText(CircleAvatar, 'SOS').first;
    expect(
      tester.widget<CircleAvatar>(button).backgroundColor,
      const Color(0xFFBE2028),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'SOS waits for status verification, then holds and cancels with no write',
    (tester) async {
      final api = _SafetyApiFixture(
        contacts: twoContacts,
        statusUnavailable: true,
      );
      await tester.pumpWidget(MaterialApp(home: EmergencySosScreen(api: api)));
      await tester.pumpAndSettle();
      expect(find.text('Could not verify SOS status.'), findsOneWidget);
      api.statusUnavailable = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      final button = find.widgetWithText(CircleAvatar, 'SOS').first;
      expect(
        tester.widget<CircleAvatar>(button).backgroundColor,
        const Color(0xFFBE2028),
      );

      await tester.longPress(find.text('SOS'));
      await tester.pump();
      expect(find.text('Sending SOS in 3 seconds'), findsOneWidget);
      await tester.ensureVisible(find.text('Cancel'));
      await tester.tap(find.text('Cancel'));
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('Sending SOS in 3 seconds'), findsNothing);
      expect(api.writes, 0);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

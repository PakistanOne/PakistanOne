import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/bills/finance_api.dart';
import 'package:pakistanone/features/bills/finance_hub_screen.dart';

class _FakeFinanceApi extends FinanceApi {
  @override
  Future<Map<String, dynamic>> load() async => {
    'bills': <Map<String, dynamic>>[],
    'entries': <Map<String, dynamic>>[],
    'budgets': <Map<String, dynamic>>[],
    'goals': <Map<String, dynamic>>[],
    'summary': {
      'income': 0,
      'expenses': 0,
      'balance': 0,
      'byCategory': <String, dynamic>{},
    },
  };
}

void main() {
  testWidgets('finance hub opens without an asynchronous setState callback', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: FinanceHubScreen(api: _FakeFinanceApi())),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Bills and reminders'), findsOneWidget);
  });

  testWidgets('editing a bill field and cancelling closes the dialog safely', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FinanceHubScreen(
          api: _FakeFinanceApi(),
          initialProvider: 'Electricity',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Track a bill'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '2500');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Track a bill'), findsNothing);
  });
}


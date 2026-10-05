import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pakistanone/features/islamic/screens/azkar_screen.dart';
import 'package:pakistanone/features/islamic/screens/qibla_screen.dart';
import 'package:pakistanone/features/islamic/screens/tasbeeh_screen.dart';
import 'package:pakistanone/features/islamic/services/tasbeeh_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('preset stops at 33; minus, reset and history work', () {
    final s = TasbeehState()..select('akbar');
    for (var i = 0; i < 33; i++) { expect(s.increment(), isTrue); }
    expect(s.complete, isTrue); expect(s.increment(), isFalse); expect(s.count, 33);
    expect(s.records.length, 1); expect(s.records.first['complete'], true);
    s.decrement(); expect(s.count, 32); expect(s.complete, isFalse);
    s.increment(); s.reset(); expect(s.count, 0); expect(s.records.first['count'], 33);
    s.increment(); expect(s.records.length, 2); expect(s.decrement(), true); expect(s.decrement(), false);
  });
  test('custom preset, active count and history survive serialization', () {
    final s = TasbeehState(); s.custom.add(const TasbeehPreset('custom', 'My dhikr', '', 2)); s.select('custom'); s.increment();
    final loaded = TasbeehState.fromJson(Map<String, dynamic>.from(jsonDecode(jsonEncode(s.toJson())) as Map));
    expect(loaded.preset.target, 2); expect(loaded.count, 1); loaded.increment(); expect(loaded.complete, true); expect(loaded.increment(), false); expect(loaded.records.length, 1);
    loaded.select('free'); for (var i = 0; i < 101; i++) { loaded.increment(); } expect(loaded.complete, false); expect(loaded.count, 101);
  });
  test('compass uses shortest turn across north and respects true bearing', () {
    expect(qiblaTurn(1, 359), 2); expect(qiblaTurn(359, 1), -2);
    expect(qiblaTurn(255.31, 255.31), closeTo(0, .001)); expect(qiblaTurn(255.31, 0), closeTo(-104.69, .001));
  });
  testWidgets('Azkar displays backend Arabic, meaning, repeats and category search', (tester) async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/islamic/azkar');
      return http.Response(jsonEncode({'success': true, 'data': [{'category': 'after-prayer', 'order': 1, 'title': 'After prayer', 'arabic': 'أَسْتَغْفِرُ اللَّهَ', 'transliteration': 'Astaghfirullah', 'translationEnglish': 'I ask Allah for forgiveness.', 'reference': 'Sahih Muslim 591', 'repeatCount': 3}]}), 200, headers: {'content-type': 'application/json; charset=utf-8'});
    });
    await tester.pumpWidget(MaterialApp(home: AzkarScreen(client: client))); await tester.pumpAndSettle();
    expect(find.text('Repeat 3×'), findsOneWidget); expect(find.text('أَسْتَغْفِرُ اللَّهَ'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'forgiveness'); await tester.pump(); expect(find.text('After prayer'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'unmatched'); await tester.pump(); expect(find.text('No duas found.'), findsOneWidget); expect(tester.takeException(), isNull);
  });
  testWidgets('counter visibly completes at target and restores saved session', (tester) async {
    tester.view.physicalSize = const Size(430, 1100); tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize); addTearDown(tester.view.resetDevicePixelRatio);
    final values = <String, String>{};
    const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      final args = call.arguments as Map; final key = args['key'] as String;
      if (call.method == 'read') return values[key];
      if (call.method == 'write') { values[key] = args['value'] as String; return null; }
      return null;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(const MaterialApp(home: TasbeehScreen())); await tester.pumpAndSettle();
    for (var i = 0; i < 33; i++) { await tester.tap(find.text('$i')); await tester.pumpAndSettle(); }
    expect(find.text('Complete ✓'), findsOneWidget); await tester.tap(find.text('33')); await tester.pumpAndSettle(); expect(find.text('33'), findsOneWidget);
    await tester.ensureVisible(find.text('Reset')); await tester.tap(find.text('Reset')); await tester.pumpAndSettle(); expect(find.text('0'), findsOneWidget); expect(find.text('33/33 ✓'), findsOneWidget);
    await tester.pumpWidget(const SizedBox()); await tester.pumpWidget(const MaterialApp(home: TasbeehScreen())); await tester.pumpAndSettle(); expect(find.text('0'), findsOneWidget); expect(find.text('33/33 ✓'), findsOneWidget); expect(tester.takeException(), isNull);
  });
}

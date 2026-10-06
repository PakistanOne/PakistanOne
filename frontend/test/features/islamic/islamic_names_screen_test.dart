import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pakistanone/features/islamic/screens/islamic_names_screen.dart';

void main() {
  testWidgets('Allah names map bilingual fields and search meanings', (tester) async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/islamic/asma-ul-husna');
      return http.Response(jsonEncode({'success': true, 'data': [
        {'number': 1, 'arabic': 'الرَّحْمَٰنُ', 'transliteration': 'Ar-Rahman', 'meaningEnglish': 'The Entirely Merciful', 'meaningUrdu': 'نہایت رحم فرمانے والا'},
        {'number': 2, 'arabic': 'الرَّحِيمُ', 'transliteration': 'Ar-Rahim', 'meaningEnglish': 'The Especially Merciful'}
      ]}), 200, headers: {'content-type': 'application/json; charset=utf-8'});
    });
    await tester.pumpWidget(MaterialApp(home: IslamicNamesScreen(client: client)));
    await tester.pumpAndSettle();
    expect(find.text('Asma ul Husna'), findsOneWidget);
    expect(find.text('نہایت رحم فرمانے والا'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Entirely');
    await tester.pump();
    expect(find.text('Ar-Rahman'), findsOneWidget);
    expect(find.text('Ar-Rahim'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Prophet names use backend fields and retain reference', (tester) async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/islamic/prophet-names');
      return http.Response(jsonEncode({'success': true, 'data': [{'order': 1, 'name': 'Muhammad', 'arabic': 'مُحَمَّدٌ ﷺ', 'meaning': 'The Most Praised One', 'meaningUrdu': 'جن کی سب سے زیادہ تعریف کی گئی ہے', 'reference': 'Quran 33:40'}]}), 200, headers: {'content-type': 'application/json; charset=utf-8'});
    });
    await tester.pumpWidget(MaterialApp(home: IslamicNamesScreen(prophet: true, client: client)));
    await tester.pumpAndSettle();
    expect(find.text('Muhammad'), findsOneWidget);
    expect(find.text('The Most Praised One'), findsOneWidget);
    expect(find.text('Quran 33:40'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('failed request can be retried successfully', (tester) async {
    var calls = 0;
    final client = MockClient((_) async => ++calls == 1 ? http.Response('unavailable', 503) : http.Response(jsonEncode({'success': true, 'data': [{'number': 1, 'transliteration': 'Ar-Rahman'}]}), 200));
    await tester.pumpWidget(MaterialApp(home: IslamicNamesScreen(client: client)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Ar-Rahman'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

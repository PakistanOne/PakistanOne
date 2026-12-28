import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:pakistanone/core/localization/app_localizations.dart';
import 'package:pakistanone/shared/widgets/app_text.dart';

void main() {
  test('high-risk service actions use reviewed Urdu wording', () {
    const urdu = AppLocalizations(Locale('ur'));
    expect(urdu.translate('Apply'), 'درخواست دیں');
    expect(urdu.translate('Save bill'), 'بل محفوظ کریں');
    expect(urdu.translate('Register Mosque'), 'مسجد رجسٹر کریں');
  });

  testWidgets('Urdu locale renders translated text right-to-left', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ur'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(body: AppText('Government services')),
      ),
    );

    expect(find.text('سرکاری خدمات'), findsOneWidget);
    final directionality = tester.widget<Directionality>(
      find.byType(Directionality).last,
    );
    expect(directionality.textDirection, TextDirection.rtl);
  });

  testWidgets('English remains unchanged', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(body: AppText('Government services')),
      ),
    );
    expect(find.text('Government services'), findsOneWidget);
  });
}

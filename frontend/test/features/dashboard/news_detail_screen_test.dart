import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/core/theme/app_theme.dart';
import 'package:pakistanone/features/dashboard/screens/news_screen.dart';
import 'package:pakistanone/features/dashboard/services/nearby_news.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('news detail is readable in ${brightness.name} mode', (
      tester,
    ) async {
      const item = PakistanNewsItem(
        category: NewsCategory.local,
        headline: 'Road work announced in Abbottabad',
        summary: 'Crews will repair two bridges.',
        time: '1 h ago',
        source: 'Example News',
        place: 'Abbottabad',
        articleUrl: 'https://example.com/story',
      );
      final theme = brightness == Brightness.light
          ? AppTheme.lightTheme
          : AppTheme.darkTheme;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NewsDetailScreen(item: item),
                  ),
                ),
                child: const Text('Open article'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open article'));
      await tester.pumpAndSettle();

      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.foregroundColor, theme.colorScheme.onSurface);
      expect(appBar.systemOverlayStyle?.statusBarBrightness, brightness);
      expect(
        appBar.systemOverlayStyle?.statusBarIconBrightness,
        brightness == Brightness.light ? Brightness.dark : Brightness.light,
      );
      expect(find.text(item.headline), findsOneWidget);
      expect(find.text('Story preview'), findsOneWidget);
      expect(find.text(item.summary), findsOneWidget);
      expect(find.text('Read at source'), findsOneWidget);
      expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
      expect(find.byType(Image), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Open article'), findsOneWidget);
    });
  }

  testWidgets('compact news rows use distinct category markers', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              NewsListCard(
                item: PakistanNewsItem(
                  category: NewsCategory.local,
                  headline: 'Abbottabad update',
                  summary: '',
                  time: '1 h ago',
                ),
              ),
              NewsListCard(
                item: PakistanNewsItem(
                  category: NewsCategory.education,
                  headline: 'School admissions open',
                  summary: '',
                  time: '1 h ago',
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
    expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    for (final row in find.byType(NewsListCard).evaluate()) {
      expect(row.size!.height, lessThan(90));
    }
  });
}

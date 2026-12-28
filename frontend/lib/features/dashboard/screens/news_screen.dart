import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pakistanone/features/dashboard/services/nearby_news.dart';
import 'package:url_launcher/url_launcher.dart';

AppBar _newsAppBar(
  BuildContext context,
  String title, {
  List<Widget>? actions,
}) {
  final theme = Theme.of(context);
  return AppBar(
    title: AppText(title),
    centerTitle: true,
    actions: actions,
    backgroundColor: theme.colorScheme.surface,
    foregroundColor: theme.colorScheme.onSurface,
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: theme.brightness,
      statusBarIconBrightness: theme.brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
    ),
  );
}

class NewsListScreen extends StatelessWidget {
  const NewsListScreen({super.key, required this.news});

  final NearbyNews news;

  Future<void> _editFilters(BuildContext context) async {
    final selected = Set<NewsCategory>.of(news.categories);
    final apply = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText(
                  'News preferences',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(child: AppText('Categories')),
                    TextButton(
                      onPressed: () => setSheetState(() {
                        if (selected.length == NewsCategory.values.length) {
                          selected.clear();
                        } else {
                          selected.addAll(NewsCategory.values);
                        }
                      }),
                      child: AppText(
                        selected.length == NewsCategory.values.length
                            ? 'Clear all'
                            : 'Select all',
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final category in NewsCategory.values)
                      FilterChip(
                        label: AppText(category.label),
                        selected: selected.contains(category),
                        onSelected: (enabled) => setSheetState(() {
                          if (enabled) {
                            selected.add(category);
                          } else {
                            selected.remove(category);
                          }
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(sheetContext, true),
                    child: const AppText('Apply'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (apply == true && context.mounted) {
      await _save(context, () => news.saveFilters(selected));
    }
  }

  Future<void> _save(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on Exception {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: AppText('Preferences could not be saved for next time.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.surface,
    appBar: _newsAppBar(
      context,
      'PakistanOne updates',
      actions: [
        ListenableBuilder(
          listenable: news,
          builder: (context, _) => IconButton(
            tooltip: 'News preferences',
            icon: const Icon(Icons.tune),
            onPressed: news.ready ? () => _editFilters(context) : null,
          ),
        ),
      ],
    ),
    body: ListenableBuilder(
      listenable: news,
      builder: (context, _) => RefreshIndicator(
        onRefresh: news.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: PopupMenuButton<NewsArea>(
                tooltip: 'Choose city',
                enabled: news.ready,
                initialValue: news.area,
                onSelected: (area) =>
                    _save(context, () => news.selectArea(area)),
                itemBuilder: (context) => [
                  for (final area in NewsArea.values)
                    PopupMenuItem(value: area, child: AppText(area.label)),
                ],
                child: Chip(
                  avatar: const Icon(Icons.location_on_outlined, size: 18),
                  label: AppText(news.area.label),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (news.loading || !news.ready) const LinearProgressIndicator(),
            if (news.failure case final failure? when !news.loading)
              Row(
                children: [
                  Expanded(child: AppText(failure)),
                  TextButton(
                    onPressed: news.refresh,
                    child: const AppText('Retry'),
                  ),
                ],
              )
            else if (news.ready &&
                !news.loading &&
                news.visibleArticles.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: AppText(
                  news.categories.isEmpty
                      ? 'Select categories to see stories.'
                      : 'No recent local stories match your selected filters.',
                ),
              ),
            for (final item in news.visibleArticles)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: NewsListCard(item: item),
              ),
            if (news.ready) ...[
              for (final item in news.updates)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: NewsListCard(item: item),
                ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _NewsCategoryMarker extends StatelessWidget {
  const _NewsCategoryMarker({required this.item, this.large = false});

  final PakistanNewsItem item;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final icon = switch (item.markerCategory ?? item.category) {
      NewsCategory.local => Icons.location_on_outlined,
      NewsCategory.traffic => Icons.directions_bus_outlined,
      NewsCategory.weather => Icons.cloud_outlined,
      NewsCategory.safety => Icons.shield_outlined,
      NewsCategory.publicServices => Icons.account_balance_outlined,
      NewsCategory.education => Icons.menu_book_outlined,
      NewsCategory.health => Icons.local_hospital_outlined,
      NewsCategory.utilities => Icons.bolt_outlined,
      NewsCategory.app => Icons.campaign_outlined,
    };
    return Container(
      width: large ? 64 : 34,
      height: large ? 64 : 34,
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          colors.primary.withValues(alpha: .16),
          colors.surface,
        ),
        borderRadius: BorderRadius.circular(large ? 18 : 9),
      ),
      child: Icon(
        icon,
        size: large ? 30 : 19,
        color: colors.brightness == Brightness.dark
            ? const Color(0xFFA3E8CC)
            : colors.primary,
      ),
    );
  }
}

class NewsDetailScreen extends StatefulWidget {
  final PakistanNewsItem item;
  const NewsDetailScreen({super.key, required this.item});

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  PakistanNewsItem get item => widget.item;
  late final _publisherPreview = NearbyNews.loadPreview(item.articleUrl);

  Widget _preview(
    BuildContext context,
    String summary, {
    bool headlineOnly = false,
  }) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (item.articleUrl.isNotEmpty) ...[
          AppText(
            headlineOnly ? 'From the headline' : 'Story preview',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
        ],
        AppText(summary, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );

  String get _headlinePreview {
    final source = item.source.isEmpty ? 'The publisher' : item.source;
    final location = item.place.isEmpty ? '' : ' for ${item.place}';
    return '$source ran the headline “${item.headline}”. '
        'This story is listed under ${item.category.label.toLowerCase()}$location. '
        'Open the publisher’s report for the full details.';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.surface,
    appBar: _newsAppBar(context, 'Update'),
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _NewsCategoryMarker(item: item),
              const SizedBox(width: 10),
              Expanded(child: AppText(item.label)),
            ],
          ),
          const SizedBox(height: 9),
          AppText(
            item.headline,
            style: TextStyle(
              fontSize: 27,
              height: 1.15,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          AppText(
            [
              item.source,
              item.caption,
            ].where((part) => part.isNotEmpty).join(' · '),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (item.distanceKm != null && item.place.isNotEmpty)
            AppText(item.place, style: Theme.of(context).textTheme.bodySmall),
          if (item.articleUrl.isNotEmpty)
            FutureBuilder<String>(
              future: _publisherPreview,
              builder: (context, snapshot) {
                final latest = snapshot.data ?? '';
                final summary = latest.isEmpty ? item.summary.trim() : latest;
                return summary.isEmpty
                    ? _preview(context, _headlinePreview, headlineOnly: true)
                    : _preview(context, summary);
              },
            )
          else if (item.summary.trim().isNotEmpty)
            _preview(context, item.summary.trim()),
          if (item.articleUrl.isNotEmpty) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () async {
                final opened = await launchUrl(
                  Uri.parse(item.articleUrl),
                  mode: LaunchMode.externalApplication,
                );
                if (!opened && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: AppText('Could not open the article.'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.open_in_new),
              label: const AppText('Read at source'),
            ),
          ],
        ],
      ),
    ),
  );
}

class NewsListCard extends StatelessWidget {
  final PakistanNewsItem item;
  final bool _carousel;

  const NewsListCard({super.key, required this.item}) : _carousel = false;
  const NewsListCard.carousel({super.key, required this.item})
    : _carousel = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(_carousel ? 20 : 12);
    final tint = colors.brightness == Brightness.dark ? .09 : .045;
    return Material(
      color: Color.alphaBlend(
        colors.primary.withValues(alpha: _carousel ? tint + .04 : tint),
        colors.surface,
      ),
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: radius,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => NewsDetailScreen(item: item)),
        ),
        child: Padding(
          padding: _carousel
              ? const EdgeInsets.all(16)
              : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              _NewsCategoryMarker(item: item, large: _carousel),
              SizedBox(width: _carousel ? 14 : 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall,
                    ),
                    if (_carousel) const SizedBox(height: 4),
                    AppText(
                      item.headline,
                      maxLines: _carousel ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: _carousel ? 15 : 14,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    if (item.caption.isNotEmpty) ...[
                      if (_carousel) const SizedBox(height: 5),
                      AppText(
                        item.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                _carousel
                    ? Icons.arrow_forward_rounded
                    : Icons.chevron_right_rounded,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class PakistanNewsItem {
  final String category, headline, summary, time, image;
  const PakistanNewsItem({
    required this.category,
    required this.headline,
    required this.summary,
    required this.time,
    required this.image,
  });
}

const pakistanNewsItems = <PakistanNewsItem>[
  PakistanNewsItem(
    category: 'PUBLIC SERVICES',
    headline: 'Digital public services become easier to access',
    summary:
        'Explore identity, passport, licence and citizen services from one organized place inside PakistanOne.',
    time: 'Featured update',
    image: 'assets/images/dashboard/pakistan_civic.png',
  ),
  PakistanNewsItem(
    category: 'EDUCATION',
    headline: 'Students can explore institutes and compare options',
    summary:
        'Search universities, colleges and schools, or use the guided university matching experience.',
    time: 'PakistanOne guide',
    image: 'assets/images/dashboard/education_campus.png',
  ),
  PakistanNewsItem(
    category: 'UTILITY BILLS',
    headline: 'Keep everyday bill payments organized',
    summary:
        'Find electricity, gas, water, internet and mobile bill services through the new Bills hub.',
    time: 'Service update',
    image: 'assets/images/dashboard/citizen_services.png',
  ),
];

class NewsListScreen extends StatelessWidget {
  const NewsListScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.surface,
    appBar: AppBar(
      title: const Text('News & updates'),
      centerTitle: true,
      backgroundColor: Colors.transparent,
    ),
    body: ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      itemCount: pakistanNewsItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) =>
          _NewsListCard(item: pakistanNewsItems[index]),
    ),
  );
}

class NewsDetailScreen extends StatelessWidget {
  final PakistanNewsItem item;
  const NewsDetailScreen({super.key, required this.item});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.surface,
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      title: const Text('Update'),
      centerTitle: true,
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.asset(
              item.image,
              width: double.infinity,
              height: 210,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            item.category,
            style: const TextStyle(
              color: Color(0xFF087A57),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            item.headline,
            style: TextStyle(
              fontSize: 27,
              height: 1.15,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.time,
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF9FB0A8)
                  : const Color(0xFF7A8580),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            item.summary,
            style: TextStyle(
              fontSize: 15,
              height: 1.65,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: .82),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'PakistanOne brings useful national services and important platform updates together so users can discover what they need quickly. A verified live editorial news feed can be connected here later.',
            style: TextStyle(
              fontSize: 14,
              height: 1.65,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: .72),
            ),
          ),
        ],
      ),
    ),
  );
}

class _NewsListCard extends StatelessWidget {
  final PakistanNewsItem item;
  const _NewsListCard({required this.item});
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF172E26)
        : Colors.white,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => NewsDetailScreen(item: item)),
      ),
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF355047)
                : const Color(0xFFE2E9E5),
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Image.asset(
                item.image,
                width: 92,
                height: 88,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.category,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: Color(0xFF087A57),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.headline,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.time,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF84908A),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA59F)),
          ],
        ),
      ),
    ),
  );
}

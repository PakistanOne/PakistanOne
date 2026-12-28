import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:pakistanone/features/government/screens/service_detail_screen.dart';
import 'package:pakistanone/features/government/services/government_api_service.dart';
import 'package:pakistanone/features/government/widgets/government_widgets.dart';
import 'package:pakistanone/shared/widgets/empty_state.dart';
import 'package:pakistanone/shared/widgets/loading_indicator.dart';
import 'package:pakistanone/features/dashboard/models/service_shortcut.dart';
import 'package:pakistanone/features/dashboard/services/personalization_service.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class CategoryBrowseScreen extends StatefulWidget {
  final String? category;
  final String? title;
  final String initialSearch;

  const CategoryBrowseScreen({
    super.key,
    this.category,
    this.title,
    this.initialSearch = '',
  }) : assert(category != null || title != null);

  @override
  State<CategoryBrowseScreen> createState() => _CategoryBrowseScreenState();
}

class _CategoryBrowseScreenState extends State<CategoryBrowseScreen> {
  final _searchController = TextEditingController();
  late Future<List<GovernmentServiceItem>> _future;
  List<GovernmentServiceItem> _services = const [];

  String get _title => widget.title ?? widget.category!;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialSearch;
    _future = _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<GovernmentServiceItem>> _load() async {
    final services = await GovernmentApiService().listServices(
      category: widget.category,
      search: widget.category == null && widget.initialSearch.isNotEmpty
          ? widget.initialSearch
          : null,
    );
    _services = services;
    return services;
  }

  List<GovernmentServiceItem> get _visibleServices {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _services;
    return _services.where((service) {
      return service.title.toLowerCase().contains(query) ||
          service.shortDescription.toLowerCase().contains(query) ||
          service.department.toLowerCase().contains(query) ||
          service.category.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  Future<void> _openService(GovernmentServiceItem service) async {
    try {
      await PersonalizationService.instance.addToQuickAccess(
        ServiceShortcut(
          key: 'government-service:${service.id}',
          module: 'Government',
          title: service.title,
          subtitle: service.department.isEmpty
              ? service.category
              : service.department,
          kind: 'governmentService',
          targetId: service.id,
          iconKey: service.category.toLowerCase().contains('certificate')
              ? 'certificate'
              : 'government',
        ),
      );
    } catch (_) {}
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ServiceDetailScreen(service: service)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      surfaceTintColor: AppColors.primary,
      elevation: 0,
      title: AppText(
        _title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      actions: [
        IconButton(
          onPressed: _refresh,
          tooltip: 'Refresh'.tr(context),
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    ),
    body: FutureBuilder<List<GovernmentServiceItem>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingIndicator();
        }
        if (snapshot.hasError) {
          return EmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load services',
            subtitle: snapshot.error.toString().replaceFirst('Exception: ', ''),
          );
        }
        final visible = _visibleServices;
        return RefreshIndicator(
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _categoryHeader()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: _searchField(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                  child: AppText(
                    '${visible.length} ${visible.length == 1 ? 'service' : 'services'} found',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              if (visible.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching services',
                    subtitle:
                        'Try another service, document or department name.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                  sliver: SliverList.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 11),
                    itemBuilder: (context, index) => _ServiceResultCard(
                      service: visible[index],
                      position: index + 1,
                      onTap: () => _openService(visible[index]),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );

  Widget _categoryHeader() => Container(
    margin: const EdgeInsets.fromLTRB(16, 13, 16, 0),
    height: 142,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF004D32), AppColors.primary, Color(0xFF17855F)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
      borderRadius: BorderRadius.circular(22),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: .09),
          blurRadius: 15,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Stack(
      children: [
        Positioned(
          top: 12,
          right: 14,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              governmentIconFor(widget.category ?? _title),
              color: Colors.white,
            ),
          ),
        ),
        Positioned(
          left: 17,
          right: 17,
          bottom: 17,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppText(
                'GOVERNMENT SERVICES',
                style: TextStyle(
                  color: Color(0xFFCDEEDC),
                  fontSize: 9,
                  letterSpacing: .8,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              AppText(
                'Explore $_title',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const AppText(
                'Compare requirements, processing details and official channels.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Color(0xFFF0FFF6), fontSize: 10.5),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _searchField() => TextField(
    controller: _searchController,
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(
      hintText: 'Search by service or department'.tr(context),
      hintStyle: const TextStyle(fontSize: 12.5),
      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
      suffixIcon: _searchController.text.isEmpty
          ? null
          : IconButton(
              onPressed: () {
                _searchController.clear();
                setState(() {});
              },
              icon: const Icon(Icons.close_rounded),
            ),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: BorderSide(color: governmentBorder(context)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: BorderSide(color: governmentBorder(context)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
    ),
  );
}

class _ServiceResultCard extends StatelessWidget {
  final GovernmentServiceItem service;
  final int position;
  final VoidCallback onTap;

  const _ServiceResultCard({
    required this.service,
    required this.position,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: governmentBorder(context)),
          boxShadow: Theme.of(context).brightness == Brightness.dark
              ? const []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .04),
                    blurRadius: 13,
                    offset: const Offset(0, 5),
                  ),
                ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 82,
              height: 82,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        governmentServiceImageFor(service.id),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: governmentTint(context),
                          child: Icon(
                            governmentIconFor(
                              '${service.category} ${service.title}',
                            ),
                            size: 34,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 6,
                    top: 6,
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.primary,
                      child: AppText(
                        '$position',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    service.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  AppText(
                    service.shortDescription,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.8,
                      height: 1.35,
                      color: governmentMutedText(context),
                    ),
                  ),
                  const SizedBox(height: 7),
                  AppText(
                    service.department,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 9.8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: governmentMutedText(context),
            ),
          ],
        ),
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:pakistanone/features/government/services/government_api_service.dart';
import 'package:pakistanone/features/government/widgets/government_widgets.dart';
import 'package:pakistanone/shared/widgets/empty_state.dart';
import 'package:pakistanone/shared/widgets/loading_indicator.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class ApplicationTrackingScreen extends StatefulWidget {
  final GovernmentApplicationItem? initialApplication;
  const ApplicationTrackingScreen({super.key, this.initialApplication});
  @override
  State<ApplicationTrackingScreen> createState() =>
      _ApplicationTrackingScreenState();
}

class _ApplicationTrackingScreenState extends State<ApplicationTrackingScreen> {
  List<GovernmentApplicationItem> _applications = const [];
  GovernmentApplicationItem? _selected;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialApplication;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final applications = await GovernmentApiService().getApplications();
      if (!mounted) return;
      setState(() {
        _applications = applications;
        _selected =
            widget.initialApplication ??
            (applications.isEmpty ? null : applications.first);
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const AppText('Application Tracking')),
    body: _loading
        ? const LoadingIndicator()
        : _error != null
        ? EmptyState(
            icon: Icons.lock_outline_rounded,
            title: 'Tracking unavailable',
            subtitle: _error!,
          )
        : _applications.isEmpty && _selected == null
        ? const EmptyState(
            icon: Icons.inbox_outlined,
            title: 'No applications yet',
            subtitle:
                'Start a transactional government service to see its progress here.',
          )
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
              children: [
                if (_applications.length > 1) ...[
                  const AppText(
                    'Your applications',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 92,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _applications.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final application = _applications[index];
                        final active = application.id == _selected?.id;
                        return InkWell(
                          onTap: () => setState(() => _selected = application),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: 210,
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: active
                                  ? governmentTint(context)
                                  : Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: active
                                    ? AppColors.primary
                                    : governmentBorder(context),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText(
                                  application.serviceId,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                AppText(
                                  application.status,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                if (_selected != null)
                  _ApplicationTimeline(application: _selected!),
              ],
            ),
          ),
  );
}

class _ApplicationTimeline extends StatelessWidget {
  final GovernmentApplicationItem application;
  const _ApplicationTimeline({required this.application});
  @override
  Widget build(BuildContext context) {
    final current = application.workflow.indexOf(application.status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GovernmentSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'Tracking ID',
                style: TextStyle(
                  fontSize: 12,
                  color: governmentMutedText(context),
                ),
              ),
              const SizedBox(height: 4),
              SelectableText(
                application.trackingId,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              AppText(
                application.serviceId,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              AppText(
                'Current status: ${application.status}',
                style: TextStyle(color: governmentMutedText(context)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const AppText(
          'Progress',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        GovernmentSectionCard(
          child: Column(
            children: List.generate(application.workflow.length, (index) {
              final completed = current >= 0 && index <= current;
              final active = index == current;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: completed
                              ? AppColors.primary
                              : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: completed
                                ? AppColors.primary
                                : governmentBorder(context),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          completed ? Icons.check_rounded : Icons.circle,
                          size: completed ? 17 : 8,
                          color: completed
                              ? Colors.white
                              : governmentBorder(context),
                        ),
                      ),
                      if (index < application.workflow.length - 1)
                        Container(
                          width: 2,
                          height: 42,
                          color: completed && index < current
                              ? AppColors.primary
                              : governmentBorder(context),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            application.workflow[index],
                            style: TextStyle(
                              fontWeight: active
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: completed
                                  ? null
                                  : governmentMutedText(context),
                            ),
                          ),
                          if (active)
                            const Padding(
                              padding: EdgeInsets.only(top: 3),
                              child: AppText(
                                'Current stage',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

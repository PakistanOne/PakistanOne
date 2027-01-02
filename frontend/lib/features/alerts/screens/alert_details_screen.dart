import 'package:pakistanone/shared/widgets/app_text.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pakistanone/features/alerts/screens/alerts_support_screen.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/models/community_alert.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/widgets/alert_category.dart';
import 'package:url_launcher/url_launcher.dart';

class AlertDetailsScreen extends StatefulWidget {
  const AlertDetailsScreen({super.key, required this.arguments});
  final AlertDetailsArguments arguments;

  @override
  State<AlertDetailsScreen> createState() => _AlertDetailsScreenState();
}

class _AlertDetailsScreenState extends State<AlertDetailsScreen> {
  static const _shareChannel = MethodChannel('pakistanone/alerts_share');
  final _api = const AlertsApi();
  AlertDetailsArguments get _args => widget.arguments;
  late Future<CommunityAlert> _alert = _api.detail(_args);
  late Future<Map<String, dynamic>> _engagement = _api.alertRequest(
    _args,
    suffix: '/comments',
  );
  Future<Map<String, dynamic>>? _privateResponses;
  Timer? _discussionTimer;

  @override
  void initState() {
    super.initState();
    _discussionTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true || _saving) {
        return;
      }
      _refreshDiscussion();
    });
  }

  @override
  void dispose() {
    _discussionTimer?.cancel();
    super.dispose();
  }

  void _refreshDiscussion() => setState(() {
    _engagement = _api.alertRequest(_args, suffix: '/comments');
    if (_privateResponses != null) {
      _privateResponses = _api.alertRequest(_args, suffix: '/responses');
    }
  });

  void _refreshAlert() => setState(() {
    _alert = _api.detail(_args);
  });

  final _images = <int, Future<String>>{};
  Future<AlertsPage>? _related;
  bool _saving = false;

  void _notify(String text) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(text)));
    }
  }

  Future<void> _action(Future<void> Function() run) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await run();
    } catch (error) {
      _notify(alertsError(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _send(
    String suffix, {
    String method = 'POST',
    Map<String, dynamic>? body,
  }) => _action(() async {
    await _api.alertRequest(_args, suffix: suffix, method: method, body: body);
    if (!mounted) return;
    _refreshDiscussion();
    _notify('Submitted');
  });

  Future<void> _archive() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Archive this submission?'),
        content: const AppText(
          'It will remain in your history and be removed from public discovery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('Keep submission'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('Archive'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _action(() async {
      await _api.alertRequest(
        _args,
        suffix: '/status',
        method: 'PATCH',
        body: {'status': 'archived'},
      );
      if (mounted) _refreshAlert();
    });
  }

  Future<void> _compose(String title, String suffix) async {
    var text = '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText(title),
        content: TextField(
          autofocus: true,
          minLines: 2,
          maxLines: 4,
          maxLength: 1000,
          onChanged: (value) => text = value,
          decoration: const InputDecoration(hintText: 'Add details'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (text.trim().isNotEmpty) Navigator.pop(context, text.trim());
            },
            child: const AppText('Submit'),
          ),
        ],
      ),
    );
    if (mounted && result != null) await _send(suffix, body: {'text': result});
  }

  Future<void> _replyToComment(Map<String, dynamic> row) async {
    var text = '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Reply to comment'),
        content: TextField(
          autofocus: true,
          minLines: 2,
          maxLines: 4,
          maxLength: 1000,
          onChanged: (value) => text = value,
          decoration: const InputDecoration(hintText: 'Write a reply'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (text.trim().isNotEmpty) Navigator.pop(context, text.trim());
            },
            child: const AppText('Reply'),
          ),
        ],
      ),
    );
    if (!mounted || result == null) return;
    await _action(() async {
      await _api.alertRequest(
        _args,
        suffix: '/comments/${Uri.encodeComponent(row['id'] as String)}/reply',
        method: 'PATCH',
        body: {'text': result},
      );
      if (mounted) {
        _refreshDiscussion();
        _notify('Reply posted.');
      }
    });
  }

  Future<void> _deleteComment(Map<String, dynamic> row) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Delete this comment?'),
        content: const AppText('This comment will be removed from the alert.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _action(() async {
      await _api.alertRequest(
        _args,
        suffix: '/comments/${Uri.encodeComponent(row['id'] as String)}',
        method: 'DELETE',
      );
      if (mounted) {
        _refreshDiscussion();
        _notify('Comment deleted.');
      }
    });
  }

  Future<void> _report() async {
    final reason = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: AppText('Why are you reporting this alert?')),
            for (final entry in const {
              'fake': 'False or misleading',
              'inappropriate': 'Inappropriate',
              'spam': 'Spam',
              'privacy': 'Privacy concern',
              'other': 'Other',
            }.entries)
              ListTile(
                title: AppText(entry.value),
                onTap: () => Navigator.pop(context, entry.key),
              ),
          ],
        ),
      ),
    );
    if (mounted && reason != null) {
      await _send('/reports', body: {'reason': reason});
    }
  }

  Future<void> _share() => _action(() async {
    final response = await _api.alertRequest(_args, suffix: '/share');
    final data = response['data'] as Map<String, dynamic>;
    final text = data['text'] as String;
    try {
      await _shareChannel.invokeMethod<void>('shareText', text);
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
      _notify('Announcement copied for sharing.');
    }
  });

  Future<String> _mediaUrl(int index) => _images.putIfAbsent(index, () async {
    final response = await _api.alertRequest(_args, suffix: '/media/$index');
    return (response['data'] as Map<String, dynamic>)['url'] as String;
  });

  Future<void> _launch(Uri uri) => _action(() async {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw const AlertsApiException('Could not open the link.');
    }
  });

  Future<void> _review(String vote) => _action(() async {
    await _api.alertRequest(
      _args,
      suffix: '/verification',
      method: 'PUT',
      body: {'vote': vote},
    );
    if (!mounted) return;
    _refreshAlert();
    _notify('Your review was saved.');
  });

  Widget _verification(CommunityAlert alert) => Card(
    elevation: 0,
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Safety Network reviews',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          AppText(
            verificationLabels.entries
                .map(
                  (entry) =>
                      '${alert.verification[entry.key] ?? 0} ${entry.value.toLowerCase()}',
                )
                .join(' · '),
          ),
          if (alert.canReview) ...[
            const SizedBox(height: 10),
            AppText(
              alert.myVote == null
                  ? 'Choose what you can verify from what you know.'
                  : 'Your review: ${verificationLabels[alert.myVote]}',
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final (value, label, icon) in const [
                  ('confirmed', 'Confirm', Icons.check_circle_outline),
                  ('unsure', 'Unsure', Icons.help_outline),
                  ('rejected', 'Reject', Icons.cancel_outlined),
                ])
                  ChoiceChip(
                    avatar: Icon(icon, size: 18),
                    label: AppText(label),
                    selected: alert.myVote == value,
                    onSelected: _saving || alert.myVote == value
                        ? null
                        : (_) => _review(value),
                  ),
              ],
            ),
          ],
        ],
      ),
    ),
  );

  Widget _media(CommunityAlert alert) => SizedBox(
    height: 136,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (final entry in alert.media.asMap().entries)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FutureBuilder<String>(
              future: _mediaUrl(entry.key),
              builder: (context, snapshot) {
                final url = snapshot.data;
                final video = entry.value['type'] == 'video';
                return SizedBox(
                  width: 145,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: url != null
                          ? () async {
                              // Refresh the signed link before opening it externally.
                              _images.remove(entry.key);
                              try {
                                final refreshed = await _mediaUrl(entry.key);
                                if (mounted) {
                                  await _launch(Uri.parse(refreshed));
                                }
                              } catch (error) {
                                _notify(alertsError(error));
                              }
                            }
                          : snapshot.hasError
                          ? () => setState(() => _images.remove(entry.key))
                          : null,
                      child: url != null && !video
                          ? Image.network(
                              url,
                              fit: BoxFit.cover,
                              semanticLabel: 'Alert photo',
                              errorBuilder: (_, _, _) => const Center(
                                child: Icon(Icons.image_outlined),
                              ),
                            )
                          : Center(
                              child:
                                  snapshot.connectionState !=
                                      ConnectionState.done
                                  ? const CircularProgressIndicator()
                                  : Icon(
                                      snapshot.hasError
                                          ? Icons.refresh
                                          : Icons.play_circle_outline,
                                      size: 34,
                                    ),
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    ),
  );

  Widget _discussion(CommunityAlert alert) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _engagement,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done &&
            !snapshot.hasData) {
          return const LinearProgressIndicator();
        }
        if (snapshot.hasError) {
          return TextButton(
            onPressed: () => setState(
              () => _engagement = _api.alertRequest(_args, suffix: '/comments'),
            ),
            child: AppText(alertsError(snapshot.error)),
          );
        }
        final data = snapshot.data!;
        final rows = (data['data'] as List<dynamic>)
            .cast<Map<String, dynamic>>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_args.ownSubmission)
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  OutlinedButton.icon(
                    onPressed: _saving || data['helpfulByMe'] == true
                        ? null
                        : () => _send('/helpful', method: 'PUT'),
                    icon: const Icon(Icons.thumb_up_outlined),
                    label: AppText('Helpful ${data['helpfulCount'] ?? 0}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _saving
                        ? null
                        : () => _compose('Add a comment', '/comments'),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: AppText('Comment ${data['commentCount'] ?? 0}'),
                  ),
                  if (alert.kind == 'response') ...[
                    OutlinedButton(
                      onPressed: _saving || data['acknowledgedByMe'] == true
                          ? null
                          : () => _send('/acknowledgment', method: 'PUT'),
                      child: AppText(
                        data['acknowledgedByMe'] == true
                            ? 'Acknowledged'
                            : 'Acknowledge',
                      ),
                    ),
                    OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () => _compose('Send a private tip', '/tips'),
                      child: const AppText('Send tip'),
                    ),
                    OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () => _compose(
                              'Report a sighting privately',
                              '/sightings',
                            ),
                      child: const AppText('Report sighting'),
                    ),
                  ],
                ],
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppText(
                    'Recent Comments',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: _refreshDiscussion,
                  tooltip: 'Refresh comments',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            if (rows.isEmpty)
              const ListTile(title: AppText('No comments yet.')),
            for (final row in rows)
              ListTile(
                leading: const Icon(Icons.chat_bubble_outline),
                title: AppText((row['text'] ?? row['kind']) as String),
                subtitle: row['ownerReply'] is String
                    ? AppText('Publisher reply: ${row['ownerReply']}')
                    : null,
                trailing: _args.ownSubmission
                    ? PopupMenuButton<String>(
                        enabled: !_saving,
                        onSelected: (action) => action == 'reply'
                            ? _replyToComment(row)
                            : _deleteComment(row),
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'reply',
                            child: AppText('Reply'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: AppText('Delete'),
                          ),
                        ],
                      )
                    : null,
              ),
            if (_args.ownSubmission && alert.kind == 'response') ...[
              AppText(
                'Private responses',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              FutureBuilder<Map<String, dynamic>>(
                future: _privateResponses ??= _api.alertRequest(
                  _args,
                  suffix: '/responses',
                ),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return TextButton(
                      onPressed: _refreshDiscussion,
                      child: AppText(alertsError(snapshot.error)),
                    );
                  }
                  if (!snapshot.hasData) return const LinearProgressIndicator();
                  final responses = snapshot.data!['data'] as List<dynamic>;
                  return Column(
                    children: [
                      if (responses.isEmpty)
                        const ListTile(
                          title: AppText('No private responses yet.'),
                        ),
                      for (final row in responses)
                        ListTile(
                          leading: const Icon(Icons.lock_outline),
                          title: AppText(
                            (row['text'] ?? row['kind']) as String,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _relatedAlerts(CommunityAlert alert) {
    if (_args.ownSubmission || alert.point == null) {
      return const SizedBox.shrink();
    }
    return FutureBuilder<AlertsPage>(
      future: _related ??= _api.nearby(
        viewer: _args.viewer,
        center: alert.point,
      ),
      builder: (context, snapshot) {
        final related = snapshot.data?.alerts
            .where((item) => item.id != alert.id)
            .take(4)
            .toList();
        if (related == null || related.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              'Related Alerts Nearby',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final item in related)
              ListTile(
                title: AppText(item.title),
                subtitle: AppText(alertCategoryLabel(item.category)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(
                  context,
                  RouteNames.alertDetails,
                  arguments: AlertDetailsArguments(
                    item.id,
                    viewer: _args.viewer,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: AppText(_args.review ? 'Review announcement' : 'Alert Details'),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
    body: FutureBuilder<CommunityAlert>(
      future: _alert,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final alert = snapshot.data;
        if (alert == null) {
          return Center(
            child: TextButton(
              onPressed: _refreshAlert,
              child: AppText(alertsError(snapshot.error)),
            ),
          );
        }
        final point = alert.point;
        final localTime = alert.publishedAt?.toLocal();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar: Icon(
                  alertCategoryIcon(alert.category),
                  color: alertCategoryColor(alert.category),
                ),
                label: AppText(alertCategoryLabel(alert.category)),
              ),
            ),
            AppText(
              alert.title,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (localTime != null)
              AppText(
                MaterialLocalizations.of(context).formatMediumDate(localTime),
              ),
            if (alert.anonymous) const AppText('Posted anonymously'),
            if (_args.ownSubmission) ...[
              AppText(switch (alert.status) {
                'pending' => 'Ready to publish',
                'published' => 'Published for the selected audience',
                'rejected' => 'Rejected by an admin',
                _ => 'Status: ${alert.status}',
              }),
              if (alert.rejectionReason != null)
                AppText(alert.rejectionReason!),
            ],
            if (alert.media.isNotEmpty) _media(alert),
            const SizedBox(height: 16),
            AppText(
              'Description',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            AppText(alert.description),
            if (point != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: AppText(
                    alert.locationLabel?.isNotEmpty == true
                        ? alert.locationLabel!
                        : 'Alert location',
                  ),
                  subtitle: alert.distanceKm == null
                      ? null
                      : AppText(
                          '${alert.distanceKm!.toStringAsFixed(1)} km away',
                        ),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _launch(
                    Uri.https('www.openstreetmap.org', '/', {
                      'mlat': '${point.latitude}',
                      'mlon': '${point.longitude}',
                    }),
                  ),
                ),
              ),
            if (alert.canReview ||
                _args.ownSubmission ||
                alert.verification.values.any((count) => count > 0)) ...[
              const SizedBox(height: 12),
              _verification(alert),
            ],
            if (!_args.review)
              Wrap(
                spacing: 8,
                children: [
                  if (alert.canShare)
                    TextButton.icon(
                      onPressed: _saving ? null : _share,
                      icon: const Icon(Icons.share_outlined),
                      label: const AppText('Share'),
                    ),
                  if (!_args.ownSubmission)
                    TextButton.icon(
                      onPressed: _saving ? null : _report,
                      icon: const Icon(Icons.flag_outlined),
                      label: const AppText('Report'),
                    ),
                  if (!_args.ownSubmission)
                    TextButton.icon(
                      icon: const Icon(Icons.rate_review_outlined),
                      label: const AppText('Feedback'),
                      onPressed: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AlertsSupportScreen(
                            alertId: alert.id,
                            sendFeedback: (rating, text) async {
                              await _api.alertRequest(
                                _args,
                                suffix: '/feedback',
                                method: 'POST',
                                body: {
                                  'rating': rating,
                                  if (text.isNotEmpty) 'text': text,
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  if (_args.ownSubmission && alert.status == 'pending')
                    TextButton.icon(
                      onPressed: _saving
                          ? null
                          : () => _action(() async {
                              await _api.alertRequest(
                                _args,
                                suffix: '/status',
                                method: 'PATCH',
                                body: {'status': 'published'},
                              );
                              if (mounted) {
                                _refreshAlert();
                              }
                            }),
                      icon: const Icon(Icons.publish_outlined),
                      label: const AppText('Publish alert'),
                    ),
                  if (_args.ownSubmission && alert.status != 'archived')
                    TextButton.icon(
                      onPressed: _saving ? null : _archive,
                      icon: const Icon(Icons.archive_outlined),
                      label: const AppText('Archive'),
                    ),
                ],
              ),
            if (!_args.review) ...[
              _discussion(alert),
              const SizedBox(height: 16),
              _relatedAlerts(alert),
            ],
          ],
        );
      },
    ),
  );
}

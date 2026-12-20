import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'bill_categories.dart';
import 'finance_api.dart';
import 'payment_help_screen.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class FinanceHubScreen extends StatefulWidget {
  final String? initialProvider;
  final FinanceApi? api;
  const FinanceHubScreen({super.key, this.initialProvider, this.api});
  @override
  State<FinanceHubScreen> createState() => _FinanceHubScreenState();
}

class _FinanceHubScreenState extends State<FinanceHubScreen> {
  static const _reminders = MethodChannel('pakistanone/bill_reminders');
  late final FinanceApi _api = widget.api ?? FinanceApi();
  bool? _notificationsAllowed;
  late Future<Map<String, dynamic>> _data;
  @override
  void initState() {
    super.initState();
    _reload();
    if (widget.initialProvider != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _addBill();
      });
    }
  }

  void _reload() {
    final next = _api.load().then((data) {
      _syncReminders(data);
      return data;
    });
    setState(() {
      _data = next;
    });
  }

  Future<void> _syncReminders(Map<String, dynamic> data) async {
    final events = <Map<String, Object>>[];
    for (final bill in _rows(data, 'bills')) {
      if (bill['reminder'] != true ||
          (bill['paidAt'] != null && bill['repeatMonthly'] != true)) {
        continue;
      }
      final due = DateTime.tryParse(bill['nextDueDate']?.toString() ?? '');
      if (due == null) continue;
      final id = bill['_id'].toString();
      final estimate = _money(
        (bill['lastPaidAmount'] ?? bill['amount']) as num?,
      );
      final amountLabel = bill['lastPaidAmount'] == null
          ? 'Entered amount'
          : 'Last paid amount';
      final original =
          DateTime.tryParse(bill['dueDate']?.toString() ?? '') ?? due;
      final now = DateTime.now();
      final recurring = bill['repeatMonthly'] == true;
      var month = DateTime(due.year, due.month, 1);
      var scheduledMonths = 0;
      while (scheduledMonths < (recurring ? 12 : 1)) {
        final lastDay = DateTime(month.year, month.month + 1, 0).day;
        final day = DateTime(
          month.year,
          month.month,
          original.day.clamp(1, lastDay),
          9,
        );
        if (day.add(const Duration(days: 2)).isAfter(now)) {
          scheduledMonths++;
          for (final (suffix, date, title, body) in [
            (
              'before',
              day.subtract(const Duration(days: 3)),
              'Bill due soon',
              '${bill['provider']} is due in three days. $amountLabel: $estimate.',
            ),
            (
              'due',
              day,
              'Bill due today',
              'Check the current amount for ${bill['provider']}. $amountLabel: $estimate.',
            ),
            (
              'followup',
              day.add(const Duration(days: 2)),
              'Have you paid this bill?',
              'Open PakistanOne to record your ${bill['provider']} payment.',
            ),
          ]) {
            if (date.isAfter(now)) {
              events.add({
                'id': '$id:${day.year}-${day.month}:$suffix',
                'at': date.millisecondsSinceEpoch,
                'title': title,
                'body': body,
              });
            }
          }
        }
        if (!recurring) break;
        month = DateTime(month.year, month.month + 1, 1);
      }
    }
    try {
      final allowed = await _reminders.invokeMethod<bool>('sync', events);
      if (mounted) setState(() => _notificationsAllowed = allowed == true);
      final summary = data['summary'] as Map<String, dynamic>? ?? {};
      final budgets = summary['byCategory'] as Map<String, dynamic>? ?? {};
      for (final entry in budgets.entries) {
        final values = entry.value as Map<String, dynamic>;
        if ((values['spent'] as num) > (values['limit'] as num)) {
          final now = DateTime.now();
          await _reminders.invokeMethod<void>('budget', {
            'id': 'budget:${now.year}-${now.month}:${entry.key}',
            'title': 'Budget exceeded',
            'body': 'Your ${entry.key} expenses are above your monthly limit.',
          });
        }
      }
    } on MissingPluginException {
      // Other platforms still show due dates and budget status in the app.
      if (mounted) setState(() => _notificationsAllowed = false);
    } on PlatformException {
      // Keep the finance screen usable if notifications are disabled.
      if (mounted) setState(() => _notificationsAllowed = false);
    }
  }

  List<Map<String, dynamic>> _rows(Map<String, dynamic> data, String key) =>
      (data[key] as List? ?? []).whereType<Map<String, dynamic>>().toList();
  String _money(num? value) => 'PKR ${(value ?? 0).toStringAsFixed(0)}';
  String _date(String? value) => value == null ? '' : value.split('T').first;
  Future<void> _save(Future<void> Function() action) async {
    try {
      await action();
      if (mounted) _reload();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    }
  }

  Future<T?> _showFinanceDialog<T>({
    required WidgetBuilder builder,
    required List<TextEditingController> controllers,
  }) async {
    final route = DialogRoute<T>(context: context, builder: builder);
    try {
      return await Navigator.of(context, rootNavigator: true).push(route);
    } finally {
      await route.completed;
      for (final controller in controllers) {
        controller.dispose();
      }
    }
  }

  Future<void> _addBill([Map<String, dynamic>? existing]) async {
    final existingProvider = existing?['provider']?.toString() ?? '';
    var category =
        existing?['category']?.toString() ??
        billCategoryForProvider(
          existingProvider.isNotEmpty
              ? existingProvider
              : widget.initialProvider ?? 'Other',
        );
    if (!billProvidersByCategory.containsKey(category)) category = 'Other';
    final provider = TextEditingController(text: existingProvider);
    String? providerChoice =
        billProvidersByCategory[category]!.contains(existingProvider)
        ? existingProvider
        : existingProvider.isNotEmpty
        ? 'Other'
        : null;
    String? formError;
    final reference = TextEditingController(
      text: existing?['reference']?.toString() ?? '',
    );
    final amount = TextEditingController(
      text: existing?['amount']?.toString() ?? '',
    );
    var due =
        DateTime.tryParse(existing?['dueDate']?.toString() ?? '') ??
        DateTime.now().add(const Duration(days: 14));
    var repeat =
        existing?['repeatMonthly'] == null ||
        existing?['repeatMonthly'] == true;
    var remind = existing?['reminder'] == null || existing?['reminder'] == true;
    final data = await _showFinanceDialog<Map<String, dynamic>>(
      controllers: [provider, reference, amount],
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              const Icon(Icons.receipt_long_outlined, color: AppColors.primary),
              const SizedBox(width: 10),
              AppText(existing == null ? 'Track a bill' : 'Edit bill'),
            ],
          ),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppText(
                'Choose a bill type and provider, or enter your own.',
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey('category:$category'),
                initialValue: category,
                decoration: InputDecoration(
                  labelText: 'Bill type'.tr(context),
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final name in billProvidersByCategory.keys)
                    DropdownMenuItem(value: name, child: AppText(name)),
                ],
                onChanged: (value) => update(() {
                  category = value ?? 'Other';
                  providerChoice = null;
                  provider.clear();
                  formError = null;
                }),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey('provider:$category:$providerChoice'),
                initialValue: providerChoice,
                decoration: InputDecoration(
                  labelText: 'Provider'.tr(context),
                  prefixIcon: Icon(Icons.business_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final name in billProvidersByCategory[category]!)
                    DropdownMenuItem(value: name, child: AppText(name)),
                  const DropdownMenuItem(
                    value: 'Other',
                    child: AppText('Type another provider'),
                  ),
                ],
                onChanged: (value) => update(() {
                  providerChoice = value;
                  provider.text = value == 'Other' ? '' : value ?? '';
                  formError = null;
                }),
              ),
              if (providerChoice == 'Other') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: provider,
                  decoration: InputDecoration(
                    labelText: 'Provider name'.tr(context),
                    prefixIcon: Icon(Icons.edit_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: reference,
                decoration: InputDecoration(
                  labelText: 'Reference number (optional)'.tr(context),
                  prefixIcon: Icon(Icons.numbers_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Amount in PKR'.tr(context),
                  prefixIcon: Center(
                    widthFactor: 1,
                    child: AppText(
                      'Rs',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final source = await showModalBottomSheet<ImageSource>(
                    context: context,
                    builder: (context) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.camera_alt_outlined),
                            title: const AppText('Take photo'),
                            onTap: () =>
                                Navigator.pop(context, ImageSource.camera),
                          ),
                          ListTile(
                            leading: const Icon(Icons.photo_library_outlined),
                            title: const AppText('Choose photo'),
                            onTap: () =>
                                Navigator.pop(context, ImageSource.gallery),
                          ),
                        ],
                      ),
                    ),
                  );
                  if (source == null) return;
                  final image = await ImagePicker().pickImage(source: source);
                  if (image == null) return;
                  final recognizer = TextRecognizer(
                    script: TextRecognitionScript.latin,
                  );
                  try {
                    final text = (await recognizer.processImage(
                      InputImage.fromFilePath(image.path),
                    )).text;
                    final amountMatch = RegExp(
                      r'(?:amount\s*(?:due|payable)?|total\s*(?:bill|amount)?)[^\d]{0,20}([\d,]+(?:\.\d{2})?)',
                      caseSensitive: false,
                    ).firstMatch(text);
                    final referenceMatch = RegExp(
                      r'(?:reference|consumer\s*(?:no|number)|account\s*(?:no|number))\D{0,15}(\d{6,20})',
                      caseSensitive: false,
                    ).firstMatch(text);
                    if (referenceMatch != null) {
                      reference.text = referenceMatch.group(1)!;
                    }
                    if (provider.text.trim().isEmpty) {
                      for (final candidate in [
                        'IESCO',
                        'LESCO',
                        'K-Electric',
                        'SNGPL',
                        'SSGC',
                        'PTCL',
                      ]) {
                        if (text.toLowerCase().contains(
                          candidate.toLowerCase(),
                        )) {
                          provider.text = candidate;
                          update(() {
                            category = billCategoryForProvider(candidate);
                            providerChoice = candidate;
                          });
                          break;
                        }
                      }
                    }
                    final dateMatch = RegExp(
                      r'(?:due\s*date)[^\d]{0,20}(\d{1,2})[/-](\d{1,2})[/-](\d{4})',
                      caseSensitive: false,
                    ).firstMatch(text);
                    if (amountMatch != null) {
                      amount.text = amountMatch.group(1)!.replaceAll(',', '');
                    }
                    if (dateMatch != null) {
                      final parsed = DateTime.tryParse(
                        '${dateMatch.group(3)}-${dateMatch.group(2)!.padLeft(2, '0')}-${dateMatch.group(1)!.padLeft(2, '0')}',
                      );
                      if (parsed != null) update(() => due = parsed);
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: AppText(
                            'Check the extracted amount and due date before saving.',
                          ),
                        ),
                      );
                    }
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: AppText(
                            'Could not read the photo. Enter the bill details below.',
                          ),
                        ),
                      );
                    }
                  } finally {
                    await recognizer.close();
                  }
                },
                icon: const Icon(Icons.document_scanner_outlined),
                label: const AppText('Read bill photo'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const AppText('Due date'),
                subtitle: AppText(_date(due.toIso8601String())),
                trailing: const Icon(Icons.calendar_today_outlined),
                onTap: () async {
                  final selected = await showDatePicker(
                    context: context,
                    initialDate: due,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (selected != null) update(() => due = selected);
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const AppText('Repeat monthly'),
                value: repeat,
                onChanged: (value) => update(() => repeat = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const AppText('Remind me'),
                value: remind,
                onChanged: (value) => update(() => remind = value),
              ),
              if (formError != null)
                AppText(
                  formError!,
                  style: const TextStyle(color: AppColors.error),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const AppText('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = num.tryParse(amount.text.trim());
                if (provider.text.trim().isEmpty ||
                    value == null ||
                    value <= 0) {
                  update(
                    () => formError =
                        'Choose a provider and enter an amount above zero.',
                  );
                  return;
                }
                Navigator.pop(context, {
                  'category': category,
                  'provider': provider.text.trim(),
                  'reference': reference.text.trim(),
                  'amount': value,
                  'dueDate': due.toIso8601String(),
                  'repeatMonthly': repeat,
                  'reminder': remind,
                });
              },
              child: const AppText('Save bill'),
            ),
          ],
        ),
      ),
    );
    if (data != null) {
      await _save(
        () => existing == null
            ? _api.addBill(data)
            : _api.updateBill(existing['_id'].toString(), data),
      );
    }
  }

  Future<void> _addEntry({String kind = 'expense'}) async {
    final category = TextEditingController();
    final amount = TextEditingController();
    final note = TextEditingController();
    final data = await _showFinanceDialog<Map<String, dynamic>>(
      controllers: [category, amount, note],
      builder: (context) => AlertDialog(
        title: AppText(kind == 'income' ? 'Add income' : 'Add expense'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: category,
              decoration: InputDecoration(
                labelText: kind == 'income'
                    ? 'Source'
                    : 'Category, e.g. groceries',
              ),
            ),
            TextField(
              controller: amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: 'Amount in PKR'.tr(context)),
            ),
            TextField(
              controller: note,
              decoration: InputDecoration(labelText: 'Note (optional)'.tr(context)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = num.tryParse(amount.text.trim());
              if (category.text.trim().isEmpty || value == null || value <= 0) {
                return;
              }
              Navigator.pop(context, {
                'kind': kind,
                'category': category.text.trim(),
                'amount': value,
                'note': note.text.trim(),
              });
            },
            child: const AppText('Add'),
          ),
        ],
      ),
    );
    if (data != null) await _save(() => _api.addEntry(data));
  }

  Future<void> _setBudget() async {
    final category = TextEditingController();
    final limit = TextEditingController();
    final result = await _showFinanceDialog<(String, num)>(
      controllers: [category, limit],
      builder: (context) => AlertDialog(
        title: const AppText('Monthly budget'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: category,
              decoration: InputDecoration(
                labelText: 'Category, e.g. groceries'.tr(context),
              ),
            ),
            TextField(
              controller: limit,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Monthly limit in PKR'.tr(context),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = num.tryParse(limit.text);
              if (category.text.trim().isNotEmpty &&
                  value != null &&
                  value > 0) {
                Navigator.pop(context, (category.text.trim(), value));
              }
            },
            child: const AppText('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      await _save(() => _api.setBudget(result.$1, result.$2));
    }
  }

  Future<void> _addGoal() async {
    final name = TextEditingController();
    final target = TextEditingController();
    final result = await _showFinanceDialog<(String, num)>(
      controllers: [name, target],
      builder: (context) => AlertDialog(
        title: const AppText('Savings goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(labelText: 'Goal name'.tr(context)),
            ),
            TextField(
              controller: target,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: 'Target in PKR'.tr(context)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = num.tryParse(target.text);
              if (name.text.trim().isNotEmpty && value != null && value > 0) {
                Navigator.pop(context, (name.text.trim(), value));
              }
            },
            child: const AppText('Save'),
          ),
        ],
      ),
    );
    if (result != null) await _save(() => _api.addGoal(result.$1, result.$2));
  }

  Future<void> _amountAction(
    String title,
    Future<void> Function(num) action,
  ) async {
    final controller = TextEditingController();
    final value = await _showFinanceDialog<num>(
      controllers: [controller],
      builder: (context) => AlertDialog(
        title: AppText(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: 'Amount in PKR'.tr(context)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final amount = num.tryParse(controller.text);
              if (amount != null && amount > 0) {
                Navigator.pop(context, amount);
              }
            },
            child: const AppText('Save'),
          ),
        ],
      ),
    );
    if (value != null) await _save(() => action(value));
  }

  Widget _section(String title, List<Widget> children) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      AppText(title, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 10),
      ...children,
    ],
  );

  Future<void> _confirmRemove(
    String title,
    Future<void> Function() action,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText(title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _save(action);
  }

  Widget _card({
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    VoidCallback? onEdit,
    VoidCallback? onRemove,
    IconData icon = Icons.receipt_outlined,
  }) => Card(
    color: AppColors.lightGreenBackground,
    margin: const EdgeInsets.only(bottom: 9),
    child: ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: AppText(title),
      subtitle: AppText(subtitle),
      onTap: onTap,
      trailing: onEdit == null && onRemove == null
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onEdit != null)
                  IconButton(
                    tooltip: 'Edit'.tr(context),
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: onEdit,
                  ),
                if (onRemove != null)
                  IconButton(
                    tooltip: 'Remove'.tr(context),
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onRemove,
                  ),
              ],
            ),
    ),
  );

  Widget _bills(Map<String, dynamic> data) {
    final bills = _rows(data, 'bills');
    final now = DateTime.now();
    final due = bills
        .where((b) => b['paidAt'] == null || b['repeatMonthly'] == true)
        .toList();
    return _section('Bills and reminders', [
      FilledButton.icon(
        onPressed: () => _addBill(),
        icon: const Icon(Icons.add),
        label: const AppText('Add or scan bill'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PaymentHelpScreen()),
        ),
        icon: const Icon(Icons.map_outlined),
        label: const AppText('Payment guides and places'),
      ),
      const SizedBox(height: 12),
      if (bills.isEmpty) const AppText('Scan a bill to start reminders.'),
      if (_notificationsAllowed == false)
        const Card(
          child: ListTile(
            leading: Icon(Icons.notifications_off_outlined),
            title: AppText('Bill notifications are off'),
            subtitle: AppText(
              'Allow notifications in your device settings to receive due-date reminders.',
            ),
          ),
        ),
      for (final bill in due)
        _card(
          title:
              '${bill['provider']} · ${_money((bill['lastPaidAmount'] ?? bill['amount']) as num?)} ${bill['lastPaidAmount'] == null ? 'entered amount' : 'last paid'}',
          subtitle:
              '${bill['category'] != null && bill['category'] != 'Other' ? '${bill['category']} · ' : ''}Due ${_date(bill['nextDueDate']?.toString())}${DateTime.tryParse(bill['nextDueDate']?.toString() ?? '')?.isBefore(now) == true ? ' · overdue' : ''}',
          icon: Icons.notifications_active_outlined,
          onTap: () => _amountAction(
            'Have you paid this bill? Enter the paid amount',
            (value) => _api.markPaid(bill['_id'].toString(), value),
          ),
          onEdit: () => _addBill(bill),
          onRemove: () => _confirmRemove(
            'Remove this bill?',
            () => _api.removeBill(bill['_id'].toString()),
          ),
        ),
    ]);
  }

  Widget _ledger(Map<String, dynamic> data) {
    final summary = data['summary'] as Map<String, dynamic>? ?? {};
    return _section('Money overview', [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.tonalIcon(
            onPressed: () => _addEntry(kind: 'income'),
            icon: const Icon(Icons.add),
            label: const AppText('Income'),
          ),
          FilledButton.tonalIcon(
            onPressed: () => _addEntry(),
            icon: const Icon(Icons.remove),
            label: const AppText('Expense'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _card(
        title: 'Income this month',
        subtitle: _money(summary['income'] as num?),
        icon: Icons.trending_up,
      ),
      _card(
        title: 'Expenses this month',
        subtitle: _money(summary['expenses'] as num?),
        icon: Icons.trending_down,
      ),
      _card(
        title: 'Remaining this month',
        subtitle: _money(summary['balance'] as num?),
        icon: Icons.account_balance_wallet_outlined,
      ),
      const SizedBox(height: 8),
      AppText(
        'Recent activity',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      for (final entry in _rows(data, 'entries').take(30))
        _card(
          title: '${entry['category']} · ${_money(entry['amount'] as num?)}',
          subtitle:
              '${entry['kind']} · ${_date(entry['happenedAt']?.toString())}',
          icon: entry['kind'] == 'income'
              ? Icons.add_circle_outline
              : Icons.remove_circle_outline,
          onRemove:
              entry['billId'] == null &&
                  entry['note'] != 'Savings goal contribution'
              ? () => _confirmRemove(
                  'Remove this entry?',
                  () => _api.removeEntry(entry['_id'].toString()),
                )
              : null,
        ),
    ]);
  }

  Widget _budgets(Map<String, dynamic> data) {
    final summary = data['summary'] as Map<String, dynamic>? ?? {};
    final totals = summary['byCategory'] as Map<String, dynamic>? ?? {};
    return _section('Monthly budgets', [
      FilledButton.icon(
        onPressed: _setBudget,
        icon: const Icon(Icons.add),
        label: const AppText('Set a budget'),
      ),
      const SizedBox(height: 12),
      if (totals.isEmpty)
        const AppText(
          'Set a budget for groceries, travel, or any expense category.',
        ),
      for (final entry in totals.entries)
        Builder(
          builder: (context) {
            final values = entry.value as Map<String, dynamic>;
            final spent = (values['spent'] as num?) ?? 0;
            final limit = (values['limit'] as num?) ?? 0;
            return Card(
              color: AppColors.lightGreenBackground,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      entry.key,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    AppText('${_money(spent)} of ${_money(limit)}'),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: limit > 0
                          ? (spent / limit).clamp(0, 1).toDouble()
                          : 0,
                      color: spent > limit
                          ? AppColors.error
                          : AppColors.primary,
                    ),
                    if (spent > limit)
                      const AppText(
                        'Budget exceeded',
                        style: TextStyle(color: AppColors.error),
                      ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _confirmRemove(
                          'Remove this budget?',
                          () => _api.removeBudget(entry.key),
                        ),
                        icon: const Icon(Icons.delete_outline),
                        label: const AppText('Remove'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
    ]);
  }

  Widget _goals(Map<String, dynamic> data) => _section('Savings plans', [
    FilledButton.icon(
      onPressed: _addGoal,
      icon: const Icon(Icons.add),
      label: const AppText('Add savings goal'),
    ),
    const SizedBox(height: 12),
    for (final goal in _rows(data, 'goals'))
      Card(
        color: AppColors.lightGreenBackground,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                goal['name'].toString(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              AppText(
                '${_money(goal['saved'] as num?)} of ${_money(goal['target'] as num?)}',
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: ((goal['saved'] as num) / (goal['target'] as num))
                    .clamp(0, 1)
                    .toDouble(),
              ),
              TextButton(
                onPressed: () => _amountAction(
                  'Add to ${goal['name']}',
                  (value) => _api.contribute(goal['_id'].toString(), value),
                ),
                child: const AppText('Add contribution'),
              ),
              TextButton.icon(
                onPressed: () => _confirmRemove(
                  'Remove this savings goal?',
                  () => _api.removeGoal(goal['_id'].toString()),
                ),
                icon: const Icon(Icons.delete_outline),
                label: const AppText('Remove goal'),
              ),
            ],
          ),
        ),
      ),
  ]);

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 4,
    child: Scaffold(
      appBar: AppBar(
        title: const AppText('Bills and money'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        bottom: const TabBar(
          isScrollable: true,
          padding: EdgeInsets.fromLTRB(12, 8, 12, 12),
          labelPadding: EdgeInsets.symmetric(horizontal: 14),
          indicatorPadding: EdgeInsets.symmetric(vertical: 3),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          indicator: BoxDecoration(
            color: Color(0x33FFFFFF),
            borderRadius: BorderRadius.all(Radius.circular(14)),
            border: Border.fromBorderSide(BorderSide(color: Color(0x66FFFFFF))),
          ),
          tabs: [
            Tab(text: 'Bills', height: 40),
            Tab(text: 'Money', height: 40),
            Tab(text: 'Budgets', height: 40),
            Tab(text: 'Savings', height: 40),
          ],
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText(snapshot.error.toString()),
                  TextButton(
                    onPressed: _reload,
                    child: const AppText('Try again'),
                  ),
                ],
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.requireData;
          return TabBarView(
            children: [
              _bills(data),
              _ledger(data),
              _budgets(data),
              _goals(data),
            ],
          );
        },
      ),
    ),
  );
}

import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pakistanone/core/utils/secure_storage_util.dart';
import '../services/tasbeeh_state.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class TasbeehScreen extends StatefulWidget {
  const TasbeehScreen({super.key});
  @override
  State<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends State<TasbeehScreen>
    with SingleTickerProviderStateMixin {
  static const _green = Color(0xFF006B3C);
  static const _storage = FlutterSecureStorage();
  TasbeehState _state = TasbeehState();
  late final AnimationController _pulse;
  String _key = 'tasbeeh_guest_v1';
  bool _loading = true;
  bool _loadFailed = false;
  String? _error;
  Future<void> _writes = Future.value();
  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _load();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final token = await SecureStorageUtil.getToken();
      if (token != null) {
        final payload = jsonDecode(
          utf8.decode(
            base64Url.decode(base64Url.normalize(token.split('.')[1])),
          ),
        );
        final id = payload['id']?.toString();
        if (id == null || id.isEmpty) throw const FormatException();
        _key = 'tasbeeh_${id}_v1';
      }
      final saved = await _storage.read(key: _key);
      _loadFailed = false;
      if (saved != null) {
        _state = TasbeehState.fromJson(
          Map<String, dynamic>.from(jsonDecode(saved) as Map),
        );
      }
    } catch (_) {
      _loadFailed = true;
      _error = 'Could not load your saved counter. Tap Retry before counting.';
    }
    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  void _save() {
    final value = jsonEncode(_state.toJson());
    _writes = _writes.then((_) async {
      try {
        await _storage.write(key: _key, value: value);
        if (mounted && _error != null) {
          setState(() {
            _error = null;
          });
        }
      } catch (_) {
        if (mounted) {
          setState(() {
            _error = 'Could not save your count. Tap Retry to save it.';
          });
        }
      }
    });
  }

  void _count() {
    if (_state.increment()) {
      setState(() {});
      _pulse.forward(from: 0);
      _save();
      if (_state.complete) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    }
  }

  Future<void> _add() async {
    final name = TextEditingController();
    final target = TextEditingController(text: '33');
    final form = GlobalKey<FormState>();
    final p = await showDialog<TasbeehPreset>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Add Tasbeeh', style: TextStyle(fontSize: 17)),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                decoration: InputDecoration(labelText: 'Name or dhikr'.tr(context)),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter a name.' : null,
              ),
              TextFormField(
                controller: target,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Target count'.tr(context)),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return n == null || n < 1 || n > 10000
                      ? 'Enter a target from 1 to 10,000.'
                      : null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(
                  context,
                  TasbeehPreset(
                    'custom_${DateTime.now().microsecondsSinceEpoch}',
                    name.text.trim(),
                    '',
                    int.parse(target.text),
                  ),
                );
              }
            },
            child: const AppText('Add'),
          ),
        ],
      ),
    );
    // Controllers outlive the dialog's closing animation.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    name.dispose();
    target.dispose();
    if (p != null && mounted) {
      setState(() {
        _state.custom.add(p);
        _state.select(p.id);
      });
      _save();
    }
  }

  Future<void> _deleteRecords({String? id}) async {
    final resetsCounter = id == null || id == _state.sessionId;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText(
          id == null ? 'Delete all records?' : 'Delete this record?',
          style: const TextStyle(fontSize: 17),
        ),
        content: AppText(
          'This cannot be undone.${resetsCounter ? ' Your current counter will also reset.' : ''}',
          style: const TextStyle(fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const AppText('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const AppText('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      if (id == null) {
        _state.clearRecords();
      } else {
        _state.deleteRecord(id);
      }
    });
    _save();
  }

  Future<void> _showWeeklyAzkar() async {
    final records = _state.weeklyRecords();
    final totals = <String, int>{};
    for (final record in records) {
      final name = record['name'].toString();
      totals[name] =
          (totals[name] ?? 0) + ((record['count'] as num?)?.toInt() ?? 0);
    }
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day - 6);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.75,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              const AppText(
                "This week's Azkar",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: _green,
                ),
              ),
              const SizedBox(height: 8),
              AppText(
                '${start.day}/${start.month}/${start.year} – ${today.day}/${today.month}/${today.year} · Last 7 days',
                style: const TextStyle(fontSize: 11),
              ),
              const SizedBox(height: 16),
              if (records.isEmpty)
                const AppText(
                  'No Azkar recorded in the last 7 days.',
                  style: TextStyle(fontSize: 12),
                ),
              for (final entry in totals.entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.auto_awesome,
                    color: _green,
                    size: 20,
                  ),
                  title: AppText(
                    entry.key,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: AppText(
                    '${entry.value}',
                    style: const TextStyle(
                      fontSize: 15,
                      color: _green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (records.isNotEmpty) ...[
                const Divider(),
                AppText(
                  '${records.length} sessions · ${records.where((r) => r['complete'] == true).length} completed',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                for (final record in records)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: AppText(
                      record['name'].toString(),
                      style: const TextStyle(fontSize: 12),
                    ),
                    subtitle: AppText(
                      _recordDate(record),
                      style: const TextStyle(fontSize: 10),
                    ),
                    trailing: AppText(
                      '${record['count']}${record['complete'] == true ? ' ✓' : ''}',
                      style: const TextStyle(fontSize: 13, color: _green),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _state.preset;
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        backgroundColor: _green,
        foregroundColor: Colors.white,
        centerTitle: true,
        toolbarHeight: 64,
        title: const AppText(
          'Tasbeeh',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _green))
          : _loadFailed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      _error ?? 'Unable to load saved counter.',
                      style: const TextStyle(fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _loading = true;
                          _error = null;
                        });
                        _load();
                      },
                      child: const AppText('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  const AppText(
                    'A moment of remembrance',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Color(0xFF718078)),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 7,
                    runSpacing: 6,
                    children: [
                      for (final preset in [
                        ...TasbeehState.presets,
                        ..._state.custom,
                      ])
                        ChoiceChip(
                          label: AppText(
                            '${preset.name}${preset.target == null ? '' : ' · ${preset.target}'}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          selected: p.id == preset.id,
                          selectedColor: const Color(0xFFDDEFE5),
                          onSelected: (_) {
                            setState(() {
                              _state.select(preset.id);
                            });
                            _save();
                          },
                        ),
                      ActionChip(
                        label: const AppText(
                          'Add Tasbeeh',
                          style: TextStyle(fontSize: 11),
                        ),
                        avatar: const Icon(Icons.add, size: 15),
                        onPressed: _add,
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  AppText(
                    p.arabic.isEmpty ? p.name : p.arabic,
                    textAlign: TextAlign.center,
                    textDirection: p.arabic.isEmpty
                        ? TextDirection.ltr
                        : TextDirection.rtl,
                    style: const TextStyle(
                      fontSize: 26,
                      height: 1.8,
                      color: _green,
                    ),
                  ),
                  AppText(
                    p.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF17352A),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Semantics(
                      button: true,
                      label: 'Count ${p.name}',
                      value:
                          '${_state.count}${p.target == null ? '' : ' of ${p.target}'}',
                      child: GestureDetector(
                        onTap: _state.complete ? null : _count,
                        child: AnimatedBuilder(
                          animation: _pulse,
                          builder: (context, child) => Transform.scale(
                            scale: 1 + math.sin(_pulse.value * math.pi) * 0.035,
                            child: child,
                          ),
                          child: SizedBox(
                            width: 245,
                            height: 245,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CustomPaint(
                                  size: const Size(245, 245),
                                  painter: _BeadPainter(
                                    p.target == null
                                        ? 0
                                        : _state.count / p.target!,
                                  ),
                                ),
                                Container(
                                  width: 205,
                                  height: 205,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [_green, Color(0xFF004C2C)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _green.withValues(alpha: 0.2),
                                        blurRadius: 24,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        child: AppText(
                                          '${_state.count}',
                                          key: ValueKey(_state.count),
                                          style: const TextStyle(
                                            fontSize: 58,
                                            fontWeight: FontWeight.w300,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      AppText(
                                        _state.complete
                                            ? 'Complete ✓'
                                            : p.target == null
                                            ? 'Tap to count'
                                            : 'of ${p.target} · Tap to count',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFFF7E8BE),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  if (_state.complete)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: AppText(
                        'Complete — reset to begin again.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: _green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _state.count == 0
                            ? null
                            : () {
                                setState(() {
                                  _state.decrement();
                                });
                                _save();
                              },
                        icon: const Icon(Icons.remove, size: 18),
                        label: const AppText(
                          'Minus',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: _state.count == 0
                            ? null
                            : () {
                                setState(() {
                                  _state.reset();
                                });
                                _save();
                              },
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const AppText(
                          'Reset',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Column(
                        children: [
                          AppText(
                            _error!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.red,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              if (_error!.contains('load')) {
                                setState(() {
                                  _loading = true;
                                  _error = null;
                                });
                                _load();
                              } else {
                                _save();
                              }
                            },
                            child: const AppText('Retry'),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _showWeeklyAzkar,
                    icon: const Icon(Icons.date_range, size: 18),
                    label: const AppText(
                      "This week's Azkar",
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  if (_state.records.isNotEmpty)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _deleteRecords(),
                        icon: const Icon(Icons.delete_outline, size: 17),
                        label: const AppText(
                          'Delete all records',
                          style: TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                  const AppText(
                    'Your records',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF17352A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const AppText(
                    'Saved on this phone. Reset starts a new session and keeps your previous record.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF718078),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_state.records.isEmpty)
                    const AppText(
                      'Your first count will appear here.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF718078)),
                    ),
                  for (final record in _state.records)
                    Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: Color(0xFFDCE8E1)),
                      ),
                      child: ListTile(
                        title: AppText(
                          record['name'].toString(),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: AppText(
                          _recordDate(record),
                          style: const TextStyle(fontSize: 10),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppText(
                              '${record['count']}${record['target'] == null ? '' : '/${record['target']}'}${record['complete'] == true ? ' ✓' : ''}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: _green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete record'.tr(context),
                              icon: const Icon(Icons.delete_outline, size: 19),
                              onPressed: () =>
                                  _deleteRecords(id: record['id'].toString()),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  String _recordDate(Map<String, dynamic> record) {
    final date = DateTime.tryParse(record['date']?.toString() ?? '')?.toLocal();
    return date == null
        ? ''
        : '${date.day}/${date.month}/${date.year} · ${TimeOfDay.fromDateTime(date).format(context)}';
  }
}

class _BeadPainter extends CustomPainter {
  final double progress;
  _BeadPainter(this.progress);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    for (var i = 0; i < 33; i++) {
      final angle = -math.pi / 2 + i / 33 * math.pi * 2;
      final active = i < progress * 33;
      canvas.drawCircle(
        center +
            Offset(math.cos(angle), math.sin(angle)) * (size.width / 2 - 6),
        3.8,
        Paint()
          ..color = active ? const Color(0xFFB49658) : const Color(0xFFDCE8E1),
      );
    }
  }

  @override
  bool shouldRepaint(_BeadPainter old) => old.progress != progress;
}

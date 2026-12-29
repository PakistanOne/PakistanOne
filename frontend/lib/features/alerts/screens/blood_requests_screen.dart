import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import '../services/phone_contacts.dart';
import 'package:flutter/services.dart';
import 'package:pakistanone/features/health/services/health_service.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import '../services/alerts_api.dart';
import '../services/alerts_push.dart';

const _api = AlertsApi();
const _groups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
const _components = [
  'Unknown',
  'Whole blood',
  'Red cells',
  'Platelets',
  'Plasma',
];
const _red = Color(0xFFAD2532);
typedef _Data = Map<String, dynamic>;

Future<_Data> _request(String path, {String method = 'GET', _Data? body}) =>
    _api.request('/blood$path', {}, method: method, body: body);

String _date(BuildContext context, Object? value) {
  final date = DateTime.tryParse('$value')?.toLocal();
  if (date == null) return '—';
  final format = MaterialLocalizations.of(context);
  return '${format.formatMediumDate(date)}, ${format.formatTimeOfDay(TimeOfDay.fromDateTime(date))}';
}

void _message(BuildContext context, Object error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: AppText(error is AlertsApiException ? error.message : '$error'),
    ),
  );
}

Widget _page(String title, Widget body) => Scaffold(
  appBar: AppBar(
    title: AppText(title),
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
  ),
  body: SafeArea(child: body),
);

Widget _panel(BuildContext context, Widget child) => Card(
  color: Theme.of(context).colorScheme.primary.withValues(alpha: .07),
  elevation: 0,
  margin: const EdgeInsets.only(bottom: 12),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(18),
    side: BorderSide(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: .15),
    ),
  ),
  child: Padding(padding: const EdgeInsets.all(16), child: child),
);

class BloodRequestsScreen extends StatefulWidget {
  const BloodRequestsScreen({super.key});

  @override
  State<BloodRequestsScreen> createState() => _BloodRequestsScreenState();
}

class _BloodRequestsScreenState extends State<BloodRequestsScreen> {
  Future<void> _openShared() async {
    final id = await showDialog<String>(
      context: context,
      builder: (_) => const _ReferenceDialog(),
    );
    if (mounted && id != null) await _open(BloodRequestDetailsScreen(id: id));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AlertsPush.register(requestPermission: true);
    });
  }

  final _list = GlobalKey<_BloodListState>();
  bool _history = false;

  Future<void> _open(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    if (mounted) _list.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) => _page(
    'Blood Requests',
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: AppText('Active')),
                  ButtonSegment(value: true, label: AppText('History')),
                ],
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? AppColors.primary
                        : const Color(0xFFE2F3E9),
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? Colors.white
                        : AppColors.primary,
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                showSelectedIcon: false,
                selected: {_history},
                onSelectionChanged: (value) =>
                    setState(() => _history = value.first),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () => _open(const _BloodForm()),
                icon: const Icon(Icons.bloodtype_outlined),
                label: const AppText('Request Blood'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _BloodList(
            key: _list,
            scope: _history ? 'history' : 'active',
            filterable: true,
          ),
        ),
        const Divider(height: 1),
        SafeArea(
          top: false,
          child: Column(
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => _open(const _MyBloodRequests()),
                    icon: const Icon(Icons.person_outline),
                    label: const AppText('My Requests'),
                  ),
                  TextButton.icon(
                    onPressed: () => _open(const BloodDonorSettingsScreen()),
                    icon: const Icon(Icons.settings_outlined),
                    label: const AppText('Donor Settings'),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: _openShared,
                icon: const Icon(Icons.link, size: 18),
                label: const AppText('Received a request reference?'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MyBloodRequests extends StatelessWidget {
  const _MyBloodRequests();

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: _page(
      'My Blood Requests',
      const Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: 'My Requests'),
              Tab(text: 'My Responses'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _BloodList(scope: 'mine'),
                _BloodList(scope: 'responses'),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _BloodList extends StatefulWidget {
  const _BloodList({super.key, required this.scope, this.filterable = false});
  final String scope;
  final bool filterable;

  @override
  State<_BloodList> createState() => _BloodListState();
}

class _BloodListState extends State<_BloodList> with WidgetsBindingObserver {
  final _city = TextEditingController();
  final List<_Data> _rows = [];
  String _group = '';
  String? _next;
  Object? _error;
  bool _busy = true;
  int _loadId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    reload();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        ModalRoute.of(context)?.isCurrent == true) {
      reload();
    }
  }

  @override
  void didUpdateWidget(covariant _BloodList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scope != widget.scope) reload();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _city.dispose();
    super.dispose();
  }

  Future<void> reload({bool more = false}) async {
    final id = ++_loadId;
    setState(() {
      _busy = true;
      _error = null;
      if (!more) {
        _rows.clear();
        _next = null;
      }
    });
    try {
      final result = await _api.request('/blood/requests', {
        'scope': widget.scope,
        if (_group.isNotEmpty) 'group': _group,
        if (_city.text.trim().isNotEmpty) 'city': _city.text.trim(),
        if (more && _next != null) 'before': _next!,
      });
      if (!mounted || id != _loadId) return;
      setState(() {
        _rows.addAll((result['data'] as List).cast<_Data>());
        _next = result['next'] as String?;
      });
    } catch (error) {
      if (mounted && id == _loadId) setState(() => _error = error);
    } finally {
      if (mounted && id == _loadId) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (widget.filterable)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                widget.scope == 'history'
                    ? 'Find a closed request'
                    : 'Find blood requests',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const AppText(
                'Filter by blood group or the city where blood is needed.',
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Blood group',
                      ),
                      initialValue: _group,
                      isExpanded: true,
                      items: ['', ..._groups]
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: AppText(value.isEmpty ? 'All groups' : value),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _group = value ?? '');
                        reload();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _city,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => reload(),
                      decoration: InputDecoration(
                        labelText: 'Hospital city',
                        hintText: 'e.g. Abbottabad',
                        suffixIcon: IconButton(
                          onPressed: reload,
                          icon: const Icon(Icons.search),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      Expanded(
        child: RefreshIndicator(
          onRefresh: reload,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              if (_busy) const LinearProgressIndicator(),
              if (_error != null)
                TextButton(
                  onPressed: reload,
                  child: AppText(
                    _error is AlertsApiException
                        ? '${(_error as AlertsApiException).message} · Retry'
                        : 'Could not load requests. Retry',
                  ),
                ),
              if (!_busy && _error == null && _rows.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: AppText('No requests here yet.'),
                  ),
                ),
              for (final row in _rows)
                _panel(
                  context,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _RequestSummary(row: row),
                      TextButton.icon(
                        icon: const Icon(Icons.arrow_forward),
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => BloodRequestDetailsScreen(
                                id: row['id'] as String,
                              ),
                            ),
                          );
                          if (mounted) reload();
                        },
                        label: const AppText('View request'),
                      ),
                    ],
                  ),
                ),
              if (_next != null && !_busy)
                TextButton(
                  onPressed: () => reload(more: true),
                  child: const AppText('Load more'),
                ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _RequestSummary extends StatelessWidget {
  const _RequestSummary({required this.row, this.detailed = false});
  final bool detailed;
  final _Data row;

  @override
  Widget build(BuildContext context) {
    final status = row['status'] as String? ?? 'open';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Chip(
              avatar: const Icon(Icons.bloodtype_outlined, color: _red),
              label: AppText(
                '${row['group']}',
                style: const TextStyle(
                  color: _red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: const Color(0xFFFFE9EA),
            ),
            Chip(label: AppText(status[0].toUpperCase() + status.substring(1))),
          ],
        ),
        const SizedBox(height: 8),
        if (detailed) ...[
          _summaryLine(
            Icons.medical_services_outlined,
            'Blood component',
            '${row['component'] == 'Unknown' ? 'Unspecified' : row['component']}',
          ),
          const Divider(height: 18),
          _summaryLine(
            Icons.layers_outlined,
            'Units needed',
            '${row['units']}',
          ),
          const Divider(height: 18),
        ],
        _summaryLine(
          Icons.local_hospital_outlined,
          detailed ? 'Hospital or blood bank' : null,
          '${row['hospital']}',
        ),
        const SizedBox(height: 8),
        _summaryLine(
          Icons.location_on_outlined,
          detailed ? 'Location' : null,
          '${row['city']}',
        ),
        const SizedBox(height: 8),
        _summaryLine(
          Icons.calendar_today_outlined,
          'Needed by',
          _date(context, row['deadline']),
        ),
        if (row['closedAt'] != null)
          AppText('Closed ${_date(context, row['closedAt'])}'),
      ],
    );
  }
}

Widget _summaryLine(IconData icon, String? label, String value) => Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Icon(icon, size: 20, color: AppColors.primary),
    const SizedBox(width: 10),
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) AppText(label),
          AppText(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    ),
  ],
);

class _BloodForm extends StatefulWidget {
  const _BloodForm();

  @override
  State<_BloodForm> createState() => _BloodFormState();
}

class _BloodFormState extends State<_BloodForm> {
  final _key = GlobalKey<FormState>();
  final _hospital = TextEditingController();
  final _city = TextEditingController();
  final _hospitalFocus = FocusNode();
  final _cityFocus = FocusNode();
  List<HealthFacility>? _hospitals;

  static const _cities = [
    'Abbottabad',
    'Bahawalpur',
    'Bannu',
    'Chakwal',
    'Chiniot',
    'Dera Ghazi Khan',
    'Dera Ismail Khan',
    'Faisalabad',
    'Gilgit',
    'Gujranwala',
    'Gujrat',
    'Haripur',
    'Hyderabad',
    'Islamabad',
    'Jhelum',
    'Karachi',
    'Kasur',
    'Khuzdar',
    'Kohat',
    'Lahore',
    'Larkana',
    'Mansehra',
    'Mardan',
    'Mingora',
    'Mirpur',
    'Mirpur Khas',
    'Multan',
    'Muzaffarabad',
    'Nawabshah',
    'Nowshera',
    'Okara',
    'Peshawar',
    'Quetta',
    'Rahim Yar Khan',
    'Rawalpindi',
    'Sahiwal',
    'Sargodha',
    'Sheikhupura',
    'Sialkot',
    'Skardu',
    'Sukkur',
    'Swabi',
    'Taxila',
    'Turbat',
    'Vehari',
  ];

  Future<List<HealthFacility>> _hospitalOptions(TextEditingValue value) async {
    try {
      final hospitals = _hospitals ??= await HealthService.fetchHospitals();
      return _matchingOptions(
        hospitals,
        value.text,
        (hospital) => hospital.name,
      );
    } catch (_) {
      return [];
    }
  }

  List<T> _matchingOptions<T>(
    Iterable<T> values,
    String input,
    String Function(T) label,
  ) {
    final query = input.trim().toLowerCase();
    final matches = values
        .where((value) => label(value).toLowerCase().contains(query))
        .toList();
    matches.sort((a, b) {
      final left = label(a).toLowerCase();
      final right = label(b).toLowerCase();
      final priority = (left.startsWith(query) ? 0 : 1).compareTo(
        right.startsWith(query) ? 0 : 1,
      );
      return priority == 0 ? left.compareTo(right) : priority;
    });
    return matches;
  }

  final _units = TextEditingController(text: '1');
  final _contact = TextEditingController();
  final _note = TextEditingController();
  bool _dictatingNote = false;

  Future<void> _dictateNote() async {
    FocusScope.of(context).unfocus();
    setState(() => _dictatingNote = true);
    try {
      final spoken = await const MethodChannel(
        'pakistanone/alerts_speech',
      ).invokeMethod<String>('recognize');
      if (!mounted || spoken == null || spoken.trim().isEmpty) return;
      final text = [
        _note.text.trim(),
        spoken.trim(),
      ].where((part) => part.isNotEmpty).join(' ');
      if (text.length > 250) {
        _message(context, 'Shorten the note before adding more dictation.');
        return;
      }
      _note.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    } on PlatformException {
      if (mounted) {
        _message(
          context,
          'Speech recognition is unavailable. You can type the note.',
        );
      }
    } on MissingPluginException {
      if (mounted) {
        _message(
          context,
          'Speech recognition is unavailable. You can type the note.',
        );
      }
    } finally {
      if (mounted) setState(() => _dictatingNote = false);
    }
  }

  final _id = DateTime.now().microsecondsSinceEpoch.toString();
  String? _group;
  String _component = 'Unknown';
  DateTime? _deadline;

  @override
  void dispose() {
    _hospitalFocus.dispose();
    _cityFocus.dispose();
    for (final controller in [_hospital, _city, _units, _contact, _note]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 7)),
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _deadline ?? now.add(const Duration(hours: 2)),
      ),
    );
    if (!mounted || time == null) return;
    setState(
      () => _deadline = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _preview() async {
    if (!_key.currentState!.validate()) return;
    if (_deadline == null ||
        _deadline!.difference(DateTime.now()) < const Duration(minutes: 5)) {
      _message(context, 'Choose a deadline at least five minutes from now.');
      return;
    }
    final data = <String, dynamic>{
      'clientId': _id,
      'group': _group,
      'component': _component,
      'units': int.parse(_units.text.trim()),
      'hospital': _hospital.text.trim(),
      'city': _city.text.trim(),
      'deadline': _deadline!.toUtc().toIso8601String(),
      'contact': _contact.text.trim(),
      'note': _note.text.trim(),
    };
    final published = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => _PreviewRequest(data: data)),
    );
    if (mounted && published == true) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => _page(
    'Request Blood',
    Form(
      key: _key,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _panel(
            context,
            const AppText(
              'Enter the details provided by the hospital or blood bank. You can review everything before publishing.',
            ),
          ),
          _choice(
            'Hospital-requested blood group',
            _groups,
            _group,
            (v) => setState(() => _group = v),
          ),
          _choice(
            'Blood component',
            _components,
            _component,
            (v) => setState(() => _component = v!),
          ),
          _field(
            'Units needed',
            _units,
            limit: 2,
            keyboard: TextInputType.number,
            validate: (v) {
              final count = int.tryParse(v?.trim() ?? '');
              return count == null || count < 1 || count > 30
                  ? 'Enter 1–30 units.'
                  : null;
            },
          ),
          _typeAhead<HealthFacility>(
            label: 'Hospital or blood bank',
            hint: 'Start typing a hospital name',
            helper:
                'Choose a hospital from the Health directory or enter a name.',
            controller: _hospital,
            focus: _hospitalFocus,
            limit: 150,
            options: _hospitalOptions,
            name: (hospital) => hospital.name,
            subtitle: (hospital) => hospital.city,
            onSelected: (hospital) {
              if (hospital.city.trim().isNotEmpty) {
                _city.text = hospital.city.trim();
              }
              _hospitalFocus.unfocus();
            },
          ),
          _typeAhead<String>(
            label: 'Hospital city',
            hint: 'Start typing a city, e.g. Abbottabad',
            helper: 'Choose a city or type it if it’s missing.',
            controller: _city,
            focus: _cityFocus,
            limit: 80,
            options: (value) =>
                _matchingOptions(_cities, value.text, (city) => city),
            name: (city) => city,
            onSelected: (_) => _cityFocus.unfocus(),
          ),
          const AppText(
            'Needed by',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          OutlinedButton(
            onPressed: _pickDeadline,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(Icons.calendar_today_outlined, size: 19),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: AppText(
                    _deadline == null
                        ? 'Choose date and time'
                        : _date(context, _deadline!.toIso8601String()),
                    textAlign: TextAlign.center,
                  ),
                ),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Icon(Icons.expand_more, size: 20),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 6, bottom: 16),
            child: AppText('The request closes automatically at this time.'),
          ),
          _field(
            'Your contact method (optional)',
            _contact,
            limit: 120,
            optional: true,
            helper: 'Shared privately with people who offer to help.',
            suffixIcon: _contactPicker(context, _contact),
          ),
          _field(
            'Coordination note (optional)',
            _note,
            limit: 250,
            optional: true,
            helper: 'Leave out patient names and private medical information.',
            suffixIcon: IconButton(
              tooltip: _dictatingNote
                  ? 'Listening'
                  : 'Dictate coordination note',
              onPressed: _dictatingNote ? null : _dictateNote,
              icon: const Icon(Icons.mic_none_rounded),
            ),
          ),
          FilledButton(
            onPressed: _preview,
            child: const AppText('Preview request'),
          ),
        ],
      ),
    ),
  );
}

Widget _typeAhead<T extends Object>({
  required String label,
  required String hint,
  required String helper,
  required TextEditingController controller,
  required FocusNode focus,
  required int limit,
  required AutocompleteOptionsBuilder<T> options,
  required String Function(T) name,
  required ValueChanged<T> onSelected,
  String Function(T)? subtitle,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: LayoutBuilder(
    builder: (context, constraints) => RawAutocomplete<T>(
      textEditingController: controller,
      focusNode: focus,
      displayStringForOption: name,
      optionsBuilder: options,
      onSelected: onSelected,
      optionsViewOpenDirection: OptionsViewOpenDirection.up,
      fieldViewBuilder: (context, text, node, submit) => TextFormField(
        controller: text,
        focusNode: node,
        maxLength: limit,
        onFieldSubmitted: (_) => submit(),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helper,
          helperMaxLines: 2,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.search),
          counterText: '',
        ),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Required' : null,
      ),
      optionsViewBuilder: (context, select, values) {
        final entries = values.toList();
        return Align(
          alignment: Alignment.bottomLeft,
          child: SizedBox(
            width: constraints.maxWidth,
            child: Material(
              elevation: 5,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 225),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final detail = subtitle?.call(entry);
                    return ListTile(
                      dense: true,
                      selected:
                          AutocompleteHighlightedOption.of(context) == index,
                      title: AppText(name(entry)),
                      subtitle: detail == null || detail.isEmpty
                          ? null
                          : AppText(detail),
                      onTap: () => select(entry),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    ),
  ),
);

Widget _field(
  String label,
  TextEditingController controller, {
  required int limit,
  bool optional = false,
  String? helper,
  TextInputType? keyboard,
  Widget? suffixIcon,
  String? Function(String?)? validate,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: TextFormField(
    controller: controller,
    maxLength: limit,
    keyboardType: keyboard,
    decoration: InputDecoration(
      labelText: label,
      counterText: '',
      suffixIcon: suffixIcon,
      helperText: helper,
      helperMaxLines: 2,
      border: const OutlineInputBorder(),
    ),
    validator:
        validate ??
        (value) =>
            !optional && (value?.trim().isEmpty ?? true) ? 'Required' : null,
  ),
);

Widget _choice(
  String label,
  List<String> values,
  String? selected,
  ValueChanged<String?> changed,
) => Padding(
  padding: const EdgeInsets.only(bottom: 14),
  child: DropdownButtonFormField<String>(
    initialValue: selected,
    isExpanded: true,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    items: values
        .map(
          (value) => DropdownMenuItem(
            value: value,
            child: AppText(value.isEmpty ? 'I don’t know' : value),
          ),
        )
        .toList(),
    onChanged: changed,
    validator: (value) => value == null ? 'Choose an option' : null,
  ),
);

class _PreviewRequest extends StatefulWidget {
  const _PreviewRequest({required this.data});
  final _Data data;
  @override
  State<_PreviewRequest> createState() => _PreviewRequestState();
}

class _PreviewRequestState extends State<_PreviewRequest> {
  bool _busy = false;
  Future<void> _publish() async {
    setState(() => _busy = true);
    try {
      final result = await _request(
        '/requests',
        method: 'POST',
        body: widget.data,
      );
      if (!mounted) return;
      final row = result['data'] as _Data;
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => BloodRequestDetailsScreen(id: row['id'] as String),
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) _message(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _page(
    'Preview Request',
    ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _panel(context, _RequestSummary(row: widget.data, detailed: true)),
        if (widget.data['note'] != '')
          _panel(context, AppText('${widget.data['note']}')),
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: AppText(
            'People can see your request after you publish it. Users with app notifications enabled may receive an alert. The blood bank confirms donor suitability.',
          ),
        ),
        FilledButton(
          onPressed: _busy ? null : _publish,
          child: AppText(_busy ? 'Publishing…' : 'Publish request'),
        ),
        OutlinedButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const AppText('Edit details'),
        ),
      ],
    ),
  );
}

class BloodRequestDetailsScreen extends StatefulWidget {
  const BloodRequestDetailsScreen({super.key, required this.id});
  final String id;

  @override
  State<BloodRequestDetailsScreen> createState() =>
      _BloodRequestDetailsScreenState();
}

class _BloodRequestDetailsScreenState extends State<BloodRequestDetailsScreen> {
  late Future<_Data> _details = _fetch();
  bool _busy = false;
  String get _path => '/requests/${widget.id}';

  Future<_Data> _fetch() async => (await _request(_path))['data'] as _Data;
  Future<void> _refresh() async {
    setState(() {
      _details = _fetch();
    });
    try {
      await _details;
    } catch (_) {
      /* Rendered by FutureBuilder. */
    }
  }

  Future<void> _change(String operation, {String? responder}) async {
    if (operation != 'contacted') {
      final label = switch (operation) {
        'fulfilled' => 'Mark fulfilled',
        'cancelled' => 'Cancel request',
        _ => 'Send community share alert',
      };
      final confirm = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: AppText(label),
          content: AppText(
            operation == 'escalate'
                ? 'Notify opted-in users in the hospital’s city once.'
                : 'This closes the request and prevents new offers.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const AppText('Back'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: AppText(label),
            ),
          ],
        ),
      );
      if (!mounted || confirm != true) return;
    }
    await _run(
      () => _request(
        _path,
        method: 'PATCH',
        body: {
          'operation': operation,
          if (responder != null) 'responder': responder,
        },
      ),
    );
  }

  Future<void> _offer() async {
    final contact = await showDialog<String>(
      context: context,
      builder: (_) => const _OfferDialog(),
    );
    if (!mounted || contact == null) return;
    await _run(
      () =>
          _request('$_path/offer', method: 'POST', body: {'contact': contact}),
    );
  }

  Future<void> _run(Future<_Data> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) _message(context, error);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    await _refresh();
  }

  Future<void> _share() async {
    try {
      final row = await _fetch();
      if (!mounted) return;
      if (row['status'] != 'open') {
        await _refresh();
        return;
      }
      final share = (await _request('$_path/share'))['data'] as _Data;
      if (!mounted) return;
      final text =
          'Blood request: ${row['group']} · ${row['units']} unit(s)\n'
          '${row['hospital']}, ${row['city']}\nNeeded by ${_date(context, row['deadline'])}\n'
          'Open PakistanOne → Donate Blood → Received a request reference?\n'
          'Reference: ${share['reference']}'
          '${share['link'] == null ? '' : '\n${share['link']}'}';
      await const MethodChannel(
        'pakistanone/alerts_share',
      ).invokeMethod<void>('shareText', text);
    } catch (error) {
      if (mounted) _message(context, error);
    }
  }

  @override
  Widget build(BuildContext context) => _page(
    'Request Details',
    FutureBuilder<_Data>(
      future: _details,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          final error = snapshot.error;
          if (error is AlertsApiException && error.statusCode == 404) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppText('This blood request is no longer available.'),
                    TextButton(
                      onPressed: () => Navigator.pushReplacement<void, void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BloodRequestsScreen(),
                        ),
                      ),
                      child: const AppText('View blood requests'),
                    ),
                  ],
                ),
              ),
            );
          }
          return Center(
            child: TextButton(
              onPressed: _refresh,
              child: AppText(
                error is AlertsApiException
                    ? '${error.message} · Retry'
                    : 'Could not load request. Retry',
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final row = snapshot.data!;
        final open = row['status'] == 'open';
        final own = row['own'] == true;
        final offers = (row['offers'] as List? ?? []).cast<_Data>();
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _panel(context, _RequestSummary(row: row, detailed: true)),
              if ((row['note'] as String? ?? '').isNotEmpty)
                _panel(context, AppText(row['note'] as String)),
              if (!open)
                _panel(
                  context,
                  const AppText(
                    'This request is closed. New offers and sharing are disabled.',
                  ),
                ),
              if ((row['requesterContact'] as String? ?? '').isNotEmpty)
                _panel(
                  context,
                  SelectableText(
                    'Requester contact: ${row['requesterContact']}',
                  ),
                ),
              if (open && !own) ...[
                const AppText(
                  'The blood bank confirms donor eligibility and compatibility.',
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _busy || row['responded'] == true ? null : _offer,
                  child: AppText(
                    row['responded'] == true
                        ? 'Offer sent'
                        : 'I may be able to donate',
                  ),
                ),
              ],
              if (open)
                OutlinedButton.icon(
                  onPressed: _busy ? null : _share,
                  icon: const Icon(Icons.share_outlined),
                  label: const AppText('Share request'),
                ),
              if (own) ...[
                if ((row['contact'] as String? ?? '').isNotEmpty)
                  AppText('Your contact method: ${row['contact']}'),
                const SizedBox(height: 12),
                AppText(
                  '${offers.length} offers to help',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final offer in offers)
                  _panel(
                    context,
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.person_outline),
                      title: SelectableText('${offer['contact']}'),
                      subtitle: AppText(_date(context, offer['offeredAt'])),
                      trailing: offer['contacted'] == true
                          ? const Chip(label: AppText('Contacted'))
                          : open
                          ? TextButton(
                              onPressed: _busy
                                  ? null
                                  : () => _change(
                                      'contacted',
                                      responder: offer['id'] as String,
                                    ),
                              child: const AppText('Mark contacted'),
                            )
                          : null,
                    ),
                  ),
                if (open) ...[
                  FilledButton(
                    onPressed: _busy ? null : () => _change('fulfilled'),
                    child: const AppText('Mark fulfilled'),
                  ),
                  OutlinedButton(
                    onPressed: _busy ? null : () => _change('cancelled'),
                    child: const AppText('Cancel request'),
                  ),
                  if (row['canEscalate'] == true)
                    OutlinedButton.icon(
                      onPressed: _busy ? null : () => _change('escalate'),
                      icon: const Icon(Icons.campaign_outlined),
                      label: const AppText('Send community share alert'),
                    ),
                ],
              ],
            ],
          ),
        );
      },
    ),
  );
}

class _OfferDialog extends StatefulWidget {
  const _OfferDialog();
  @override
  State<_OfferDialog> createState() => _OfferDialogState();
}

Widget? _contactPicker(BuildContext context, TextEditingController controller) {
  if (!PhoneContacts.available) return null;
  return IconButton(
    tooltip: 'Choose from phone contacts',
    icon: const Icon(Icons.contacts_outlined),
    onPressed: () async {
      try {
        final picked = await PhoneContacts.pick();
        if (context.mounted && picked != null) controller.text = picked.phone;
      } on PlatformException {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: AppText('Could not open phone contacts. Enter a number manually.')),
          );
        }
      }
    },
  );
}

class _OfferDialogState extends State<_OfferDialog> {
  final _contact = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _contact.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const AppText('Offer to donate'),
    content: Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppText(
              'Your contact method is shared with the requester. The blood bank decides whether you can donate.',
            ),
            const SizedBox(height: 12),
            _field(
              'Phone or contact method',
              _contact,
              limit: 120,
              suffixIcon: _contactPicker(context, _contact),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const AppText('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(context, _contact.text.trim());
          }
        },
        child: const AppText('Send offer'),
      ),
    ],
  );
}

class BloodDonorSettingsScreen extends StatefulWidget {
  const BloodDonorSettingsScreen({super.key});
  @override
  State<BloodDonorSettingsScreen> createState() => _DonorSettingsState();
}

class _DonorSettingsState extends State<BloodDonorSettingsScreen> {
  final _city = TextEditingController();
  String _group = '';
  bool _available = false;
  bool _donor = false;
  bool _share = false;
  bool _busy = false;
  late Future<void> _load = _read();

  Future<void> _read() async {
    final data = (await _request('/profile'))['data'] as _Data;
    if (!mounted) return;
    _city.text = data['city'] as String? ?? '';
    _group = data['group'] as String? ?? '';
    _available = data['available'] == true;
    _donor = data['donorAlerts'] == true;
    _share = data['shareAlerts'] == true;
  }

  @override
  void dispose() {
    _city.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await _request(
        '/profile',
        method: 'PUT',
        body: {
          'city': _city.text.trim(),
          'group': _group,
          'available': _available,
          'donorAlerts': _donor,
          'shareAlerts': _share,
        },
      );
      final receive =
          !_donor && !_share ||
          await AlertsPush.register(requestPermission: true);
      if (!mounted) return;
      _message(
        context,
        receive
            ? 'Donor settings saved.'
            : 'Settings saved. This device could not register for push notifications.',
      );
    } catch (error) {
      if (mounted) _message(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _page(
    'Donor Settings',
    FutureBuilder<void>(
      future: _load,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(() {
                _load = _read();
              }),
              child: const AppText('Could not load settings. Retry'),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppText(
              'Choose what you share',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const AppText(
              'Set your blood group, city, and the alerts you want to receive.',
            ),
            const SizedBox(height: 12),
            _panel(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _choice(
                    'Blood group',
                    ['', ..._groups],
                    _group,
                    (v) => setState(() => _group = v ?? ''),
                  ),
                  if (_group.isNotEmpty)
                    const AppText('Self-entered · Unverified'),
                  const SizedBox(height: 12),
                  _field('Preferred city', _city, limit: 80, optional: true),
                ],
              ),
            ),
            _panel(
              context,
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const AppText('Available to donate'),
                subtitle: const AppText(
                  'Turn off when you want to pause donor matching.',
                ),
                value: _available,
                onChanged: (v) => setState(() => _available = v),
              ),
            ),
            _panel(
              context,
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const AppText('Potential donor alerts'),
                subtitle: const AppText(
                  'Receive requests for your selected blood group.',
                ),
                value: _donor,
                onChanged: (v) => setState(() => _donor = v),
              ),
            ),
            _panel(
              context,
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const AppText('Community share alerts'),
                subtitle: const AppText(
                  'Help spread requests in your preferred city.',
                ),
                value: _share,
                onChanged: (v) => setState(() => _share = v),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: AppText(_busy ? 'Saving…' : 'Save settings'),
            ),
          ],
        );
      },
    ),
  );
}

class _ReferenceDialog extends StatefulWidget {
  const _ReferenceDialog();

  @override
  State<_ReferenceDialog> createState() => _ReferenceDialogState();
}

class _ReferenceDialogState extends State<_ReferenceDialog> {
  final _form = GlobalKey<FormState>();
  final _reference = TextEditingController();

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const AppText('Open a shared request'),
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppText(
            'If someone sent you a blood request, paste the reference from their message to view it.',
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _reference,
            decoration: const InputDecoration(labelText: 'Request reference'),
            validator: (value) =>
                RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(value?.trim() ?? '')
                ? null
                : 'Enter the reference from the shared message.',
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
          if (_form.currentState!.validate()) {
            Navigator.pop(context, _reference.text.trim());
          }
        },
        child: const AppText('Open'),
      ),
    ],
  );
}

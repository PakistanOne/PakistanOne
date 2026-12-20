import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/alerts/models/community_alert.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/widgets/alert_category.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

const _categories = <String, String>{
  'accident': 'Accident',
  'road-closure': 'Road Closure',
  'weather': 'Weather',
  'safety': 'Safety Threat',
  'suspicious-activity': 'Suspicious Activity',
  'fire': 'Fire / Hazard',
  'medical': 'Medical Emergency',
  'harassment': 'Harassment',
  'theft': 'Theft / Crime',
  'community': 'Community Announcement',
  'other': 'Other',
  'missing-person': 'Missing Person',
  'missing-child': 'Missing Child',
  'lost-item': 'Lost Item',
  'found-item': 'Found Item',
};
const _responseCategories = {
  'missing-person',
  'missing-child',
  'lost-item',
  'found-item',
};
const _incidentCategories = {
  'safety',
  'accident',
  'fire',
  'medical',
  'harassment',
  'theft',
  'suspicious-activity',
  'other',
};

class AlertCreateScreen extends StatefulWidget {
  const AlertCreateScreen({
    super.key,
    this.viewer,
    this.openAnnouncement = false,
  });
  final LatLng? viewer;
  final bool openAnnouncement;

  @override
  State<AlertCreateScreen> createState() => _AlertCreateScreenState();
}

class _AlertCreateScreenState extends State<AlertCreateScreen> {
  static const _speech = MethodChannel('pakistanone/alerts_speech');
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _place = TextEditingController();
  final _picker = ImagePicker();
  final _files = <XFile>[];
  String? _kind, _category, _key, _fingerprint, _error;
  String _audience = 'nearby';
  double _radius = 10;
  LatLng? _point;
  bool _anonymous = false,
      _review = false,
      _submitting = false,
      _usingDevice = false;
  Map<String, dynamic>? _submitted;

  @override
  void initState() {
    super.initState();
    if (widget.openAnnouncement) _kind = 'information';
  }

  Iterable<MapEntry<String, String>> get _options => _categories.entries.where(
    (c) => _kind == 'incident'
        ? _incidentCategories.contains(c.key)
        : _responseCategories.contains(c.key) == (_kind == 'response'),
  );

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _place.dispose();
    super.dispose();
  }

  void _open(String kind, [String? category]) => setState(() {
    _kind = kind;
    _category = category;
  });

  void _say(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(message)));
    }
  }

  Future<void> _dictate() => _deviceAction(() async {
    final words = await _speech.invokeMethod<String>('recognize');
    if (!mounted || words == null || words.trim().isEmpty) return;
    final previous = _description.text.trimRight();
    final combined = previous.isEmpty
        ? words.trim()
        : '$previous ${words.trim()}';
    final clipped = combined.length <= 500
        ? combined
        : combined.substring(
            0,
            combined.codeUnitAt(499) >= 0xD800 &&
                    combined.codeUnitAt(499) <= 0xDBFF
                ? 499
                : 500,
          );
    _description.value = TextEditingValue(
      text: clipped,
      selection: TextSelection.collapsed(offset: clipped.length),
    );
  }, 'Speech-to-text is unavailable. You can type your description.');

  Future<void> _deviceAction(
    Future<void> Function() action,
    String fallback,
  ) async {
    if (_usingDevice) return;
    setState(() => _usingDevice = true);
    try {
      await action();
    } on AlertsApiException catch (error) {
      _say(error.message);
    } catch (_) {
      _say(fallback);
    } finally {
      if (mounted) setState(() => _usingDevice = false);
    }
  }

  Future<void> _pick(ImageSource source, {bool video = false}) => _deviceAction(
    () async {
      if (_files.length >= 4) return;
      final file = video
          ? await _picker.pickVideo(
              source: source,
              maxDuration: const Duration(seconds: 30),
            )
          : await _picker.pickImage(source: source, imageQuality: 85);
      if (file == null || !mounted) return;
      await validateEvidence(file);
      if (!mounted) return;
      setState(() => _files.add(file));
    },
    source == ImageSource.camera
        ? 'Camera unavailable. Check permissions or choose a file from the gallery.'
        : 'Could not open the gallery. Check permissions or try again.',
  );

  Future<void> _gps() => _deviceAction(() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AlertsApiException(
        'Location is off. Choose a point on the map.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.always &&
        permission != LocationPermission.whileInUse) {
      throw const AlertsApiException(
        'Location permission is unavailable. Choose a point on the map.',
      );
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        timeLimit: Duration(seconds: 12),
      ),
    );
    if (mounted) {
      setState(() => _point = LatLng(position.latitude, position.longitude));
    }
  }, 'Could not get your location. Choose a point on the map.');

  Future<void> _pickPoint() async {
    LatLng? chosen = _point;
    final result = await showDialog<LatLng>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const AppText('Tap the map to set a location'),
          content: SizedBox(
            width: 440,
            height: 280,
            child: maps.GoogleMap(
              initialCameraPosition: maps.CameraPosition(
                target: maps.LatLng(
                  (_point ?? widget.viewer ?? const LatLng(34.1688, 73.2215))
                      .latitude,
                  (_point ?? widget.viewer ?? const LatLng(34.1688, 73.2215))
                      .longitude,
                ),
                zoom: 13,
              ),
              onTap: (point) => update(
                () => chosen = LatLng(point.latitude, point.longitude),
              ),
              zoomControlsEnabled: false,
              markers: {
                if (chosen case final point?)
                  maps.Marker(
                    markerId: const maps.MarkerId('selected-location'),
                    position: maps.LatLng(point.latitude, point.longitude),
                    icon: maps.BitmapDescriptor.defaultMarkerWithHue(
                      maps.BitmapDescriptor.hueGreen,
                    ),
                  ),
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const AppText('Cancel'),
            ),
            FilledButton(
              onPressed: chosen == null
                  ? null
                  : () => Navigator.pop(context, chosen),
              child: const AppText('Use this point'),
            ),
          ],
        ),
      ),
    );
    if (mounted && result != null) setState(() => _point = result);
  }

  void _next() {
    if (!(_form.currentState?.validate() ?? false)) return;
    if ((_category == 'missing-person' || _category == 'missing-child') &&
        _point == null) {
      _say(
        'Add the last known location so people can find this alert on the map.',
      );
      return;
    }
    if (_category == null ||
        ((_kind == 'incident' || _audience == 'nearby') && _point == null)) {
      _say(
        _category == null
            ? 'Choose a category.'
            : 'Add a location for this report or nearby audience.',
      );
      return;
    }
    if (_place.text.trim().length > 160) {
      _say('Keep the location label within 160 characters.');
      return;
    }
    setState(() {
      _review = true;
      _error = null;
    });
  }

  String _coordinates(LatLng point) =>
      '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';

  Future<void> _submit() async {
    if (_submitting) return;
    final point = _point;
    final payload = <String, dynamic>{
      'kind': _kind,
      'category': _category,
      'title': _title.text.trim(),
      'description': _description.text.trim(),
      'audience': _audience,
      'anonymous': _anonymous,
      if (point != null)
        'location': {
          'latitude': point.latitude,
          'longitude': point.longitude,
          if (_place.text.trim().isNotEmpty) 'label': _place.text.trim(),
          if (_audience == 'nearby') 'radiusKm': _radius,
        },
    };
    final fingerprint = jsonEncode([
      payload,
      _files.map((file) => file.path).toList(),
    ]);
    if (_fingerprint != fingerprint) {
      final random = Random.secure();
      _key = List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      _fingerprint = fingerprint;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final result = await const AlertsApi().submit(
        payload,
        List.of(_files),
        _key!,
      );
      if (mounted) setState(() => _submitted = result);
    } catch (error) {
      if (mounted) setState(() => _error = alertsError(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _section(String title, List<Widget> children) => Container(
    decoration: _panel(),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    ),
  );

  Widget _shortcuts() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _section('Quick Actions', [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (kind, category, label) in const [
              ('information', 'accident', 'Accident Alert'),
              ('response', 'missing-person', 'Missing Person'),
              ('incident', 'safety', 'Safety Alert'),
              ('information', 'weather', 'Weather Alert'),
              ('information', 'community', 'Community Announcement'),
              ('information', 'other', 'Other Alert'),
            ])
              FilledButton.tonalIcon(
                onPressed: () => _open(kind, category),
                icon: Icon(alertCategoryIcon(category)),
                label: AppText(label),
              ),
          ],
        ),
      ]),
      ListTile(
        leading: const Icon(Icons.flag_outlined),
        title: const AppText('Create Report'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _open('incident'),
      ),
      ListTile(
        leading: const Icon(Icons.campaign_outlined),
        title: const AppText('Create Announcement'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _open('information'),
      ),
    ],
  );

  static const _green = Color(0xFF006B3C);
  static const _mint = Color(0xFFEAF7F0);
  static const _pageLight = Color(0xFFF7FAF8);
  static const _pageDark = Color(0xFF0F1F1A);

  ColorScheme get _colors => Theme.of(context).colorScheme;
  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _tileAccent => _dark ? const Color(0xFFBDE8D1) : _green;

  BoxDecoration _panel({bool selected = false, bool tile = false}) =>
      BoxDecoration(
        color: selected || tile
            ? (_dark
                  ? _tileAccent.withValues(alpha: selected ? .20 : .10)
                  : selected
                  ? const Color(0xFFD9F0E3)
                  : _mint)
            : _colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? _tileAccent : _tileAccent.withValues(alpha: .16),
        ),
      );

  Widget _iconBadge(IconData icon) => Container(
    padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .76),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(icon, color: _green, size: 19),
  );

  Widget _heading(String title) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: AppText(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    ),
  );

  Widget _hero() => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/dashboard/pakistan_civic.png',
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF003D28),
                  _green.withValues(alpha: .22),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 32, 18, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.campaign_outlined, color: Color(0xFFBDE8D1)),
              const SizedBox(height: 9),
              AppText(
                _kind == 'incident'
                    ? 'Report an incident'
                    : 'Create an Announcement',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              AppText(
                _kind == 'incident'
                    ? 'Share what happened and where.'
                    : 'Share important information or ask your community for help.',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _choice(
    String title,
    String subtitle,
    IconData icon, {
    required bool selected,
    required VoidCallback onTap,
  }) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Semantics(
        selected: selected,
        child: Ink(
          decoration: _panel(selected: selected, tile: true),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _iconBadge(icon),
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selected
                        ? _tileAccent
                        : _tileAccent.withValues(alpha: .5),
                    size: 18,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AppText(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              AppText(
                subtitle,
                style: TextStyle(fontSize: 12, color: _colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _choices(Widget first, Widget second) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: first),
        const SizedBox(width: 10),
        Expanded(child: second),
      ],
    ),
  );

  Widget _tiles(List<Widget> tiles, {bool media = false}) => LayoutBuilder(
    builder: (context, constraints) {
      final scaledFont = MediaQuery.textScalerOf(context).scale(12);
      final columns = constraints.maxWidth >= 304 && scaledFont <= 16
          ? (media ? 4 : 3)
          : 2;
      final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
      final height = 37 + scaledFont * 2.4;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final tile in tiles)
            SizedBox(width: width, height: height, child: tile),
        ],
      );
    },
  );

  Widget _tileLabel(String label) => LayoutBuilder(
    builder: (context, constraints) {
      final baseStyle = DefaultTextStyle.of(
        context,
      ).style.copyWith(fontSize: 12, height: 1.2, fontWeight: FontWeight.w600);
      final painter = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 2,
      );
      final words = label.split(' ');
      var fontSize = 12.0;
      for (; fontSize > 8.5; fontSize -= .5) {
        final style = baseStyle.copyWith(fontSize: fontSize);
        final wordsFit = words.every((word) {
          painter.text = TextSpan(text: word, style: style);
          painter.layout();
          return painter.width <= constraints.maxWidth;
        });
        painter.text = TextSpan(text: label, style: style);
        painter.layout(maxWidth: constraints.maxWidth);
        if (wordsFit && !painter.didExceedMaxLines) break;
      }
      painter.dispose();
      return AppText(
        label,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: baseStyle.copyWith(fontSize: fontSize),
      );
    },
  );

  Widget _tile(
    String label,
    IconData icon,
    VoidCallback? onTap, {
    bool selected = false,
    String? semanticsLabel,
  }) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Semantics(
        selected: selected,
        label: semanticsLabel,
        child: Ink(
          decoration: _panel(selected: selected, tile: true),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: onTap == null
                    ? _tileAccent.withValues(alpha: .45)
                    : _tileAccent,
                size: 20,
              ),
              const SizedBox(height: 4),
              ExcludeSemantics(
                excluding: semanticsLabel != null,
                child: _tileLabel(label),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  InputDecoration _field(String label, {String? hint}) => InputDecoration(
    labelText: label.tr(context),
    hintText: hint?.tr(context),
    filled: true,
    fillColor: _colors.surface,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: _tileAccent.withValues(alpha: .20)),
    ),
  );

  Widget _primaryButton(String label, VoidCallback? action) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: _green,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(48),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
    ),
    onPressed: action,
    child: AppText(label),
  );

  Future<void> _locationOptions() async {
    final option = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.my_location),
              title: const AppText('Use current location'),
              onTap: () => Navigator.pop(context, 'gps'),
            ),
            ListTile(
              leading: const Icon(Icons.map_outlined),
              title: const AppText('Choose on map'),
              onTap: () => Navigator.pop(context, 'map'),
            ),
            if (_point != null)
              ListTile(
                leading: const Icon(Icons.location_off_outlined),
                title: const AppText('Remove location'),
                onTap: () => Navigator.pop(context, 'remove'),
              ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (option) {
      case 'gps':
        await _gps();
      case 'map':
        await _pickPoint();
      case 'remove':
        setState(() => _point = null);
    }
  }

  Widget _edit() {
    final isIncident = _kind == 'incident';
    final canAttach = !_usingDevice && _files.length < 4;
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        children: [
          _hero(),
          if (!isIncident) ...[
            _heading('1. Select Announcement Type'),
            _choices(
              _choice(
                'Information Based',
                'Share warnings, road closures or updates.',
                Icons.campaign_rounded,
                selected: _kind == 'information',
                onTap: () {
                  if (_kind != 'information') _open('information');
                },
              ),
              _choice(
                'Response Based',
                'Ask for help with missing people or lost and found items.',
                Icons.groups_rounded,
                selected: _kind == 'response',
                onTap: () {
                  if (_kind != 'response') _open('response');
                },
              ),
            ),
          ],
          _heading(
            isIncident ? '1. Select Incident Type' : '2. Select Category',
          ),
          _tiles([
            for (final entry in _options)
              _tile(
                entry.key == 'community' ? 'Community Update' : entry.value,
                alertCategoryIcon(entry.key),
                () => setState(() => _category = entry.key),
                selected: _category == entry.key,
                semanticsLabel: entry.key == 'community' ? entry.value : null,
              ),
          ]),
          _heading(isIncident ? '2. Add Details' : '3. Add Details'),
          TextFormField(
            controller: _title,
            decoration: _field(
              'Title',
              hint: 'Road accident near Supply Chowk',
            ),
            maxLength: 120,
            validator: (value) {
              final length = value?.trim().length ?? 0;
              return length > 0 && length <= 120
                  ? null
                  : 'Enter a title up to 120 characters.';
            },
          ),
          TextFormField(
            controller: _description,
            decoration: _field('Description', hint: 'Describe what happened'),
            minLines: 3,
            maxLines: 5,
            maxLength: 500,
            validator: (value) {
              final length = value?.trim().length ?? 0;
              return length > 0 && length <= 500
                  ? null
                  : 'Enter a description up to 500 characters.';
            },
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: _usingDevice ? null : _dictate,
              icon: Icon(Icons.mic_none_rounded, color: _tileAccent, size: 20),
              label: AppText(
                'Dictate description',
                style: TextStyle(color: _usingDevice ? null : _tileAccent),
              ),
            ),
          ),
          _heading(isIncident ? '3. Add Location' : '4. Add Location'),
          Container(
            decoration: _panel(),
            child: ListTile(
              leading: _iconBadge(Icons.location_on_rounded),
              title: AppText(
                _point == null ? 'No location selected' : 'Selected location',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              subtitle: _point == null
                  ? null
                  : AppText(
                      _coordinates(_point!),
                      style: const TextStyle(fontSize: 12),
                    ),
              trailing: TextButton(
                onPressed: _usingDevice ? null : _locationOptions,
                child: AppText(_point == null ? 'Add' : 'Change'),
              ),
            ),
          ),
          if (_point != null) ...[
            const SizedBox(height: 8),
            TextFormField(
              controller: _place,
              maxLength: 160,
              decoration: _field('Location label (optional)'),
            ),
          ],
          _heading(
            isIncident ? '4. Add Media (Optional)' : '5. Add Media (Optional)',
          ),
          _tiles([
            _tile(
              'Add Photo',
              Icons.photo_library_outlined,
              canAttach ? () => _pick(ImageSource.gallery) : null,
            ),
            _tile(
              'Take Photo',
              Icons.photo_camera_outlined,
              canAttach ? () => _pick(ImageSource.camera) : null,
            ),
            _tile(
              'Add Video',
              Icons.video_library_outlined,
              canAttach ? () => _pick(ImageSource.gallery, video: true) : null,
            ),
            _tile(
              'Take Video',
              Icons.videocam_outlined,
              canAttach ? () => _pick(ImageSource.camera, video: true) : null,
            ),
          ], media: true),
          for (final file in _files)
            ListTile(
              dense: true,
              leading: Icon(
                evidenceMime(file)?.startsWith('video/') == true
                    ? Icons.videocam_outlined
                    : Icons.image_outlined,
              ),
              title: AppText(file.name),
              trailing: IconButton(
                tooltip: 'Remove attachment'.tr(context),
                onPressed: _usingDevice
                    ? null
                    : () => setState(() => _files.remove(file)),
                icon: const Icon(Icons.close),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: AppText(
              '${_files.length}/4 attachments · 20 MiB each',
              style: TextStyle(color: _colors.onSurfaceVariant, fontSize: 12),
            ),
          ),
          _heading(isIncident ? '5. Set Audience' : '6. Set Audience'),
          _choices(
            _choice(
              'Nearby Users',
              'People within the selected area',
              Icons.my_location,
              selected: _audience == 'nearby',
              onTap: () => setState(() => _audience = 'nearby'),
            ),
            _choice(
              'All Users',
              'Share with everyone',
              Icons.groups_rounded,
              selected: _audience == 'everyone',
              onTap: () => setState(() => _audience = 'everyone'),
            ),
          ),
          if (_audience == 'nearby') ...[
            const SizedBox(height: 8),
            AppText(
              'Within ${_radius.round()} km of the selected point',
              style: const TextStyle(fontSize: 12),
            ),
            Slider(
              activeColor: _green,
              value: _radius,
              min: 1,
              max: 100,
              divisions: 99,
              label: '${_radius.round()} km',
              onChanged: (value) => setState(() => _radius = value),
            ),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _anonymous,
            onChanged: (value) => setState(() => _anonymous = value),
            title: const AppText(
              'Share anonymously',
              style: TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(height: 8),
          _primaryButton('Next: review', _usingDevice ? null : _next),
        ],
      ),
    );
  }

  Widget _reviewPage() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _section('Review Details', [
        AppText(_categories[_category] ?? ''),
        AppText(_title.text, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        AppText(_description.text),
        if (_point != null)
          AppText(
            _place.text.trim().isEmpty
                ? _coordinates(_point!)
                : _place.text.trim(),
          ),
        AppText(
          _audience == 'nearby'
              ? 'Nearby users within ${_radius.round()} km'
              : 'Everyone',
        ),
        AppText('${_files.length} attachments'),
        if (_anonymous) const AppText('Anonymous display'),
      ]),
      const ListTile(
        leading: Icon(Icons.fact_check_outlined),
        title: AppText(
          'Your alert goes live for the selected audience after the details and attachments are checked.',
        ),
      ),
      if (_error != null)
        ListTile(
          title: AppText(_error!),
          subtitle: const AppText('Your draft is available to edit or retry.'),
        ),
      if (_submitting) const LinearProgressIndicator(),
      _primaryButton(
        _error == null ? 'Publish alert' : 'Retry publishing',
        _submitting ? null : _submit,
      ),
      TextButton(
        onPressed: _submitting ? null : () => setState(() => _review = false),
        child: const AppText('Edit draft'),
      ),
    ],
  );

  void _viewSubmission(Map<String, dynamic> result) => Navigator.pushNamed(
    context,
    RouteNames.alertDetails,
    arguments: AlertDetailsArguments(
      result['id'] as String,
      viewer: widget.viewer,
      ownSubmission: true,
    ),
  );

  Widget _detailRow(
    IconData icon,
    String label,
    String value, {
    VoidCallback? onTap,
  }) => ListTile(
    leading: _iconBadge(icon),
    title: AppText(
      label,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
    ),
    subtitle: AppText(value, style: const TextStyle(fontSize: 12, height: 1.4)),
    trailing: onTap == null ? null : const Icon(Icons.chevron_right),
    onTap: onTap,
  );

  Widget _receipt(Map<String, dynamic> result) {
    final status = result['status'] as String;
    final published = status == 'published';
    final category = result['category'] as String;
    final created = DateTime.tryParse(
      result['createdAt'] as String? ?? '',
    )?.toLocal();
    final localizations = MaterialLocalizations.of(context);
    final point = _point;
    final location = _place.text.trim();
    final count = result['attachmentCount'] as int? ?? _files.length;
    final message = switch (status) {
      'published' =>
        result['audience'] == 'nearby'
            ? 'People within the selected area can see it.'
            : 'Everyone can see it in Alerts & Safety.',
      'pending' => 'Open the submission to publish it.',
      'rejected' =>
        result['rejectionReason'] as String? ??
            'Open the submission for its review details.',
      _ => 'Current status: $status.',
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: _mint,
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 37,
              backgroundColor: _green,
              foregroundColor: Colors.white,
              child: Icon(
                published ? Icons.check_rounded : Icons.info_outline,
                size: 44,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        AppText(
          published ? 'Thank You!' : 'Submission Status',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        AppText(
          published
              ? 'Your announcement has been submitted successfully.'
              : 'Your submission is recorded.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        _heading('Announcement Details'),
        Container(
          decoration: _panel(),
          child: Column(
            children: [
              _detailRow(
                alertCategoryIcon(category),
                'Type',
                _categories[category] ?? category,
              ),
              const Divider(height: 1),
              _detailRow(
                Icons.title_rounded,
                'Title',
                result['title'] as String,
              ),
              const Divider(height: 1),
              _detailRow(
                Icons.location_on_rounded,
                'Location',
                point == null
                    ? 'No location shared'
                    : location.isEmpty
                    ? _coordinates(point)
                    : location,
              ),
              if (created != null) ...[
                const Divider(height: 1),
                _detailRow(
                  Icons.event_outlined,
                  'Date & Time',
                  '${localizations.formatMediumDate(created)}, ${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(created))}',
                ),
              ],
              const Divider(height: 1),
              _detailRow(
                Icons.description_outlined,
                'Description',
                result['description'] as String,
              ),
              const Divider(height: 1),
              _detailRow(
                Icons.photo_library_outlined,
                'Media',
                count == 0
                    ? 'No attachments'
                    : '$count ${count == 1 ? 'attachment' : 'attachments'}',
                onTap: count > 0 ? () => _viewSubmission(result) : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: _panel(selected: published),
          child: _detailRow(
            published ? Icons.campaign_outlined : Icons.info_outline,
            published ? 'Your announcement is now live' : 'Publication status',
            message,
          ),
        ),
        const SizedBox(height: 14),
        _primaryButton('Back to Home', () => Navigator.pop(context, true)),
        const SizedBox(height: 8),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFFBDE8D1)
                : _green,
            side: const BorderSide(color: _green),
            minimumSize: const Size.fromHeight(48),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          onPressed: () => _viewSubmission(result),
          child: const AppText('View Announcement'),
        ),
      ],
    );
  }

  bool get _canPop =>
      !_submitting &&
      _submitted == null &&
      !_review &&
      (_kind == null || widget.openAnnouncement);

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _canPop,
    onPopInvokedWithResult: (didPop, _) {
      if (didPop || _submitting) return;
      if (_submitted != null) {
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          if (_review) {
            _review = false;
          } else {
            _kind = null;
          }
        });
      }
    },
    child: Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? _pageDark
          : _pageLight,
      appBar: AppBar(
        backgroundColor: _green,
        foregroundColor: Colors.white,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        title: AppText(
          _submitted != null
              ? 'Announcement Submitted'
              : _review
              ? 'Review Details'
              : _kind == 'incident'
              ? 'Create Report'
              : _kind == null
              ? 'Create'
              : 'Create Announcement',
        ),
      ),
      body: _submitted != null
          ? _receipt(_submitted!)
          : _review
          ? _reviewPage()
          : _kind == null
          ? _shortcuts()
          : _edit(),
    ),
  );
}

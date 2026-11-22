import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/alerts/models/community_alert.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';
import 'package:pakistanone/features/alerts/widgets/alert_category.dart';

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
  const AlertCreateScreen({super.key, this.viewer});
  final LatLng? viewer;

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
      ).showSnackBar(SnackBar(content: Text(message)));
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
          title: const Text('Tap the map to set a location'),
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
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: chosen == null
                  ? null
                  : () => Navigator.pop(context, chosen),
              child: const Text('Use this point'),
            ),
          ],
        ),
      ),
    );
    if (mounted && result != null) setState(() => _point = result);
  }

  void _next() {
    if (!(_form.currentState?.validate() ?? false)) return;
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

  Widget _section(String title, List<Widget> children) => Card(
    color: AppColors.lightGreenBackground,
    shadowColor: AppColors.shadowColor,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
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
                label: Text(label),
              ),
          ],
        ),
      ]),
      ListTile(
        leading: const Icon(Icons.flag_outlined),
        title: const Text('Create Report'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _open('incident'),
      ),
      ListTile(
        leading: const Icon(Icons.campaign_outlined),
        title: const Text('Create Announcement'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _open('information'),
      ),
    ],
  );

  Widget _edit() => Form(
    key: _form,
    child: ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (_kind != 'incident')
          _section('Announcement Type', [
            RadioGroup<String>(
              groupValue: _kind,
              onChanged: (value) {
                if (value == null || value == _kind) return;
                setState(() {
                  _kind = value;
                  _category = null;
                });
              },
              child: const Column(
                children: [
                  RadioListTile(
                    value: 'information',
                    title: Text('Information Based'),
                  ),
                  RadioListTile(
                    value: 'response',
                    title: Text('Response Based'),
                  ),
                ],
              ),
            ),
          ]),
        _section(
          'Select ${_kind == 'incident' ? 'Incident Type' : 'Category'}',
          [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final entry in _options)
                  ChoiceChip(
                    label: Text(entry.value),
                    avatar: Icon(alertCategoryIcon(entry.key), size: 18),
                    selected: _category == entry.key,
                    backgroundColor: AppColors.lightGreenBackground,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: _category == entry.key
                          ? Colors.white
                          : AppColors.primaryDark,
                    ),
                    side: const BorderSide(color: AppColors.borderColor),
                    onSelected: (_) => setState(() => _category = entry.key),
                  ),
              ],
            ),
          ],
        ),
        _section('Add Details', [
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Title'),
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
            decoration: const InputDecoration(labelText: 'Description'),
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
          TextButton.icon(
            onPressed: _usingDevice ? null : _dictate,
            icon: const Icon(Icons.mic_none),
            label: const Text('Dictate description'),
          ),
        ]),
        _section('Add Location', [
          Text(_point == null ? 'No location selected' : _coordinates(_point!)),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: _usingDevice ? null : _gps,
                icon: const Icon(Icons.my_location),
                label: const Text('Current location'),
              ),
              TextButton.icon(
                onPressed: _usingDevice ? null : _pickPoint,
                icon: const Icon(Icons.map_outlined),
                label: const Text('Choose on map'),
              ),
              if (_point != null)
                TextButton(
                  onPressed: () => setState(() => _point = null),
                  child: const Text('Remove location'),
                ),
            ],
          ),
          if (_point != null)
            TextFormField(
              controller: _place,
              maxLength: 160,
              decoration: const InputDecoration(
                labelText: 'Location label (optional)',
              ),
            ),
        ]),
        _section('Add Photos / Videos (Optional)', [
          for (final file in _files)
            ListTile(
              dense: true,
              leading: Icon(
                evidenceMime(file)?.startsWith('video/') == true
                    ? Icons.videocam_outlined
                    : Icons.image_outlined,
              ),
              title: Text(file.name),
              trailing: IconButton(
                tooltip: 'Remove attachment',
                onPressed: _usingDevice
                    ? null
                    : () => setState(() => _files.remove(file)),
                icon: const Icon(Icons.close),
              ),
            ),
          if (_files.length < 4)
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: _usingDevice
                      ? null
                      : () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Take photo'),
                ),
                TextButton.icon(
                  onPressed: _usingDevice
                      ? null
                      : () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Choose photo'),
                ),
                TextButton.icon(
                  onPressed: _usingDevice
                      ? null
                      : () => _pick(ImageSource.camera, video: true),
                  icon: const Icon(Icons.videocam_outlined),
                  label: const Text('Record video'),
                ),
                TextButton.icon(
                  onPressed: _usingDevice
                      ? null
                      : () => _pick(ImageSource.gallery, video: true),
                  icon: const Icon(Icons.video_library_outlined),
                  label: const Text('Choose video'),
                ),
              ],
            ),
          Text('${_files.length}/4 attachments · 20 MiB each'),
        ]),
        _section('Set Audience', [
          RadioGroup<String>(
            groupValue: _audience,
            onChanged: (value) {
              if (value != null) setState(() => _audience = value);
            },
            child: const Column(
              children: [
                RadioListTile(value: 'nearby', title: Text('Nearby Users')),
                RadioListTile(value: 'everyone', title: Text('Everyone')),
              ],
            ),
          ),
          if (_audience == 'nearby') ...[
            Text('Within ${_radius.round()} km of the selected point'),
            Slider(
              value: _radius,
              min: 1,
              max: 100,
              divisions: 99,
              label: '${_radius.round()} km',
              onChanged: (value) => setState(() => _radius = value),
            ),
          ],
          SwitchListTile(
            value: _anonymous,
            onChanged: (value) => setState(() => _anonymous = value),
            title: const Text('Share anonymously'),
          ),
        ]),
        FilledButton(
          onPressed: _usingDevice ? null : _next,
          child: const Text('Next: review'),
        ),
      ],
    ),
  );

  Widget _reviewPage() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _section('Review Details', [
        Text(_categories[_category] ?? ''),
        Text(_title.text, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(_description.text),
        if (_point != null)
          Text(
            _place.text.trim().isEmpty
                ? _coordinates(_point!)
                : _place.text.trim(),
          ),
        Text(
          _audience == 'nearby'
              ? 'Nearby users within ${_radius.round()} km'
              : 'Everyone',
        ),
        Text('${_files.length} attachments'),
        if (_anonymous) const Text('Anonymous display'),
      ]),
      const ListTile(
        leading: Icon(Icons.fact_check_outlined),
        title: Text(
          'Your alert goes live for the selected audience after the details and attachments are checked.',
        ),
      ),
      if (_error != null)
        ListTile(
          title: Text(_error!),
          subtitle: const Text('Your draft is available to edit or retry.'),
        ),
      if (_submitting) const LinearProgressIndicator(),
      FilledButton(
        onPressed: _submitting ? null : _submit,
        child: Text(_error == null ? 'Publish alert' : 'Retry publishing'),
      ),
      TextButton(
        onPressed: _submitting ? null : () => setState(() => _review = false),
        child: const Text('Edit draft'),
      ),
    ],
  );

  Widget _receipt(Map<String, dynamic> result) {
    final status = result['status'] as String;
    final (title, message) = switch (status) {
      'pending' => (
        'Alert not yet published',
        'Open the submission to publish it.',
      ),
      'published' => (
        'Announcement published',
        'Your announcement is live for its selected audience.',
      ),
      'rejected' => (
        'Submission rejected',
        result['rejectionReason'] as String? ??
            'Open the submission for its review details.',
      ),
      _ => ('Submission recorded', 'Current status: $status.'),
    };
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Icon(
          status == 'rejected'
              ? Icons.info_outline
              : Icons.check_circle_outline,
          color: AppColors.primary,
          size: 70,
        ),
        const SizedBox(height: 12),
        _section(title, [
          Text(message),
          const SizedBox(height: 8),
          Text(result['title'] as String),
        ]),
        FilledButton(
          onPressed: () => Navigator.pushNamed(
            context,
            RouteNames.alertDetails,
            arguments: AlertDetailsArguments(
              result['id'] as String,
              viewer: widget.viewer,
              ownSubmission: true,
            ),
          ),
          child: const Text('View submission'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Done'),
        ),
      ],
    );
  }

  bool get _canPop => !_submitting && (_kind == null || _submitted != null);

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _canPop,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && !_submitting && _submitted == null) {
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
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(
          _submitted != null
              ? 'Submission Status'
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

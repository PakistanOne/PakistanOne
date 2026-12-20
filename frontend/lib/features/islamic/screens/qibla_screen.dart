import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../services/jamaat_location_service.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

double qiblaTurn(double bearing, double heading) =>
    (bearing - heading + 540) % 360 - 180;

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});
  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> with WidgetsBindingObserver {
  static const _green = Color(0xFF006B3C);
  static const _events = EventChannel('pakistanone/qibla_compass');
  static const _method = MethodChannel('pakistanone/qibla');
  static const _base = String.fromEnvironment(
    'API_GATEWAY_URL',
    defaultValue: 'https://pakistanone.kpitb.online',
  );
  StreamSubscription<dynamic>? _subscription;
  double? _bearing, _heading;
  double _angle = 0;
  int _accuracy = 2;
  bool _loading = true;
  String? _error, _sensorError;
  DateTime? _lastHeading;
  Timer? _watchdog;
  int _request = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    _request++;
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    _watchdog?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _bearing != null && !_loading) {
      _listen();
    } else if (state != AppLifecycleState.resumed) {
      _subscription?.cancel();
      _subscription = null;
      _watchdog?.cancel();
      _heading = null;
    }
  }

  Future<void> _load() async {
    final request = ++_request;
    _subscription?.cancel();
    _subscription = null;
    _watchdog?.cancel();
    setState(() {
      _loading = true;
      _error = null;
      _sensorError = null;
      _heading = null;
    });
    try {
      final position = await JamaatLocationService.current();
      final response = await http
          .get(
            Uri.parse(
              '$_base/api/islamic/qibla?latitude=${position.latitude}&longitude=${position.longitude}',
            ),
          )
          .timeout(const Duration(seconds: 15));
      final body = jsonDecode(response.body);
      if (response.statusCode != 200 ||
          body is! Map ||
          body['success'] != true) {
        throw Exception(
          'Could not calculate Qibla direction. Please try again.',
        );
      }
      final bearing = (body['data']['qiblaDirection'] as num).toDouble();
      if (!bearing.isFinite || bearing < 0 || bearing >= 360) {
        throw const FormatException();
      }
      if (!mounted || request != _request) return;
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        await _method.invokeMethod('location', {
          'latitude': position.latitude,
          'longitude': position.longitude,
        });
      }
      if (!mounted || request != _request) return;
      setState(() {
        _bearing = bearing;
      });
      _listen();
    } catch (e) {
      if (mounted && request == _request) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted && request == _request) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _listen() {
    _subscription?.cancel();
    _watchdog?.cancel();
    _lastHeading = null;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      setState(() {
        _sensorError =
            'The live compass is available on Android. The bearing below is measured from true north.';
      });
      return;
    }
    _subscription = _events.receiveBroadcastStream().listen(
      (event) {
        if (!mounted || _bearing == null) return;
        final heading = (event['heading'] as num).toDouble();
        if (!heading.isFinite) return;
        _lastHeading = DateTime.now();
        final desired = qiblaTurn(_bearing!, heading);
        // Unwrap across north so the pointer never spins a full circle at 359°/0°.
        final delta = qiblaTurn(desired, _angle);
        setState(() {
          _heading = heading;
          _angle += delta;
          _accuracy = (event['accuracy'] as num?)?.toInt() ?? 0;
          _sensorError = null;
        });
      },
      onError: (_) {
        if (mounted) {
          setState(() {
            _heading = null;
            _sensorError =
                'No compass reading is available. Your Qibla bearing is shown below.';
          });
        }
      },
    );
    _watchdog = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted &&
          (_lastHeading == null ||
              DateTime.now().difference(_lastHeading!) >
                  const Duration(seconds: 5))) {
        setState(() {
          _heading = null;
          _sensorError =
              'Waiting for the compass. Keep your phone flat and away from magnets.';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final aligned =
        _heading != null &&
        _accuracy >= 2 &&
        qiblaTurn(_bearing!, _heading!).abs() <= 5;
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        backgroundColor: _green,
        foregroundColor: Colors.white,
        centerTitle: true,
        toolbarHeight: 64,
        title: const AppText(
          'Qibla Direction',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: _green))
            : _error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_off, color: _green, size: 36),
                      const SizedBox(height: 16),
                      AppText(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, height: 1.6),
                      ),
                      TextButton(
                        onPressed: _load,
                        child: const AppText('Try again'),
                      ),
                    ],
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const AppText(
                    'Turn towards the Kaaba',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF17352A),
                    ),
                  ),
                  const SizedBox(height: 7),
                  const AppText(
                    'Keep the phone flat. Align the Kaaba with the top of your phone.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.6,
                      color: Color(0xFF718078),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size(300, 300),
                              painter: _CompassFace(aligned),
                            ),
                            const Positioned(
                              top: 8,
                              child: Icon(
                                Icons.arrow_drop_up,
                                color: _green,
                                size: 28,
                              ),
                            ),
                            if (_heading != null)
                              TweenAnimationBuilder<double>(
                                tween: Tween(end: _angle),
                                duration: const Duration(milliseconds: 120),
                                builder: (_, value, _) => Transform.rotate(
                                  angle: value * math.pi / 180,
                                  child: const SizedBox(
                                    width: 270,
                                    height: 270,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Positioned(
                                          top: 30,
                                          child: CustomPaint(
                                            size: Size(44, 44),
                                            painter: _KaabaPainter(),
                                          ),
                                        ),
                                        Positioned(
                                          top: 78,
                                          child: Icon(
                                            Icons.navigation_rounded,
                                            color: _green,
                                            size: 42,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppText(
                                  'قِبْلَة',
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    fontSize: 26,
                                    height: 1.8,
                                    color: _green,
                                  ),
                                ),
                                AppText(
                                  'QIBLA',
                                  style: TextStyle(
                                    fontSize: 10,
                                    letterSpacing: 3,
                                    color: Color(0xFF8A7958),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: aligned ? const Color(0xFFDDEFE5) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFDCE8E1)),
                    ),
                    child: Column(
                      children: [
                        AppText(
                          aligned
                              ? 'You are facing Qibla ✓'
                              : _heading == null
                              ? 'Compass not ready'
                              : _accuracy < 2
                              ? 'Calibrate your compass'
                              : 'Turn ${qiblaTurn(_bearing!, _heading!).abs().round()}° ${qiblaTurn(_bearing!, _heading!) >= 0 ? 'right' : 'left'}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: _green,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        AppText(
                          '${_bearing!.toStringAsFixed(1)}° from true north',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF718078),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppText(
                    _sensorError ??
                        (_accuracy < 2
                            ? 'Move your phone in a figure-eight to calibrate it, then lay it flat.'
                            : 'Keep away from magnetic cases, speakers and metal surfaces for a clearer reading.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.7,
                      color: Color(0xFF718078),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh, size: 17),
                    label: const AppText(
                      'Refresh location & compass',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _CompassFace extends CustomPainter {
  final bool aligned;
  _CompassFace(this.aligned);
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2),
        radius = size.width / 2 - 5;
    canvas.drawCircle(c, radius, Paint()..color = Colors.white);
    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..color = aligned ? const Color(0xFF006B3C) : const Color(0xFFDCE8E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    for (var i = 0; i < 60; i++) {
      final a = i / 60 * math.pi * 2;
      final axis = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(
        c + axis * (radius - 13),
        c + axis * (radius - (i % 5 == 0 ? 25 : 19)),
        Paint()
          ..color = i % 5 == 0
              ? const Color(0xFFB49658)
              : const Color(0xFFDCE8E1)
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(_CompassFace old) => old.aligned != aligned;
}

class _KaabaPainter extends CustomPainter {
  const _KaabaPainter();
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .1, h * .15, w * .8, h * .78),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF202A27),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * .1, h * .32, w * .8, h * .14),
      Paint()..color = const Color(0xFFDCC48A),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * .56, h * .62, w * .17, h * .31),
      Paint()..color = const Color(0xFFB49658),
    );
    canvas.drawLine(
      Offset(w * .35, h * .16),
      Offset(w * .35, h * .92),
      Paint()
        ..color = Colors.white.withValues(alpha: .12)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_KaabaPainter old) => false;
}

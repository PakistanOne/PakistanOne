import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pakistanone/core/utils/secure_storage_util.dart';

import 'manage_jamaat_timings_screen.dart';

class MosqueManagerRegistrationScreen extends StatefulWidget {
  const MosqueManagerRegistrationScreen({
    super.key,
    required this.mosqueId,
    required this.mosqueName,
    required this.apiGatewayUrl,
  });

  final String mosqueId;
  final String mosqueName;
  final String apiGatewayUrl;

  @override
  State<MosqueManagerRegistrationScreen> createState() =>
      _MosqueManagerRegistrationScreenState();
}

class _MosqueManagerRegistrationScreenState
    extends State<MosqueManagerRegistrationScreen> {
  static const Color green = Color(0xFF006B3C);
  static const Color dark = Color(0xFF17352A);
  static const Color pale = Color(0xFFEAF7F0);

  final http.Client _client = http.Client();

  bool _checkingRegistration = true;
  bool _registrationCheckFailed = false;
  bool _registering = false;
  bool _registered = false;
  String? _errorMessage;
  String? _managerId;

  @override
  void initState() {
    super.initState();
    _loadRegistration();
  }

  void _readRegistration(dynamic data) {
    if (data == null) {
      _registered = false;
      _managerId = null;
      return;
    }
    if (data is! Map<String, dynamic> ||
        data['_id'] is! String ||
        (data['_id'] as String).trim().isEmpty) {
      throw Exception(
        'The service did not return your manager registration correctly.',
      );
    }
    _registered = true;
    _managerId = data['isActive'] == true && data['status'] == 'approved'
        ? (data['_id'] as String).trim()
        : null;
  }

  Future<void> _loadRegistration() async {
    setState(() {
      _checkingRegistration = true;
      _registrationCheckFailed = false;
      _errorMessage = null;
    });
    try {
      final headers = await _authHeaders();
      if (!mounted) return;
      final response = await _client
          .get(Uri.parse('$_managerUri/me'), headers: headers)
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      final body = _decode(response);
      if (response.statusCode != 200 ||
          body['success'] != true ||
          !body.containsKey('data')) {
        throw Exception(
          body['message']?.toString() ??
              'Unable to check manager registration.',
        );
      }
      setState(() => _readRegistration(body['data']));
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _registrationCheckFailed = true;
        _errorMessage = _message(error);
      });
    } finally {
      if (mounted) setState(() => _checkingRegistration = false);
    }
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  Uri get _managerUri => Uri.parse(
    '${widget.apiGatewayUrl.replaceFirst(RegExp(r'/+$'), '')}/api/islamic/mosques/'
    '${Uri.encodeComponent(widget.mosqueId)}/managers',
  );

  Future<Map<String, String>> _authHeaders() async {
    final token = await SecureStorageUtil.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please sign in to use this feature.');
    }

    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  String _message(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Map<String, dynamic> _decode(http.Response response) {
    dynamic body;

    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'The service returned an unexpected response. Please try again.',
      );
    }

    if (body is! Map<String, dynamic>) {
      throw Exception('The service returned an unexpected response.');
    }

    if ((response.statusCode < 200 || response.statusCode >= 300) &&
        response.statusCode != 409) {
      throw Exception(
        response.statusCode == 401
            ? 'Please sign in again to use this feature.'
            : body['message']?.toString() ??
                  'Manager registration failed. Please try again.',
      );
    }

    return body;
  }

  Future<void> _registerManager() async {
    if (_registering ||
        _checkingRegistration ||
        _registrationCheckFailed ||
        _registered) {
      return;
    }

    setState(() {
      _registering = true;
      _errorMessage = null;
    });

    try {
      final headers = await _authHeaders();
      if (!mounted) return;

      final response = await _client
          .post(_managerUri, headers: headers, body: '{}')
          .timeout(const Duration(seconds: 15));

      if (!mounted) return;

      final body = _decode(response);
      if (response.statusCode == 409 && body['data'] == null) {
        await _loadRegistration();
        return;
      }
      if (body['data'] == null) {
        throw Exception(
          'The service did not return your manager ID. Please try again.',
        );
      }
      setState(() => _readRegistration(body['data']));
      if (response.statusCode == 409) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('You are now a manager of ${widget.mosqueName}.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error is TimeoutException
            ? 'Registration timed out. Please try again.'
            : _message(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          _registering = false;
        });
      }
    }
  }

  Widget _informationRow({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: pale,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const SizedBox(),
          ),
          Transform.translate(
            offset: const Offset(-40, 0),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(icon, color: green, size: 20),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Transform.translate(
              offset: const Offset(-40, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: dark,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: TextStyle(
                      color: dark.withValues(alpha: 0.65),
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        backgroundColor: green,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 58,
        leading: IconButton(
          onPressed: () => Navigator.pop(context, _registered),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
        ),
        title: const Text(
          'Mosque Manager',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: pale,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFD7EADF)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.mosque_rounded,
                      color: green,
                      size: 29,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _registered
                        ? 'Registered as Mosque Manager'
                        : 'Become a Mosque Manager',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: dark,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.mosqueName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: green,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFDDE9E2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Manager Responsibilities',
                    style: TextStyle(
                      color: dark,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _informationRow(
                    icon: Icons.schedule_rounded,
                    title: 'Keep Jamaat timings updated',
                    description:
                        'Add the correct Jamaat timings for the five daily prayers.',
                  ),

                  _informationRow(
                    icon: Icons.verified_outlined,
                    title: 'Provide accurate information',
                    description:
                        'Only submit timings that you know are being followed by this mosque.',
                  ),

                  _informationRow(
                    icon: Icons.people_alt_outlined,
                    title: 'Help local worshippers',
                    description:
                        'People nearby will use these timings when choosing a mosque.',
                  ),
                ],
              ),
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(fontSize: 11.5, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 18),

            if (!_registered)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _registering || _checkingRegistration
                      ? null
                      : _registrationCheckFailed
                      ? _loadRegistration
                      : _registerManager,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: green.withValues(alpha: 0.55),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: _registering || _checkingRegistration
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.admin_panel_settings_outlined,
                          size: 20,
                        ),
                  label: Text(
                    _checkingRegistration
                        ? 'Checking registration...'
                        : _registering
                        ? 'Registering...'
                        : _registrationCheckFailed
                        ? 'Retry Registration Check'
                        : 'Register as Mosque Manager',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: pale,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: green.withValues(alpha: 0.25)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.check_circle_rounded, color: green, size: 34),
                    SizedBox(height: 8),
                    Text(
                      'Registered',
                      style: TextStyle(
                        color: dark,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      _managerId != null
                          ? 'You can manage the Jamaat timings for this mosque.'
                          : 'Your registration exists, but manager access is currently unavailable.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: dark,
                        fontSize: 11.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _managerId == null
                            ? null
                            : () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ManageJamaatTimingsScreen(
                                    mosqueId: widget.mosqueId,
                                    managerId: _managerId!,
                                    mosqueName: widget.mosqueName,
                                    apiGatewayUrl: widget.apiGatewayUrl,
                                  ),
                                ),
                              ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.schedule_rounded, size: 20),
                        label: const Text(
                          'Manage Jamaat Timings',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 12),

            Text(
              'By registering, you agree to provide accurate Jamaat timing information for this mosque.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: dark.withValues(alpha: 0.55),
                fontSize: 10.5,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

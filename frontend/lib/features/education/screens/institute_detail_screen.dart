import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:pakistanone/features/education/services/institutes_service.dart';

class InstituteDetailScreen extends StatefulWidget {
  final Institute institute;

  const InstituteDetailScreen({
    super.key,
    required this.institute,
  });

  @override
  State<InstituteDetailScreen> createState() =>
      _InstituteDetailScreenState();
}

class _InstituteDetailScreenState
    extends State<InstituteDetailScreen> {
  final MapController _mapController = MapController();

  late Institute _institute;

  Position? _userPosition;

  bool _isRefreshingDetails = false;
  bool _isLoadingLocation = true;
  bool _showInstituteLabel = false;

  String? _locationError;

  @override
  void initState() {
    super.initState();

    _institute = widget.institute;

    _refreshInstituteDetails();
    _loadUserLocation();
  }

  Future<void> _refreshInstituteDetails() async {
    if (_institute.id.trim().isEmpty) {
      return;
    }

    setState(() {
      _isRefreshingDetails = true;
    });

    try {
      final freshInstitute =
          await InstitutesService.fetchInstituteById(
        _institute.id,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _institute = freshInstitute;
        _isRefreshingDetails = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isRefreshingDetails = false;
      });
    }
  }

  Future<void> _loadUserLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _locationError = null;
    });

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception(
          'Turn on location to show your position on the map.',
        );
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission =
            await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception(
          'Location permission was denied.',
        );
      }

      if (permission ==
          LocationPermission.deniedForever) {
        throw Exception(
          'Location permission is permanently denied.',
        );
      }

      final lastKnownPosition =
          await Geolocator.getLastKnownPosition();

      final position =
          lastKnownPosition ??
          await Geolocator.getCurrentPosition(
            locationSettings:
                const LocationSettings(
              accuracy: LocationAccuracy.medium,
            ),
          );

      if (!mounted) {
        return;
      }

      setState(() {
        _userPosition = position;
        _isLoadingLocation = false;
      });

      WidgetsBinding.instance.addPostFrameCallback(
        (_) {
          _centreMapOnBothLocations();
        },
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoadingLocation = false;
        _locationError = error
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  void _centreMapOnBothLocations() {
    if (!_institute.hasValidLocation) {
      return;
    }

    final institutePoint = LatLng(
      _institute.latitude,
      _institute.longitude,
    );

    if (_userPosition == null) {
      try {
        _mapController.move(
          institutePoint,
          15,
        );
      } catch (_) {}

      return;
    }

    final userPoint = LatLng(
      _userPosition!.latitude,
      _userPosition!.longitude,
    );

    final centrePoint = LatLng(
      (
            userPoint.latitude +
            institutePoint.latitude
          ) /
          2,
      (
            userPoint.longitude +
            institutePoint.longitude
          ) /
          2,
    );

    final distance =
        Geolocator.distanceBetween(
      userPoint.latitude,
      userPoint.longitude,
      institutePoint.latitude,
      institutePoint.longitude,
    );

    double zoom = 14;

    if (distance > 50000) {
      zoom = 8.5;
    } else if (distance > 25000) {
      zoom = 9.5;
    } else if (distance > 12000) {
      zoom = 10.5;
    } else if (distance > 6000) {
      zoom = 11.5;
    } else if (distance > 2500) {
      zoom = 12.5;
    } else if (distance > 1000) {
      zoom = 13.5;
    }

    try {
      _mapController.move(
        centrePoint,
        zoom,
      );
    } catch (_) {}
  }

  Future<void> _makePhoneCall() async {
    final phone = _institute.contact.trim().isNotEmpty
        ? _institute.contact.trim()
        : _institute.admissionsContact.trim();

    if (phone.isEmpty) {
      _showMessage(
        'No phone number is available.',
      );
      return;
    }

    final cleanedPhone =
        phone.replaceAll(
      RegExp(r'[^0-9+]'),
      '',
    );

    final uri = Uri(
      scheme: 'tel',
      path: cleanedPhone,
    );

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched && mounted) {
      _showMessage(
        'Unable to open the phone dialer.',
      );
    }
  }

  Future<void> _openWebsite() async {
    final website =
        _institute.website.trim();

    if (website.isEmpty) {
      _showMessage(
        'No website is available.',
      );
      return;
    }

    final normalizedWebsite =
        website.startsWith('http://') ||
                website.startsWith('https://')
            ? website
            : 'https://$website';

    final uri = Uri.tryParse(
      normalizedWebsite,
    );

    if (uri == null) {
      _showMessage(
        'The website address is invalid.',
      );
      return;
    }

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched && mounted) {
      _showMessage(
        'Unable to open the website.',
      );
    }
  }

  Future<void> _sendEmail() async {
    final email = _institute.email.trim();

    if (email.isEmpty) {
      _showMessage(
        'No email address is available.',
      );
      return;
    }

    final uri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject':
            'Inquiry about ${_institute.name}',
      },
    );

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched && mounted) {
      _showMessage(
        'Unable to open an email application.',
      );
    }
  }

  Future<void> _openDirections() async {
    if (!_institute.hasValidLocation) {
      _showMessage(
        'Directions are unavailable because this institute has no map coordinates.',
      );
      return;
    }

    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${_institute.latitude},${_institute.longitude}'
      '&travelmode=driving',
    );

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched && mounted) {
      _showMessage(
        'Unable to open Google Maps.',
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _categoryLabel() {
    final category =
        _institute.category.trim();

    if (category.isEmpty) {
      return 'Education Institute';
    }

    if (category == 'coaching') {
      return 'Coaching Centre';
    }

    return '${category[0].toUpperCase()}${category.substring(1)}';
  }

  String _optimizedImageUrl(
    String url, {
    int width = 1200,
    int height = 720,
  }) {
    final cleanUrl = url.trim();

    if (cleanUrl.contains(
          'res.cloudinary.com',
        ) &&
        cleanUrl.contains('/upload/')) {
      return cleanUrl.replaceFirst(
        '/upload/',
        '/upload/f_auto,q_auto,c_fill,w_$width,h_$height/',
      );
    }

    return cleanUrl;
  }

  List<String> _extractNames(
    List<dynamic> items,
  ) {
    final names = <String>[];

    for (final item in items) {
      if (item is String &&
          item.trim().isNotEmpty) {
        names.add(item.trim());
        continue;
      }

      if (item is Map) {
        final possibleName =
            item['name'] ??
            item['programName'] ??
            item['title'] ??
            item['courseName'];

        if (possibleName != null &&
            possibleName
                .toString()
                .trim()
                .isNotEmpty) {
          names.add(
            possibleName.toString().trim(),
          );
        }
      }
    }

    return names;
  }

  List<MapEntry<String, String>>
      _nonEmptyFees() {
    final fees =
        <MapEntry<String, String>>[];

    _institute.feeStructure.forEach(
      (key, value) {
        final text =
            value?.toString().trim() ?? '';

        if (text.isNotEmpty &&
            text.toLowerCase() != 'null') {
          final label = key
              .replaceAllMapped(
                RegExp(r'([A-Z])'),
                (match) =>
                    ' ${match.group(1)}',
              )
              .trim();

          fees.add(
            MapEntry(
              label.isEmpty
                  ? key
                  : '${label[0].toUpperCase()}${label.substring(1)}',
              text,
            ),
          );
        }
      },
    );

    return fees;
  }

  @override
  Widget build(BuildContext context) {
    final programNames =
        _extractNames(
      _institute.programs,
    );

    final courseNames =
        _extractNames(
      _institute.coursesOffered,
    );

    final scholarshipNames =
        _extractNames(
      _institute.scholarships,
    );

    final feeEntries =
        _nonEmptyFees();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor:
            const Color(0xFF006B3C),
        foregroundColor: Colors.white,
        surfaceTintColor:
            const Color(0xFF006B3C),
        elevation: 0,
        title: Text(
          _categoryLabel(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          if (_isRefreshingDetails)
            const Padding(
              padding: EdgeInsets.only(
                right: 18,
              ),
              child: Center(
                child: SizedBox(
                  width: 19,
                  height: 19,
                  child:
                      CircularProgressIndicator(
                    strokeWidth: 2,
                    color: const Color(0xFFFBFDFC),
                  ),
                ),
              ),
            )
          else
            IconButton(
              onPressed:
                  _refreshInstituteDetails,
              tooltip: 'Refresh details',
              icon: const Icon(
                Icons.refresh_rounded,
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          bottom: 32,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            _buildHeroImage(),

            Padding(
              padding:
                  const EdgeInsets.fromLTRB(
                18,
                18,
                18,
                0,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  _buildTitleSection(),

                  const SizedBox(height: 12),

                  _buildActionButtons(),

                  const SizedBox(height: 14),

                  _buildOverviewCard(),

                  if (_institute
                      .admissionInfo
                      .trim()
                      .isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _DetailSection(
                      title:
                          'Admission Information',
                      icon:
                          Icons.fact_check_outlined,
                      child: Text(
                        _institute
                            .admissionInfo,
                        style: const TextStyle(
                          color:
                              Color(0xFF526159),
                          fontSize: 13,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],

                  if (feeEntries.isNotEmpty ||
                      _institute
                          .feeRange
                          .trim()
                          .isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildFeeSection(
                      feeEntries,
                    ),
                  ],

                  if (programNames.isNotEmpty ||
                      courseNames
                          .isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildProgramsSection(
                      programNames,
                      courseNames,
                    ),
                  ],

                  if (scholarshipNames
                      .isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildScholarshipsSection(
                      scholarshipNames,
                    ),
                  ],

                  const SizedBox(height: 18),

                  const Text(
                    'Location',
                    style: TextStyle(
                      color:
                          Color(0xFF17211C),
                      fontSize: 19,
                      fontWeight:
                          FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Your location and the selected institute are shown together.',
                    style: TextStyle(
                      color:
                          Color(0xFF718078),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 13),

                  _buildMapSection(),

                  const SizedBox(height: 12),

                  _buildLocationActions(),

                  const SizedBox(height: 34),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroImage() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFFE4ECE7),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: 0.035,
              ),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 185,
              width: double.infinity,
              child: _institute.imageUrl.trim().isEmpty
                  ? _heroFallback()
                  : Image.network(
                      _optimizedImageUrl(
                        _institute.imageUrl,
                        width: 1280,
                        height: 720,
                      ),
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.medium,
                      loadingBuilder: (
                        context,
                        child,
                        loadingProgress,
                      ) {
                        if (loadingProgress == null) {
                          return child;
                        }

                        return _heroFallback(
                          showLoader: true,
                        );
                      },
                      errorBuilder: (
                        context,
                        error,
                        stackTrace,
                      ) {
                        return _heroFallback();
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heroFallback({
    bool showLoader = false,
  }) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFE8F4ED),
            Color(0xFFD7EBDD),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: showLoader
          ? const CircularProgressIndicator(
              color: Color(0xFF006B3C),
            )
          : const Icon(
              Icons.account_balance_rounded,
              color: Color(0xFF7FA693),
              size: 84,
            ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _institute.name,
          style: const TextStyle(
            color: Color(0xFF17211C),
            fontSize: 18,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),

        if (_institute.address.trim().isNotEmpty ||
            _institute.city.trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: Color(0xFF2A8C61),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  [
                    _institute.address.trim(),
                    _institute.city.trim(),
                    _institute.province.trim(),
                    _institute.country.trim(),
                  ].where((value) => value.isNotEmpty).toSet().join(', '),
                  style: const TextStyle(
                    color: Color(0xFF6C7A73),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],

        if (_institute.distanceInMeters > 0 &&
            _institute.distanceInMeters != double.infinity) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5ED),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.near_me_rounded,
                  size: 14,
                  color: Color(0xFF006B3C),
                ),
                const SizedBox(width: 6),
                Text(
                  _institute.formattedDistance,
                  style: const TextStyle(
                    color: Color(0xFF006B3C),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            icon: Icons.call_rounded,
            label: 'Call',
            isPrimary: true,
            onTap: _makePhoneCall,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _ActionButton(
            icon: Icons.language_rounded,
            label: 'Website',
            onTap: _openWebsite,
          ),
        ),

        if (_institute.email
            .trim()
            .isNotEmpty) ...[
          const SizedBox(width: 10),

          Expanded(
            child: _ActionButton(
              icon: Icons.email_outlined,
              label: 'Email',
              onTap: _sendEmail,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildOverviewCard() {
    return _DetailSection(
      title: 'Institute Overview',
      icon:
          Icons.info_outline_rounded,
      child: Column(
        children: [
          _InformationRow(
            icon: Icons
                .location_city_rounded,
            label: 'City',
            value: _institute.city
                    .trim()
                    .isEmpty
                ? 'Not available'
                : _institute.city,
          ),

          const Divider(
            height: 18,
            color: Color(0xFFE7EEE9),
          ),

          _InformationRow(
            icon: Icons.call_outlined,
            label: 'Contact',
            value: _institute.contact
                    .trim()
                    .isEmpty
                ? 'Not available'
                : _institute.contact,
          ),

          if (_institute
              .admissionsContact
              .trim()
              .isNotEmpty) ...[
            const Divider(
              height: 18,
              color:
                  Color(0xFFE7EEE9),
            ),

            _InformationRow(
              icon: Icons
                  .support_agent_rounded,
              label:
                  'Admissions contact',
              value: _institute
                  .admissionsContact,
            ),
          ],

          if (_institute
              .admissionStatus
              .trim()
              .isNotEmpty) ...[
            const Divider(
              height: 18,
              color:
                  Color(0xFFE7EEE9),
            ),

            _InformationRow(
              icon: Icons
                  .event_available_outlined,
              label:
                  'Admission status',
              value: _institute
                  .admissionStatus,
            ),
          ],

          if (_institute.email
              .trim()
              .isNotEmpty) ...[
            const Divider(
              height: 18,
              color:
                  Color(0xFFE7EEE9),
            ),

            _InformationRow(
              icon: Icons.email_outlined,
              label: 'Email',
              value: _institute.email,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeeSection(
    List<MapEntry<String, String>>
        feeEntries,
  ) {
    return _DetailSection(
      title: 'Fee Information',
      icon:
          Icons.payments_outlined,
      child: Column(
        children: [
          if (_institute.feeRange
              .trim()
              .isNotEmpty)
            _InformationRow(
              icon: Icons
                  .account_balance_wallet_outlined,
              label: 'Fee range',
              value:
                  _institute.feeRange,
            ),

          ...feeEntries.asMap().entries.map(
            (entry) {
              final feeEntry =
                  entry.value;

              return Column(
                children: [
                  if (_institute.feeRange
                          .trim()
                          .isNotEmpty ||
                      entry.key > 0)
                    const Divider(
                      height: 18,
                      color:
                          Color(0xFFE7EEE9),
                    ),

                  _InformationRow(
                    icon: Icons
                        .payments_rounded,
                    label: feeEntry.key,
                    value:
                        feeEntry.value,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProgramsSection(
    List<String> programNames,
    List<String> courseNames,
  ) {
    final allNames = <String>[
      ...programNames,
      ...courseNames,
    ].toSet().toList();

    return _DetailSection(
      title: 'Programs and Courses',
      icon:
          Icons.menu_book_rounded,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: allNames
            .map(
              (name) => Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color:
                      const Color(
                    0xFFEAF6EF,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    30,
                  ),
                  border: Border.all(
                    color:
                        const Color(
                      0xFFD7EADF,
                    ),
                  ),
                ),
                child: Text(
                  name,
                  style: const TextStyle(
                    color:
                        Color(0xFF315A46),
                    fontSize: 11.5,
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildScholarshipsSection(
    List<String> scholarshipNames,
  ) {
    return _DetailSection(
      title: 'Scholarships',
      icon: Icons
          .workspace_premium_outlined,
      child: Column(
        children: scholarshipNames
            .map(
              (name) => Padding(
                padding:
                    const EdgeInsets.only(
                  bottom: 9,
                ),
                child: Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding:
                          EdgeInsets.only(
                        top: 3,
                      ),
                      child: Icon(
                        Icons
                            .check_circle_rounded,
                        size: 17,
                        color:
                            Color(
                          0xFF006B3C,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        name,
                        style:
                            const TextStyle(
                          color:
                              Color(
                            0xFF526159,
                          ),
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildLocationActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _loadUserLocation,
            icon: const Icon(
              Icons.my_location_rounded,
            ),
            label: const Text('Recenter'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF006B3C),
              side: const BorderSide(
                color: Color(0xFFC6DBCF),
              ),
              backgroundColor: const Color(0xFFF9FCFA),
              padding: const EdgeInsets.symmetric(
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            onPressed: _openDirections,
            icon: const Icon(
              Icons.directions_rounded,
            ),
            label: const Text('Directions'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF006B3C),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMapSection() {
    if (!_institute.hasValidLocation) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFFFBFDFC),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFFE1ECE6),
          ),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.location_off_outlined,
              size: 42,
              color: Color(0xFF7B8780),
            ),
            SizedBox(height: 10),
            Text(
              'Map coordinates are not available for this institute.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF68766F),
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    final institutePoint = LatLng(
      _institute.latitude,
      _institute.longitude,
    );

    final userPoint = _userPosition == null
        ? null
        : LatLng(
            _userPosition!.latitude,
            _userPosition!.longitude,
          );

    final initialCentre = userPoint == null
        ? institutePoint
        : LatLng(
            (userPoint.latitude + institutePoint.latitude) / 2,
            (userPoint.longitude + institutePoint.longitude) / 2,
          );

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBFDFC),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE1ECE6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.03,
            ),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          children: [
            SizedBox(
              height: 250,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: initialCentre,
                        initialZoom: userPoint == null ? 15 : 13,
                        onTap: (tapPosition, point) {
                          setState(() {
                            _showInstituteLabel = false;
                          });
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName:
                              'com.pakistanone.frontend',
                        ),
                        MarkerLayer(
                          markers: [
                            if (userPoint != null)
                              Marker(
                                point: userPoint,
                                width: 48,
                                height: 48,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2878D8),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.20,
                                        ),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.person_pin_circle_rounded,
                                    color: Colors.white,
                                    size: 26,
                                  ),
                                ),
                              ),
                            Marker(
                              point: institutePoint,
                              width: 56,
                              height: 56,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _showInstituteLabel = !_showInstituteLabel;
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF006B3C),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.22,
                                        ),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.account_balance_rounded,
                                    color: Colors.white,
                                    size: 25,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (_showInstituteLabel)
                    Positioned(
                      left: 12,
                      right: 12,
                      top: 12,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(
                          13,
                          11,
                          9,
                          11,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: 0.12,
                              ),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE6F4EB),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.account_balance_rounded,
                                size: 18,
                                color: Color(0xFF006B3C),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _institute.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF17211C),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 1.5),
                                  Text(
                                    _institute.address.trim().isEmpty
                                        ? _institute.city
                                        : _institute.address,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF728078),
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _showInstituteLabel = false;
                                });
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 19,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(
                          alpha: 0.94,
                        ),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: 0.08,
                            ),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: Color(0xFF2878D8),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Text(
                            'You',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: Color(0xFF006B3C),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Text(
                            'Institute',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_isLoadingLocation)
                    const Positioned(
                      right: 12,
                      bottom: 12,
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(9),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF006B3C),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (_locationError != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 11, 14, 13),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 17,
                      color: Color(0xFF9A6B1D),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        _locationError!,
                        style: const TextStyle(
                          color: Color(0xFF7B642E),
                          fontSize: 11,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return isPrimary
        ? FilledButton.icon(
            onPressed: onTap,
            icon: Icon(
              icon,
              size: 18,
            ),
            label: Text(label),
            style: FilledButton.styleFrom(
              backgroundColor:
                  const Color(0xFF006B3C),
              foregroundColor:
                  Colors.white,
              padding:
                  const EdgeInsets.symmetric(
                vertical: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(14),
              ),
            ),
          )
        : OutlinedButton.icon(
            onPressed: onTap,
            icon: Icon(
              icon,
              size: 18,
            ),
            label: Text(label),
            style:
                OutlinedButton.styleFrom(
              foregroundColor:
                  const Color(0xFF006B3C),
              side: const BorderSide(
                color:
                    Color(0xFFBFD8C9),
              ),
              padding:
                  const EdgeInsets.symmetric(
                vertical: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
              ),
            ),
          );
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _DetailSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFBFDFC),
        borderRadius:
            BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE1ECE6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.035,
            ),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color:
                      const Color(
                    0xFFE8F5ED,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    11,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color:
                      const Color(
                    0xFF006B3C,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color:
                        Color(0xFF17211C),
                    fontSize: 16,
                    fontWeight:
                        FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _InformationRow
    extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InformationRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Padding(
          padding:
              const EdgeInsets.only(top: 2),
          child: Icon(
            icon,
            size: 18,
            color:
                const Color(0xFF698078),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color:
                      Color(0xFF7D8983),
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 1.5),
              Text(
                value,
                style: const TextStyle(
                  color:
                      Color(0xFF27372F),
                  fontSize: 12,
                  fontWeight:
                      FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

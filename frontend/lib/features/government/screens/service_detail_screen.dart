import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:pakistanone/features/government/screens/government_application_screen.dart';
import 'package:pakistanone/features/government/screens/assistant_chat_screen.dart';
import 'package:pakistanone/features/government/screens/nearby_offices_screen.dart';
import 'package:pakistanone/features/government/services/government_api_service.dart';
import 'package:pakistanone/features/government/widgets/government_widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class ServiceDetailScreen extends StatefulWidget {
  final GovernmentServiceItem service;
  const ServiceDetailScreen({super.key, required this.service});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  final MapController _mapController = MapController();
  bool _officesLoading = true;
  List<GovernmentOfficeItem> _nearbyOffices = const [];
  LatLng _mapCenter = const LatLng(34.1688, 73.2215);

  @override
  void initState() {
    super.initState();
    if (widget.service.isTransactional) {
      _loadNearbyOffices();
    } else {
      _officesLoading = false;
    }
  }

  Future<Position?> _currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.always &&
        permission != LocationPermission.whileInUse) {
      return null;
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
    );
  }

  Future<void> _loadNearbyOffices({bool recenterOnUser = false}) async {
    if (mounted) setState(() => _officesLoading = true);
    try {
      final position = await _currentPosition();
      if (position != null) {
        _mapCenter = LatLng(position.latitude, position.longitude);
      }
      final offices = await GovernmentApiService().nearbyOffices(
        serviceId: widget.service.id,
        latitude: _mapCenter.latitude,
        longitude: _mapCenter.longitude,
      );
      if (!mounted) return;
      setState(() => _nearbyOffices = offices);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          if (recenterOnUser || offices.isEmpty) {
            _mapController.move(_mapCenter, 14);
          } else {
            _mapController.move(
              LatLng(offices.first.latitude, offices.first.longitude),
              13.5,
            );
          }
        } catch (_) {}
      });
    } catch (_) {
      // Service details remain usable when location or office lookup fails.
    } finally {
      if (mounted) setState(() => _officesLoading = false);
    }
  }

  void _openNearbyOffices() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NearbyOfficesScreen(service: widget.service),
      ),
    );
  }

  Future<void> _startApplication() async => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => GovernmentApplicationScreen(service: widget.service),
    ),
  );

  Future<void> _openOfficialLink() async {
    final uri = Uri.tryParse(widget.service.officialLink);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Official website is unavailable.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        surfaceTintColor: AppColors.primary,
        elevation: 0,
        title: Text(
          service.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Ask service assistant',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AssistantChatScreen()),
            ),
            icon: const Icon(Icons.auto_awesome_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 34),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heroImage(),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.title,
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.account_balance_outlined,
                        size: 19,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          service.department,
                          style: TextStyle(
                            color: governmentMutedText(context),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  _actionButtons(),
                  const SizedBox(height: 16),
                  _overviewCard(),
                  const SizedBox(height: 16),
                  _DetailSection(
                    title: 'About this service',
                    icon: Icons.info_outline_rounded,
                    child: Text(
                      service.description,
                      style: TextStyle(
                        color: governmentMutedText(context),
                        height: 1.5,
                      ),
                    ),
                  ),
                  if (service.eligibility.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _DetailSection(
                      title: 'Eligibility',
                      icon: Icons.how_to_reg_outlined,
                      child: GovernmentBulletList(values: service.eligibility),
                    ),
                  ],
                  if (service.requiredDocuments.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _DetailSection(
                      title: 'Required documents',
                      icon: Icons.description_outlined,
                      child: GovernmentBulletList(
                        values: service.requiredDocuments,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _feesAndProcessing(),
                  if (service.workflow.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _DetailSection(
                      title: service.isTransactional
                          ? 'Application tracking stages'
                          : 'How to check',
                      icon: Icons.route_outlined,
                      child: _WorkflowPreview(steps: service.workflow),
                    ),
                  ],
                  if (service.id == 'degree-attestation') ...[
                    const SizedBox(height: 22),
                    const Text(
                      'HEC degree attestation is now online and paperless. Use the official website to apply; an office visit is not required.',
                    ),
                  ],
                  if (service.isTransactional &&
                      service.id != 'degree-attestation') ...[
                    const SizedBox(height: 22),
                    Text(
                      'Location',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your position and listed offices are shown together. Confirm service availability before visiting.',
                      style: TextStyle(
                        color: governmentMutedText(context),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 13),
                    _nearbyMap(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroImage() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
    child: Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: governmentBorder(context)),
        boxShadow: Theme.of(context).brightness == Brightness.dark
            ? const []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .035),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset(
          governmentServiceImageFor(widget.service.id),
          width: double.infinity,
          height: 190,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Image.asset(
            'assets/images/dashboard/citizen_services.png',
            width: double.infinity,
            height: 190,
            fit: BoxFit.cover,
          ),
        ),
      ),
    ),
  );

  Widget _actionButtons() => Row(
    children: [
      Expanded(
        child: _ServiceActionButton(
          icon: Icons.language_rounded,
          label: 'Website',
          onTap: widget.service.officialLink.isEmpty ? null : _openOfficialLink,
        ),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: _ServiceActionButton(
          icon: Icons.assignment_turned_in_outlined,
          label: widget.service.isTransactional ? 'Apply' : 'Check',
          isPrimary: true,
          isLoading: false,
          onTap: widget.service.isTransactional
              ? _startApplication
              : _openOfficialLink,
        ),
      ),
    ],
  );

  Widget _overviewCard() => _DetailSection(
    title: 'Service overview',
    icon: Icons.info_outline_rounded,
    child: Column(
      children: [
        _InformationRow(
          icon: Icons.account_balance_outlined,
          label: 'Department',
          value: widget.service.department,
        ),
        Divider(height: 20, color: governmentBorder(context)),
        _InformationRow(
          icon: Icons.category_outlined,
          label: 'Category',
          value: widget.service.category,
        ),
        Divider(height: 20, color: governmentBorder(context)),
        _InformationRow(
          icon: Icons.touch_app_outlined,
          label: 'Service type',
          value: widget.service.isTransactional
              ? 'Application service'
              : 'Information service',
        ),
      ],
    ),
  );

  Widget _feesAndProcessing() => _DetailSection(
    title: 'Fees and processing',
    icon: Icons.payments_outlined,
    child: Column(
      children: [
        if (widget.service.fees.isEmpty)
          const _InformationRow(
            icon: Icons.info_outline,
            label: 'Fees',
            value: 'Confirm the current fee with the issuing authority.',
          ),
        ...widget.service.fees.asMap().entries.map(
          (entry) => Column(
            children: [
              if (entry.key > 0)
                Divider(height: 20, color: governmentBorder(context)),
              _InformationRow(
                icon: Icons.account_balance_wallet_outlined,
                label: entry.value.tier,
                value: '${entry.value.currency} ${entry.value.amount}',
              ),
            ],
          ),
        ),
        if (widget.service.processingMin != null) ...[
          Divider(height: 20, color: governmentBorder(context)),
          _InformationRow(
            icon: Icons.schedule_outlined,
            label: 'Processing time',
            value:
                '${widget.service.processingMin}–${widget.service.processingMax ?? widget.service.processingMin} ${widget.service.processingUnit}',
          ),
        ],
      ],
    ),
  );

  Widget _nearbyMap() {
    if (_officesLoading) {
      return const SizedBox(
        height: 230,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_nearbyOffices.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: governmentBorder(context)),
        ),
        child: Column(
          children: [
            Icon(
              Icons.location_off_outlined,
              size: 40,
              color: governmentMutedText(context),
            ),
            const SizedBox(height: 10),
            Text(
              'No mapped office currently supports this service.',
              textAlign: TextAlign.center,
              style: TextStyle(color: governmentMutedText(context)),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: _openNearbyOffices,
              icon: const Icon(Icons.location_on_outlined),
              label: const Text('Find nearby offices'),
            ),
          ],
        ),
      );
    }

    final first = _nearbyOffices.first;
    final firstPoint = LatLng(first.latitude, first.longitude);
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: governmentBorder(context)),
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
                        initialCenter: firstPoint,
                        initialZoom: 13.5,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.pakistanone',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _mapCenter,
                              width: 48,
                              height: 48,
                              child: const Icon(
                                Icons.person_pin_circle_rounded,
                                color: AppColors.info,
                                size: 36,
                              ),
                            ),
                            ..._nearbyOffices.map(
                              (office) => Marker(
                                point: LatLng(
                                  office.latitude,
                                  office.longitude,
                                ),
                                width: 52,
                                height: 52,
                                child: GestureDetector(
                                  onTap: _openNearbyOffices,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.account_balance_rounded,
                                      color: Colors.white,
                                      size: 25,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: FloatingActionButton.small(
                      heroTag: 'government-service-recenter',
                      tooltip: 'Recenter on my location',
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      foregroundColor: AppColors.primary,
                      onPressed: () => _loadNearbyOffices(recenterOnUser: true),
                      child: const Icon(Icons.my_location_rounded),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _openNearbyOffices,
                  icon: const Icon(Icons.location_on_outlined),
                  label: Text('Find nearby offices (${_nearbyOffices.length})'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isPrimary;
  final bool isLoading;

  const _ServiceActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    child: isPrimary
        ? FilledButton(
            onPressed: isLoading ? null : onTap,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 18),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
          )
        : OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              side: BorderSide(color: governmentBorder(context)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
  );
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
  Widget build(BuildContext context) => GovernmentSectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: governmentTint(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}

class _InformationRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InformationRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20, color: governmentMutedText(context)),
      const SizedBox(width: 11),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: governmentMutedText(context),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _WorkflowPreview extends StatelessWidget {
  final List<String> steps;
  const _WorkflowPreview({required this.steps});

  @override
  Widget build(BuildContext context) => Column(
    children: List.generate(
      steps.length,
      (index) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (index < steps.length - 1)
                Container(
                  width: 2,
                  height: 30,
                  color: governmentBorder(context),
                ),
            ],
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(steps[index], style: const TextStyle(height: 1.35)),
            ),
          ),
        ],
      ),
    ),
  );
}

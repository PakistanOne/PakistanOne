import 'package:flutter/material.dart';

import 'package:pakistanone/features/placeholder_modules/screens/module_service_nav.dart';

const _govGreen = Color(0xFF075E45);
const _govMint = Color(0xFFE8F4EF);
const _ink = Color(0xFF17231E);

class GovernmentServicesScreen extends StatefulWidget {
  const GovernmentServicesScreen({super.key});

  @override
  State<GovernmentServicesScreen> createState() =>
      _GovernmentServicesScreenState();
}

class _GovernmentServicesScreenState extends State<GovernmentServicesScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  String _query = '';

  static const _services = <_GovService>[
    _GovService(
      'CNIC Services',
      'Apply, renew or track your identity card',
      Icons.badge_outlined,
      'NADRA',
      Color(0xFFE8F4EF),
    ),
    _GovService(
      'Passport',
      'Apply online and track your passport',
      Icons.menu_book_rounded,
      'DGIP',
      Color(0xFFE3F4EB),
    ),
    _GovService(
      'Driving Licence',
      'Learner permit, renewal and verification',
      Icons.credit_card_rounded,
      'DLIMS',
      Color(0xFFEDF8F2),
    ),
    _GovService(
      'FBR Tax Services',
      'NTN registration, returns and verification',
      Icons.receipt_long_rounded,
      'FBR',
      Color(0xFFE5F3EB),
    ),
    _GovService(
      'Vehicle Services',
      'Registration, transfer and token tax',
      Icons.directions_car_filled_outlined,
      'Excise',
      Color(0xFFEAF7F0),
    ),
    _GovService(
      'Land Records',
      'Access property and ownership records',
      Icons.landscape_outlined,
      'PLRA',
      Color(0xFFE1F1E8),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = _services
        .where(
          (item) =>
              item.title.toLowerCase().contains(_query.toLowerCase()) ||
              item.subtitle.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF0F1F1A)
          : const Color(0xFFF7FAF8),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _header(context)),
            const SliverPadding(
              padding: EdgeInsets.only(top: 16),
              sliver: SliverToBoxAdapter(
                child: ModuleServiceNav(
                  selected: 'Government',
                  accent: _govGreen,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
              sliver: SliverToBoxAdapter(child: _portalHero()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              sliver: SliverToBoxAdapter(
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search CNIC, passport, tax...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: _govGreen,
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF172E26)
                        : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFDDE8E2)),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Government services',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                        ),
                      ),
                    ),
                    Text(
                      '${results.length} services',
                      style: const TextStyle(
                        color: Color(0xFF738078),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (results.isEmpty)
              const SliverFillRemaining(
                child: Center(child: Text('No matching service found')),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 30),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final animation = CurvedAnimation(
                      parent: _controller,
                      curve: Interval(
                        (index * .08).clamp(0.0, .7).toDouble(),
                        1,
                        curve: Curves.easeOutCubic,
                      ),
                    );
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, .16),
                          end: Offset.zero,
                        ).animate(animation),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ServiceCard(service: results[index]),
                        ),
                      ),
                    );
                  }, childCount: results.length),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Theme.of(context).colorScheme.onSurface,
            size: 20,
          ),
        ),
        Expanded(
          child: Text(
            'Government Services',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        IconButton(
          onPressed: () => _showHelp(context),
          icon: const Icon(Icons.help_outline_rounded, color: _govGreen),
        ),
      ],
    ),
  );

  Widget _portalHero() => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: Stack(
      children: [
        Image.asset(
          'assets/images/dashboard/citizen_services.png',
          width: double.infinity,
          height: 185,
          fit: BoxFit.cover,
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, _govGreen.withValues(alpha: .92)],
              ),
            ),
          ),
        ),
        const Positioned(
          left: 18,
          right: 18,
          bottom: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GOVERNMENT PORTAL',
                style: TextStyle(
                  color: Color(0xFFC7F0DC),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Public services, simplified',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Verified federal and provincial services in one place',
                style: TextStyle(color: Colors.white70, fontSize: 11.5),
              ),
            ],
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: Colors.white,
                  size: 15,
                ),
                SizedBox(width: 5),
                Text(
                  'Verified',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  void _showHelp(BuildContext context) => showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (_) => const Padding(
      padding: EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Need help?',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 10),
          Text(
            'Choose a service to view requirements, processing time and the official next step. PakistanOne never asks for your government account password.',
          ),
        ],
      ),
    ),
  );
}

class _ServiceCard extends StatelessWidget {
  final _GovService service;
  const _ServiceCard({required this.service});
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF172E26)
        : Colors.white,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => _GovernmentServiceDetailScreen(service: service),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5ECE8)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF153D2D).withValues(alpha: .055),
              blurRadius: 18,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          children: [
            Hero(
              tag: 'gov-${service.title}',
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: service.tint,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(service.icon, color: _govGreen, size: 27),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          service.title,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                      ),
                      Text(
                        service.agency,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: _govGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    service.subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: Color(0xFF6C7871),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A099)),
          ],
        ),
      ),
    ),
  );
}

class _GovernmentServiceDetailScreen extends StatelessWidget {
  final _GovService service;
  const _GovernmentServiceDetailScreen({required this.service});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF0F1F1A)
        : const Color(0xFFF7FAF8),
    appBar: AppBar(
      backgroundColor: _govGreen,
      elevation: 0,
      foregroundColor: Colors.white,
      title: Text(service.title),
      centerTitle: true,
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [service.tint, Colors.white]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    children: [
                      Image.asset(
                        'assets/images/dashboard/citizen_services.png',
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                _govGreen.withValues(alpha: .52),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Hero(
                  tag: 'gov-${service.title}',
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Icon(service.icon, size: 35, color: _govGreen),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  service.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  service.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF64716A)),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _ServiceAction(
                  icon: Icons.add_card_rounded,
                  label: service.title == 'CNIC Services'
                      ? 'Apply new'
                      : 'Apply',
                  onTap: () =>
                      _showAction(context, service, 'Start application'),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _ServiceAction(
                  icon: Icons.autorenew_rounded,
                  label: 'Renew',
                  onTap: () => _showAction(context, service, 'Renew service'),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _ServiceAction(
                  icon: Icons.location_searching_rounded,
                  label: 'Track',
                  onTap: () =>
                      _showAction(context, service, 'Track application'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _InfoTile(
            icon: Icons.description_outlined,
            title: 'What you will need',
            text: service.requirements,
          ),
          _InfoTile(
            icon: Icons.grid_view_rounded,
            title: 'Available services',
            text: service.availableServices,
          ),
          _InfoTile(
            icon: Icons.schedule_rounded,
            title: 'Fee & processing time',
            text: '${service.fee}. ${service.processingTime}',
          ),
          _InfoTile(
            icon: Icons.route_outlined,
            title: 'Application process',
            text: service.process,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _govGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => _showOfficialPortal(context, service),
              icon: const Icon(Icons.arrow_outward_rounded),
              label: const Text(
                'Continue to official service',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _showOfficialPortal(
    BuildContext context,
    _GovService service,
  ) => showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: _govMint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: _govGreen,
              size: 29,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Continue with ${service.agency}',
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Keep your documents ready. PakistanOne will hand you over to the relevant official channel and will never request your portal password.',
            textAlign: TextAlign.center,
            style: TextStyle(height: 1.45, color: Color(0xFF64716A)),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _govGreen),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${service.agency} portal integration is ready to connect.',
                    ),
                  ),
                );
              },
              child: const Text('Open secure portal'),
            ),
          ),
        ],
      ),
    ),
  );

  void _showAction(BuildContext context, _GovService service, String action) =>
      showModalBottomSheet(
        context: context,
        showDragHandle: true,
        builder: (_) => Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                action,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                '${service.agency} ${service.title.toLowerCase()} service',
                style: const TextStyle(color: Color(0xFF64716A)),
              ),
              const SizedBox(height: 18),
              if (action.startsWith('Track'))
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Tracking ID',
                    prefixIcon: const Icon(Icons.numbers_rounded),
                    filled: true,
                    fillColor: const Color(0xFFF4F8F6),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                )
              else
                ...[
                  'Confirm service category',
                  'Prepare the listed documents',
                  'Complete biometric or identity verification',
                ].map(
                  (step) => Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          color: _govGreen,
                          size: 20,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            step,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF536159),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _govGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    action.startsWith('Track')
                        ? 'Check status'
                        : 'Continue securely',
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _ServiceAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ServiceAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE1EAE5)),
        ),
        child: Column(
          children: [
            Icon(icon, color: _govGreen, size: 23),
            const SizedBox(height: 7),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.text,
  });
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 11),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE5ECE8)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: _govMint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: _govGreen, size: 21),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                text,
                style: const TextStyle(
                  color: Color(0xFF6C7871),
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _GovService {
  final String title, subtitle, agency;
  final IconData icon;
  final Color tint;
  const _GovService(
    this.title,
    this.subtitle,
    this.icon,
    this.agency,
    this.tint,
  );

  String get availableServices => switch (title) {
    'CNIC Services' =>
      'New Smart CNIC • renewal and modification • lost-card duplicate • Family Registration Certificate • application tracking',
    'Passport' =>
      'New machine-readable passport • renewal • lost or damaged replacement • urgent processing • delivery tracking',
    'Driving Licence' =>
      'Learner permit • regular licence • renewal • duplicate card • online verification',
    'FBR Tax Services' =>
      'NTN registration • income-tax return • Active Taxpayer List check • PSID and tax payments',
    'Vehicle Services' =>
      'Registration verification • ownership transfer • token tax • smart-card tracking',
    _ =>
      'Ownership verification • Fard issuance • mutation tracking • land-record centre information',
  };

  String get requirements => switch (title) {
    'CNIC Services' =>
      'Original birth certificate or previous CNIC, parent or blood-relative CNIC, registered mobile number, and proof of address for residence changes.',
    'Passport' =>
      'Valid original CNIC or NICOP, previous passport for renewal, Child Registration Certificate for minors, and fee-payment confirmation.',
    'Driving Licence' =>
      'Original CNIC, recent photographs, medical certificate where required, and the existing licence for renewal or duplicate requests.',
    'FBR Tax Services' =>
      'Valid CNIC, mobile and email registered in your name, income and bank information, plus business details where applicable.',
    'Vehicle Services' =>
      'Original CNICs, registration book or smart card, transfer letter, biometric confirmation, and applicable tax documents.',
    _ =>
      'Owner CNIC, property or khewat details, proof of ownership, and authority letter when applying through a representative.',
  };

  String get fee => switch (title) {
    'CNIC Services' =>
      'Fees generally start around PKR 400 and vary by card type and urgency',
    'Passport' =>
      'Fees depend on pages, validity, and normal or urgent category',
    'Driving Licence' => 'Provincial test, card, and courier fees apply',
    'FBR Tax Services' =>
      'Registration and return filing are generally free on the official portal',
    _ => 'Fees and taxes are calculated by the relevant provincial authority',
  };

  String get processingTime => switch (title) {
    'CNIC Services' => 'Typical processing is 7–30 working days',
    'Passport' => 'Typical processing is 10–21 working days',
    'Driving Licence' =>
      'Learner permits may be same-day; cards can take up to 15 days',
    'FBR Tax Services' => 'Many online actions are completed the same day',
    'Vehicle Services' =>
      'Verification is instant; transfers can take 1–20 days',
    _ =>
      'Digital records may be instant; certified requests can take 1–14 days',
  };

  String get process => switch (title) {
    'CNIC Services' =>
      '1. Choose the identity service.  2. Prepare documents and complete biometrics.  3. Pay the NADRA fee.  4. Track delivery with your application ID.',
    'Passport' =>
      '1. Select validity, pages, and urgency.  2. Pay the passport fee.  3. Complete photograph and biometrics.  4. Track printing and delivery.',
    'Driving Licence' =>
      '1. Select province and service.  2. Generate the challan.  3. Complete signs, vision, or driving tests.  4. Track the licence card.',
    'FBR Tax Services' =>
      '1. Access IRIS.  2. Complete registration or return details.  3. Review the declaration.  4. Submit and save the acknowledgement.',
    'Vehicle Services' =>
      '1. Select province.  2. Verify owner and vehicle.  3. Complete biometrics and payment.  4. Track the updated registration.',
    _ =>
      '1. Search the land record.  2. Confirm owner and property details.  3. Request the certified record.  4. Pay and collect or download it.',
  };
}

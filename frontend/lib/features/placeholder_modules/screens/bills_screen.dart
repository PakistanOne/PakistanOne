import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:pakistanone/features/placeholder_modules/screens/module_service_nav.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/dashboard/services/service_activity_tracker.dart';

const _billBlue = Color(0xFF087A57);
const _billInk = Color(0xFF17231E);

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  static Widget lookup(String providerName) {
    final provider = _BillsScreenState.providers.firstWhere(
      (item) => item.title == providerName,
      orElse: () => _BillsScreenState.providers.first,
    );
    return _BillLookupScreen(provider: provider);
  }

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  String _query = '';
  static const providers = <_BillProvider>[
    _BillProvider(
      'Electricity',
      'IESCO, LESCO, K-Electric & more',
      Icons.bolt_rounded,
      Color(0xFFEAF7F0),
      Color(0xFF087A57),
    ),
    _BillProvider(
      'Gas',
      'SNGPL and SSGC',
      Icons.local_fire_department_rounded,
      Color(0xFFE3F4EB),
      Color(0xFF137A58),
    ),
    _BillProvider(
      'Water',
      'WASA and local authorities',
      Icons.water_drop_rounded,
      Color(0xFFEDF8F2),
      Color(0xFF20906A),
    ),
    _BillProvider(
      'Internet',
      'PTCL and broadband providers',
      Icons.wifi_rounded,
      Color(0xFFE5F3EB),
      Color(0xFF0B6C4D),
    ),
    _BillProvider(
      'Mobile',
      'Postpaid and prepaid services',
      Icons.phone_android_rounded,
      Color(0xFFEAF7F0),
      Color(0xFF138B5B),
    ),
    _BillProvider(
      'Education Fee',
      'Schools and universities',
      Icons.school_rounded,
      Color(0xFFE1F1E8),
      Color(0xFF176B50),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleProviders = providers
        .where(
          (provider) =>
              provider.title.toLowerCase().contains(_query.toLowerCase()) ||
              provider.subtitle.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF0F1F1A)
          : const Color(0xFFF7FAF8),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _header()),
            const SliverPadding(
              padding: EdgeInsets.only(top: 16),
              sliver: SliverToBoxAdapter(
                child: ModuleServiceNav(selected: 'Bills', accent: _billBlue),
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
                    hintText: 'Search electricity, gas, mobile...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: _billBlue,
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
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(18, 24, 18, 14),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Choose a bill type',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: _billInk,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 0),
              sliver: SliverToBoxAdapter(child: _billingOverview()),
            ),
            if (visibleProviders.isEmpty)
              const SliverPadding(
                padding: EdgeInsets.all(28),
                sliver: SliverToBoxAdapter(
                  child: Center(child: Text('No matching bill service found')),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final animation = CurvedAnimation(
                      parent: _controller,
                      curve: Interval(
                        (index * .08).clamp(0.0, .65).toDouble(),
                        1,
                        curve: Curves.easeOutBack,
                      ),
                    );
                    return ScaleTransition(
                      scale: Tween(begin: .88, end: 1.0).animate(animation),
                      child: FadeTransition(
                        opacity: animation,
                        child: _ProviderCard(provider: visibleProviders[index]),
                      ),
                    );
                  }, childCount: visibleProviders.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.12,
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 30),
              sliver: SliverToBoxAdapter(child: _recentCard(context)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() => Padding(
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
            'Bills & Payments',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none_rounded, color: _billBlue),
        ),
      ],
    ),
  );

  Widget _portalHero() => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: Stack(
      children: [
        Image.asset(
          'assets/images/dashboard/bills_payments.png',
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
                colors: [Colors.transparent, _billBlue.withValues(alpha: .94)],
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
                'BILLS & PAYMENTS PORTAL',
                style: TextStyle(
                  color: Color(0xFFC7F0DC),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Pay bills with confidence',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Fast, organized and securely protected',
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
                Icon(Icons.lock_outline_rounded, color: Colors.white, size: 15),
                SizedBox(width: 5),
                Text(
                  'Secure',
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

  Widget _recentCard(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Recent activity',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: _billInk,
        ),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5E9F1)),
        ),
        child: const Row(
          children: [
            CircleAvatar(
              backgroundColor: Color(0xFFEAF2FF),
              child: Icon(Icons.history_rounded, color: _billBlue),
            ),
            SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No payments yet',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _billInk,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Your paid bills will appear here.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF738097)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _billingOverview() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Your billing hub',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: _billInk,
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _BillStatCard(
              icon: Icons.calendar_month_outlined,
              label: 'Due this month',
              value: 'PKR 0',
              color: _billBlue,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: _BillStatCard(
              icon: Icons.check_circle_outline_rounded,
              label: 'Paid bills',
              value: '0',
              color: Color(0xFF138B5B),
            ),
          ),
        ],
      ),
      const SizedBox(height: 11),
      Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE3E8F1)),
        ),
        child: const Row(
          children: [
            CircleAvatar(
              backgroundColor: Color(0xFFFFF3D9),
              child: Icon(
                Icons.notifications_active_outlined,
                color: Color(0xFFE59A00),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Payment reminders',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: _billInk,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Save a consumer number to receive due-date reminders.',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF748095)),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA5B5)),
          ],
        ),
      ),
    ],
  );
}

class _ProviderCard extends StatelessWidget {
  final _BillProvider provider;
  const _ProviderCard({required this.provider});
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => ServiceActivityTracker.openNamed(
        context,
        key: 'bills:${provider.title.toLowerCase()}',
        module: 'Bills & Payments',
        title: provider.title,
        subtitle: provider.subtitle,
        routeName: RouteNames.billLookup(provider.title),
        iconKey: 'bill',
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5E9F1)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A3A72).withValues(alpha: .05),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'bill-${provider.title}',
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: provider.tint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(provider.icon, color: provider.color, size: 24),
              ),
            ),
            const Spacer(),
            Text(
              provider.title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: _billInk,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              provider.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                height: 1.25,
                color: Color(0xFF748095),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _BillStatCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  const _BillStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE3E8F1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .10),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: color, size: 19),
        ),
        const SizedBox(height: 11),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: _billInk,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: Color(0xFF748095)),
        ),
      ],
    ),
  );
}

class _BillLookupScreen extends StatefulWidget {
  final _BillProvider provider;
  const _BillLookupScreen({required this.provider});
  @override
  State<_BillLookupScreen> createState() => _BillLookupScreenState();
}

class _BillLookupScreenState extends State<_BillLookupScreen> {
  final _referenceController = TextEditingController();
  String? _error;
  @override
  void dispose() {
    _referenceController.dispose();
    super.dispose();
  }

  void _continue() {
    if (_referenceController.text.trim().length < 6) {
      setState(() => _error = 'Enter a valid reference or consumer number');
      return;
    }
    FocusScope.of(context).unfocus();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _BillPreview(
        provider: widget.provider,
        reference: _referenceController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF0F1F1A)
        : const Color(0xFFF7FAF8),
    appBar: AppBar(
      backgroundColor: _billBlue,
      elevation: 0,
      foregroundColor: Colors.white,
      centerTitle: true,
      title: Text('${widget.provider.title} bill'),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Hero(
              tag: 'bill-${widget.provider.title}',
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: widget.provider.tint,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  widget.provider.icon,
                  color: widget.provider.color,
                  size: 38,
                ),
              ),
            ),
          ),
          const SizedBox(height: 26),
          const Text(
            'Enter bill details',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: _billInk,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Use the reference number printed on your ${widget.provider.title.toLowerCase()} bill.',
            style: const TextStyle(color: Color(0xFF6E7B91), height: 1.4),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _referenceController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              labelText: 'Reference / consumer number',
              hintText: 'e.g. 12345678901234',
              errorText: _error,
              prefixIcon: const Icon(Icons.numbers_rounded),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFDDE3ED)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFDDE3ED)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: _billBlue, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: Color(0xFF748095),
              ),
              SizedBox(width: 7),
              Expanded(
                child: Text(
                  'We use this only to retrieve your bill.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF748095)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              onPressed: _continue,
              style: FilledButton.styleFrom(
                backgroundColor: _billBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Fetch bill',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _BillPreview extends StatelessWidget {
  final _BillProvider provider;
  final String reference;
  const _BillPreview({required this.provider, required this.reference});
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      22,
      4,
      22,
      MediaQuery.viewInsetsOf(context).bottom + 28,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: provider.tint,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check_rounded, color: provider.color),
        ),
        const SizedBox(height: 14),
        const Text(
          'Bill found',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: _billInk,
          ),
        ),
        const SizedBox(height: 5),
        Text(provider.title, style: const TextStyle(color: Color(0xFF748095))),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF6F8FC),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const Text(
                'AMOUNT DUE',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1,
                  color: Color(0xFF748095),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'PKR 4,860',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: _billInk,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Due 28 July 2026',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFFE2573E),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Divider(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Reference',
                    style: TextStyle(color: Color(0xFF748095)),
                  ),
                  Flexible(
                    child: Text(
                      reference,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Billing month',
                    style: TextStyle(color: Color(0xFF748095)),
                  ),
                  Text(
                    'July 2026',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const Divider(height: 24),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Status', style: TextStyle(color: Color(0xFF748095))),
                  Text(
                    'Ready for payment',
                    style: TextStyle(
                      color: Color(0xFF138B5B),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      _PaymentScreen(provider: provider, reference: reference),
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: _billBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Text('Continue to payment'),
          ),
        ),
      ],
    ),
  );
}

class _PaymentScreen extends StatefulWidget {
  final _BillProvider provider;
  final String reference;
  const _PaymentScreen({required this.provider, required this.reference});
  @override
  State<_PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<_PaymentScreen> {
  String _method = 'Card';
  bool _paying = false;

  Future<void> _pay() async {
    setState(() => _paying = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _paying = false);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        icon: const Icon(
          Icons.verified_rounded,
          color: Color(0xFF138B5B),
          size: 46,
        ),
        title: const Text('Payment ready'),
        content: const Text(
          'The secure payment gateway can be connected at this step. No real charge has been made.',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF0F1F1A)
        : const Color(0xFFF7FAF8),
    appBar: AppBar(
      backgroundColor: _billBlue,
      title: const Text('Confirm payment'),
      centerTitle: true,
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF123F91), Color(0xFF2476E8)],
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: _billBlue.withValues(alpha: .22),
                  blurRadius: 22,
                  offset: const Offset(0, 9),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(widget.provider.icon, color: Colors.white),
                    const SizedBox(width: 9),
                    Text(
                      '${widget.provider.title} bill',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'PKR 4,860',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 31,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Reference ${widget.reference}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .72),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Payment method',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _billInk,
            ),
          ),
          const SizedBox(height: 12),
          ...['Card', 'Mobile wallet', 'Bank account'].map(
            (method) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _method == method
                      ? _billBlue
                      : const Color(0xFFE0E5EF),
                ),
              ),
              child: ListTile(
                onTap: () => setState(() => _method = method),
                title: Text(
                  method,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                leading: Icon(
                  method == 'Card'
                      ? Icons.credit_card_rounded
                      : method == 'Mobile wallet'
                      ? Icons.account_balance_wallet_outlined
                      : Icons.account_balance_outlined,
                  color: _billBlue,
                ),
                trailing: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 23,
                  height: 23,
                  decoration: BoxDecoration(
                    color: _method == method ? _billBlue : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _method == method
                          ? _billBlue
                          : const Color(0xFFB8C1CF),
                      width: 1.5,
                    ),
                  ),
                  child: _method == method
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 15,
                        )
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.lock_outline_rounded, color: _billBlue, size: 19),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Payment information is protected with secure processing.',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF405574)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _billBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: _paying ? null : _pay,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _paying
                    ? const SizedBox(
                        key: ValueKey('loading'),
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Pay PKR 4,860',
                        key: ValueKey('label'),
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _BillProvider {
  final String title, subtitle;
  final IconData icon;
  final Color tint, color;
  const _BillProvider(
    this.title,
    this.subtitle,
    this.icon,
    this.tint,
    this.color,
  );
}

import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:pakistanone/shared/widgets/module_assistant_button.dart';

import 'package:pakistanone/features/placeholder_modules/screens/module_service_nav.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/dashboard/services/service_activity_tracker.dart';
import 'package:pakistanone/features/bills/finance_hub_screen.dart';
import 'package:pakistanone/features/bills/bills_view_switch.dart';
import 'package:pakistanone/features/bills/payment_help_screen.dart';

const _billBlue = Color(0xFF087A57);
const _billInk = Color(0xFF17231E);

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  static Widget lookup(String providerName) {
    return FinanceHubScreen(initialProvider: providerName);
  }

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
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
    final visibleProviders = providers;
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
              padding: const EdgeInsets.only(top: 14),
              sliver: SliverToBoxAdapter(
                child: BillsViewSwitch(
                  mapSelected: false,
                  onSwitch: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PaymentHelpScreen(
                        initialTab: 1,
                        showDashboardSwitch: true,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
              sliver: SliverToBoxAdapter(child: _portalHero()),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(18, 20, 18, 8),
              sliver: SliverToBoxAdapter(
                child: AppText(
                  'Choose a bill type',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: _billInk,
                  ),
                ),
              ),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(18, 0, 18, 10),
              sliver: SliverToBoxAdapter(
                child: AppText(
                  'Selecting a type opens the same bill manager with the form ready.',
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
              sliver: SliverToBoxAdapter(
                child: Card(
                  color: const Color(0xFFE8F4EF),
                  child: ListTile(
                    leading: const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: _billBlue,
                    ),
                    title: const AppText('Bills and money manager'),
                    subtitle: const AppText(
                      'All bills, money, budgets and savings',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FinanceHubScreen(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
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
                  childAspectRatio: 2.15,
                ),
              ),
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
          child: AppText(
            'Bills & Payments',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const ModuleAssistantButton(
          module: 'auth/finance',
          title: 'Bills AI Assistant',
          greeting:
              'Ask about saved bill amounts, due dates, or general topics. Your question and limited bill details are used to generate replies.',
          hint: 'Ask about bills or payments…',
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
          height: 130,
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
              AppText(
                'BILLS & MONEY',
                style: TextStyle(
                  color: Color(0xFFC7F0DC),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              SizedBox(height: 5),
              AppText(
                'Stay ahead of every bill',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 4),
              AppText(
                'Track due dates and spending in one place',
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
                AppText(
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
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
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
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: provider.tint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(provider.icon, color: provider.color, size: 21),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText(
                    provider.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: _billInk,
                    ),
                  ),
                  AppText(
                    'Add bill',
                    style: TextStyle(fontSize: 10, color: provider.color),
                  ),
                ],
              ),
            ),
          ],
        ),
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

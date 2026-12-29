import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:pakistanone/core/network/api_config.dart';
import 'package:pakistanone/features/islamic/screens/mosque_manager_registration_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:pakistanone/core/providers/app_settings_provider.dart';
import 'package:pakistanone/features/auth/providers/auth_provider.dart';
import 'package:pakistanone/core/routing/route_names.dart';
import 'package:pakistanone/features/dashboard/screens/saved_services_screen.dart';

const _green = Color(0xFF087A57);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _displayName, _email;
  String _phone = '+92 300 0000000';
  String _city = 'Pakistan';
  int _avatarStyle = 0;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final name =
        _displayName ??
        (user?.fullName.trim().isNotEmpty == true
            ? user!.fullName
            : 'PakistanOne User');
    final email =
        _email ??
        (user?.email.trim().isNotEmpty == true
            ? user!.email
            : 'Complete your email');
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _ProfileHeader(
              name: name,
              email: email,
              avatarStyle: _avatarStyle,
              onBack: () => Navigator.maybePop(context),
              onPhoto: _changePhoto,
              onEdit: () => _editProfile(name, email),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
            sliver: SliverList.list(
              children: [
                _CompletionCard(
                  name: name,
                  phone: _phone,
                  city: _city,
                  onComplete: () => _editProfile(name, email),
                ),
                const SizedBox(height: 20),
                const _SectionTitle('Account'),
                _SettingsGroup(
                  children: [
                    _MenuTile(
                      icon: Icons.person_outline_rounded,
                      title: 'Personal information',
                      subtitle: 'Name, email, phone and city',
                      onTap: () => _editProfile(name, email),
                    ),
                    _MenuTile(
                      icon: Icons.badge_outlined,
                      title: 'E-Identity',
                      subtitle: 'CNIC and citizen identity details',
                      onTap: () =>
                          Navigator.pushNamed(context, RouteNames.eIdentity),
                    ),
                    _MenuTile(
                      icon: Icons.contacts_outlined,
                      title: 'Emergency Contacts',
                      subtitle: 'Official helplines and your Safety Network',
                      onTap: () => Navigator.pushNamed(
                        context,
                        RouteNames.emergencyContacts,
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.mosque_outlined,
                      title: 'Mosque manager roles',
                      subtitle: 'View registrations and manage Jamaat timings',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MosqueManagerDirectory(
                            apiGatewayUrl: ApiConfig.gatewayUrl,
                          ),
                        ),
                      ),
                    ),
                    if (user?.role == 'admin')
                      _MenuTile(
                        icon: Icons.admin_panel_settings_outlined,
                        title: 'Alerts Admin',
                        subtitle: 'Review users, announcements and reports',
                        onTap: () => Navigator.pushNamed(
                          context,
                          RouteNames.alertsAdmin,
                        ),
                      ),
                    _MenuTile(
                      icon: Icons.bookmark_border_rounded,
                      title: 'Saved services',
                      subtitle: 'Your bookmarked services and institutes',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SavedServicesScreen(),
                        ),
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.history_rounded,
                      title: 'Activity & payments',
                      subtitle: 'Applications, bills and recent activity',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const _ActivityScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const _SectionTitle('Preferences'),
                _SettingsGroup(
                  children: [
                    _MenuTile(
                      icon: Icons.dark_mode_outlined,
                      title: 'Appearance',
                      subtitle: _themeLabel(
                        context.watch<AppSettingsProvider>().themeMode,
                      ),
                      onTap: _showAppearance,
                    ),
                    _MenuTile(
                      icon: Icons.notifications_none_rounded,
                      title: 'Notifications',
                      subtitle: 'Reminders, news and service updates',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const _NotificationSettingsScreen(),
                        ),
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.language_rounded,
                      title: 'Language',
                      subtitle: context.watch<AppSettingsProvider>().isUrdu
                          ? 'اردو'
                          : 'English',
                      onTap: _showLanguage,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const _SectionTitle('Privacy & security'),
                _SettingsGroup(
                  children: [
                    _MenuTile(
                      icon: Icons.lock_outline_rounded,
                      title: 'Security',
                      subtitle: 'Password, biometrics and active sessions',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const _SecurityScreen(),
                        ),
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy controls',
                      subtitle: 'Visibility and data preferences',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const _PrivacyScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const _SectionTitle('Support'),
                _SettingsGroup(
                  children: [
                    _MenuTile(
                      icon: Icons.help_outline_rounded,
                      title: 'Help centre',
                      subtitle: 'Guides and frequently asked questions',
                      onTap: () => _openInfo(
                        'Help centre',
                        'Find guidance for accounts, public services, education and bill payments.',
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'Contact support',
                      subtitle: 'Tell us how we can help',
                      onTap: () => _openInfo(
                        'Contact support',
                        'Support messaging can be connected here. Please never include passwords or OTP codes.',
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.info_outline_rounded,
                      title: 'About PakistanOne',
                      subtitle: 'Version 1.0.0 · Terms and policies',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const _AboutScreen()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: _confirmLogout,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFC43D3D),
                      side: const BorderSide(color: Color(0xFFF0CACA)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.logout_rounded),
                    label: const AppText(
                      'Sign out',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: AppText(
                    'PakistanOne · One nation, one platform',
                    style: TextStyle(fontSize: 10.5, color: Color(0xFF8A9690)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'Light mode',
    ThemeMode.dark => 'Dark mode',
    _ => 'Use device setting',
  };

  void _changePhoto() => showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'Profile photo',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE8F4EF),
              child: Icon(Icons.photo_library_outlined, color: _green),
            ),
            title: const AppText('Choose from gallery'),
            subtitle: const AppText('Connects to your device photo picker'),
            onTap: () {
              Navigator.pop(context);
              _chooseAvatarStyle();
            },
          ),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFEAF1FB),
              child: Icon(Icons.camera_alt_outlined, color: Color(0xFF165DCC)),
            ),
            title: const AppText('Take a photo'),
            subtitle: const AppText('Connects to your device camera'),
            onTap: () {
              Navigator.pop(context);
              _chooseAvatarStyle();
            },
          ),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFFECEC),
              child: Icon(
                Icons.delete_outline_rounded,
                color: Color(0xFFC43D3D),
              ),
            ),
            title: const AppText('Remove current photo'),
            onTap: () {
              setState(() => _avatarStyle = 0);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    ),
  );

  void _chooseAvatarStyle() => showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppText(
            'Choose an avatar style',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              4,
              (index) => GestureDetector(
                onTap: () {
                  setState(() => _avatarStyle = index + 1);
                  Navigator.pop(context);
                },
                child: _Avatar(style: index + 1, radius: 30),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _editProfile(String name, String email) async {
    final result = await Navigator.push<_ProfileData>(
      context,
      MaterialPageRoute(
        builder: (_) => _EditProfileScreen(
          initial: _ProfileData(name, email, _phone, _city),
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _displayName = result.name;
      _email = result.email;
      _phone = result.phone;
      _city = result.city;
    });
  }

  void _showAppearance() => showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final settings = sheetContext.watch<AppSettingsProvider>();
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppText(
              'Appearance',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const AppText(
              'Choose how PakistanOne looks on this device.',
              style: TextStyle(color: Color(0xFF718079)),
            ),
            const SizedBox(height: 14),
            ...[
              (
                ThemeMode.system,
                'System default',
                Icons.brightness_auto_outlined,
              ),
              (ThemeMode.light, 'Light mode', Icons.light_mode_outlined),
              (ThemeMode.dark, 'Dark mode', Icons.dark_mode_outlined),
            ].map(
              (item) => ListTile(
                onTap: () => settings.setThemeMode(item.$1),
                title: AppText(
                  item.$2,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                leading: Icon(item.$3, color: _green),
                trailing: Icon(
                  settings.themeMode == item.$1
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: settings.themeMode == item.$1
                      ? _green
                      : const Color(0xFF9AA49F),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  void _showLanguage() => showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppText(
            'Language',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 15),
          for (final language in const [('en', 'English'), ('ur', 'اردو')])
            ListTile(
              title: AppText(language.$2),
              trailing:
                  context.watch<AppSettingsProvider>().locale.languageCode ==
                      language.$1
                  ? const Icon(Icons.check_circle_rounded, color: _green)
                  : null,
              onTap: () {
                context.read<AppSettingsProvider>().setLocale(
                  Locale(language.$1),
                );
                Navigator.pop(context);
              },
            ),
        ],
      ),
    ),
  );

  void _openInfo(String title, String body) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => _SimpleInfoScreen(title: title, body: body),
    ),
  );

  void _confirmLogout() => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      icon: const Icon(Icons.logout_rounded, color: Color(0xFFC43D3D)),
      title: const AppText('Sign out?'),
      content: const AppText(
        'You will need to sign in again to access your account and secure activity.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const AppText('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFC43D3D),
          ),
          onPressed: () async {
            Navigator.pop(context);
            await context.read<AuthProvider>().logout();
            if (!mounted) return;
            Navigator.pushNamedAndRemoveUntil(
              context,
              RouteNames.login,
              (_) => false,
            );
          },
          child: const AppText('Sign out'),
        ),
      ],
    ),
  );
}

class _ProfileHeader extends StatelessWidget {
  final String name, email;
  final int avatarStyle;
  final VoidCallback onBack, onPhoto, onEdit;
  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.avatarStyle,
    required this.onBack,
    required this.onPhoto,
    required this.onEdit,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 25),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFF064A38), Color(0xFF0B8B62)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
    ),
    child: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const Expanded(
                child: AppText(
                  'Profile',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Stack(
            clipBehavior: Clip.none,
            children: [
              _Avatar(style: avatarStyle, radius: 47),
              Positioned(
                right: -4,
                bottom: 1,
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onPhoto,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.camera_alt_rounded,
                        color: _green,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppText(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          AppText(
            email,
            style: TextStyle(
              color: Colors.white.withValues(alpha: .76),
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: Colors.white,
                  size: 16,
                ),
                SizedBox(width: 7),
                AppText(
                  'PakistanOne member',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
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

class _Avatar extends StatelessWidget {
  final int style;
  final double radius;
  const _Avatar({required this.style, required this.radius});
  static const colors = [
    Color(0xFFEAF7F0),
    Color(0xFFDDEBFF),
    Color(0xFFFFE7D6),
    Color(0xFFF0E5FF),
    Color(0xFFE2F5F5),
  ];
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: Colors.white,
    child: CircleAvatar(
      radius: radius - 4,
      backgroundColor: colors[style.clamp(0, 4)],
      child: Icon(
        style == 0
            ? Icons.person_rounded
            : [
                Icons.face_rounded,
                Icons.sentiment_satisfied_alt_rounded,
                Icons.person_4_rounded,
                Icons.face_3_rounded,
              ][style - 1],
        size: radius,
        color: const Color(0xFF176B50),
      ),
    ),
  );
}

class _CompletionCard extends StatelessWidget {
  final String name, phone, city;
  final VoidCallback onComplete;
  const _CompletionCard({
    required this.name,
    required this.phone,
    required this.city,
    required this.onComplete,
  });
  @override
  Widget build(BuildContext context) {
    final complete = !phone.contains('0000000') && city != 'Pakistan';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: .4),
        ),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 52,
                height: 52,
                child: CircularProgressIndicator(
                  value: complete ? 1 : .65,
                  strokeWidth: 5,
                  backgroundColor: const Color(0xFFDDE7E2),
                  color: _green,
                ),
              ),
              AppText(
                complete ? '100%' : '65%',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  complete ? 'Profile complete' : 'Complete your profile',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                AppText(
                  complete
                      ? 'Your account details are up to date.'
                      : 'Add your phone and city for better services.',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF748079),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onComplete,
            child: AppText(complete ? 'Edit' : 'Complete'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 0, 4, 9),
    child: AppText(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: Color(0xFF6E7A74),
      ),
    ),
  );
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  const _SettingsGroup({required this.children});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: Theme.of(context).dividerColor.withValues(alpha: .35),
      ),
    ),
    child: Column(
      children: List.generate(
        children.length * 2 - 1,
        (i) => i.isEven
            ? children[i ~/ 2]
            : Divider(
                height: 1,
                indent: 64,
                color: Theme.of(context).dividerColor.withValues(alpha: .35),
              ),
      ),
    ),
  );
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
    leading: Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: _green.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: _green, size: 20),
    ),
    title: AppText(
      title,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
    ),
    subtitle: AppText(
      subtitle,
      style: const TextStyle(fontSize: 10.5, color: Color(0xFF7A8680)),
    ),
    trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA49F)),
  );
}

class _ProfileData {
  final String name, email, phone, city;
  const _ProfileData(this.name, this.email, this.phone, this.city);
}

class _EditProfileScreen extends StatefulWidget {
  final _ProfileData initial;
  const _EditProfileScreen({required this.initial});
  @override
  State<_EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<_EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name, _email, _phone, _city;
  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initial.name);
    _email = TextEditingController(text: widget.initial.email);
    _phone = TextEditingController(text: widget.initial.phone);
    _city = TextEditingController(text: widget.initial.city);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const AppText('Edit profile'),
      backgroundColor: Colors.transparent,
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const AppText(
            'Personal details',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const AppText(
            'Keep your information accurate for personalized services.',
            style: TextStyle(color: Color(0xFF748079)),
          ),
          const SizedBox(height: 24),
          _field(_name, 'Full name', Icons.person_outline_rounded),
          const SizedBox(height: 13),
          _field(_email, 'Email address', Icons.email_outlined, email: true),
          const SizedBox(height: 13),
          _field(_phone, 'Phone number', Icons.phone_outlined),
          const SizedBox(height: 13),
          _field(_city, 'City', Icons.location_city_outlined),
          const SizedBox(height: 26),
          SizedBox(
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () {
                if (_formKey.currentState?.validate() != true) return;
                Navigator.pop(
                  context,
                  _ProfileData(
                    _name.text.trim(),
                    _email.text.trim(),
                    _phone.text.trim(),
                    _city.text.trim(),
                  ),
                );
              },
              child: const AppText(
                'Save changes',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool email = false,
  }) => TextFormField(
    controller: controller,
    keyboardType: email ? TextInputType.emailAddress : TextInputType.text,
    validator: (v) => v == null || v.trim().isEmpty
        ? '$label is required'
        : email && !v.contains('@')
        ? 'Enter a valid email'
        : null,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

class _NotificationSettingsScreen extends StatelessWidget {
  const _NotificationSettingsScreen();
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettingsProvider>();
    return _SettingsScaffold(
      title: 'Notifications',
      children: [
        SwitchListTile(
          value: s.pushNotifications,
          onChanged: s.setPushNotifications,
          title: const AppText('Push notifications'),
          subtitle: const AppText('Allow PakistanOne notifications'),
        ),
        SwitchListTile(
          value: s.serviceUpdates,
          onChanged: s.setServiceUpdates,
          title: const AppText('Service updates'),
          subtitle: const AppText('Government and education updates'),
        ),
        SwitchListTile(
          value: s.billReminders,
          onChanged: s.setBillReminders,
          title: const AppText('Bill reminders'),
          subtitle: const AppText('Due-date and payment alerts'),
        ),
      ],
    );
  }
}

class _SecurityScreen extends StatelessWidget {
  const _SecurityScreen();
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettingsProvider>();
    return _SettingsScaffold(
      title: 'Security',
      children: [
        ListTile(
          leading: const Icon(Icons.contacts_outlined),
          title: const AppText('Emergency Contacts'),
          subtitle: const AppText('Official helplines and your Safety Network'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () =>
              Navigator.pushNamed(context, RouteNames.emergencyContacts),
        ),
        SwitchListTile(
          value: s.biometricLock,
          onChanged: s.setBiometricLock,
          title: const AppText('Biometric app lock'),
          subtitle: const AppText('Require fingerprint or face verification'),
        ),
        _ActionListTile(
          icon: Icons.password_rounded,
          title: 'Change password',
          subtitle: 'Update your account password',
        ),
        _ActionListTile(
          icon: Icons.devices_rounded,
          title: 'Active sessions',
          subtitle: 'Review devices signed into your account',
        ),
        const _ActionListTile(
          icon: Icons.shield_outlined,
          title: 'Security tips',
          subtitle: 'Never share passwords or OTP codes',
        ),
      ],
    );
  }
}

class _PrivacyScreen extends StatelessWidget {
  const _PrivacyScreen();
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettingsProvider>();
    return _SettingsScaffold(
      title: 'Privacy',
      children: [
        SwitchListTile(
          value: s.profileDiscoverable,
          onChanged: s.setProfileDiscoverable,
          title: const AppText('Discoverable profile'),
          subtitle: const AppText('Allow personalized service discovery'),
        ),
        const _ActionListTile(
          icon: Icons.download_outlined,
          title: 'Download my data',
          subtitle: 'Request a copy of your account information',
        ),
        const _ActionListTile(
          icon: Icons.delete_outline_rounded,
          title: 'Delete account',
          subtitle: 'Permanently remove your PakistanOne account',
          destructive: true,
        ),
      ],
    );
  }
}

class _ActivityScreen extends StatelessWidget {
  const _ActivityScreen();
  @override
  Widget build(BuildContext context) => const _SettingsScaffold(
    title: 'Activity & payments',
    children: [
      _ActivityTile(
        icon: Icons.receipt_long_outlined,
        title: 'Bills',
        text: 'No payments yet',
      ),
      _ActivityTile(
        icon: Icons.account_balance_outlined,
        title: 'Government applications',
        text: 'No applications yet',
      ),
      _ActivityTile(
        icon: Icons.school_outlined,
        title: 'Education',
        text: 'Your viewed institutes will appear here',
      ),
    ],
  );
}

class _AboutScreen extends StatelessWidget {
  const _AboutScreen();
  @override
  Widget build(BuildContext context) => _SettingsScaffold(
    title: 'About PakistanOne',
    children: [
      const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.public_rounded, color: _green, size: 54),
            SizedBox(height: 12),
            AppText(
              'PakistanOne',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: 6),
            AppText(
              'One nation, one platform',
              style: TextStyle(color: Color(0xFF748079)),
            ),
            SizedBox(height: 20),
            AppText(
              'PakistanOne brings public services, education, bills and everyday national resources into one organized experience.',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.55),
            ),
            SizedBox(height: 18),
            AppText(
              'Version 1.0.0',
              style: TextStyle(fontSize: 11, color: Color(0xFF8A9690)),
            ),
          ],
        ),
      ),
      const _ActionListTile(
        icon: Icons.description_outlined,
        title: 'Terms of service',
        subtitle: 'Read the terms for using PakistanOne',
      ),
      const _ActionListTile(
        icon: Icons.privacy_tip_outlined,
        title: 'Privacy policy',
        subtitle: 'How account information is handled',
      ),
      ListTile(
        leading: const Icon(Icons.cloud_outlined, color: _green),
        title: const AppText('Weather data'),
        subtitle: const AppText('Open-Meteo'),
        trailing: const Icon(Icons.open_in_new, size: 18),
        onTap: () => launchUrl(Uri.https('open-meteo.com', '/')),
      ),
    ],
  );
}

class _SimpleInfoScreen extends StatelessWidget {
  final String title, body;
  const _SimpleInfoScreen({required this.title, required this.body});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: AppText(title), backgroundColor: Colors.transparent),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.support_agent_rounded, color: _green, size: 62),
          const SizedBox(height: 20),
          AppText(
            title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          AppText(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF6D7973), height: 1.55),
          ),
        ],
      ),
    ),
  );
}

class _SettingsScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SettingsScaffold({required this.title, required this.children});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: AppText(title), backgroundColor: Colors.transparent),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [_SettingsGroup(children: children)],
    ),
  );
}

class _ActionListTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool destructive;
  const _ActionListTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.destructive = false,
  });
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: destructive ? const Color(0xFFC43D3D) : _green),
    title: AppText(
      title,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        color: destructive ? const Color(0xFFC43D3D) : null,
      ),
    ),
    subtitle: AppText(subtitle),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: AppText('$title can be connected to the account API.')),
    ),
  );
}

class _ActivityTile extends StatelessWidget {
  final IconData icon;
  final String title, text;
  const _ActivityTile({
    required this.icon,
    required this.title,
    required this.text,
  });
  @override
  Widget build(BuildContext context) => ListTile(
    leading: CircleAvatar(
      backgroundColor: _green.withValues(alpha: .10),
      child: Icon(icon, color: _green),
    ),
    title: AppText(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: AppText(text),
  );
}

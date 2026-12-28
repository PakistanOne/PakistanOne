import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pakistanone/shared/widgets/floating_assistant_button.dart';
import 'package:pakistanone/features/education/screens/best_university_screen.dart';
import 'package:pakistanone/features/education/screens/institutes_list_screen.dart';
import 'package:pakistanone/features/placeholder_modules/screens/module_service_nav.dart';
import 'package:pakistanone/features/education/screens/education_chat_screen.dart';
import 'package:pakistanone/features/education/screens/education_map_screen.dart';
import 'package:pakistanone/features/education/widgets/education_view_switch.dart';
import 'package:pakistanone/features/dashboard/models/service_shortcut.dart';
import 'package:pakistanone/features/dashboard/services/personalization_service.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

class EducationHomeScreen extends StatelessWidget {
  const EducationHomeScreen({super.key});

  Future<void> _openCategory(
    BuildContext context, {
    required String category,
    required String title,
  }) async {
    final shortcut = ServiceShortcut(
      key: 'education:$category',
      module: 'Education',
      title: title,
      subtitle: 'Education services',
      kind: 'educationCategory',
      targetId: category,
      iconKey: category,
    );
    try {
      await PersonalizationService.instance.addToQuickAccess(shortcut);
    } catch (_) {
      // Opening the education service should not depend on personalization.
    }
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            InstitutesListScreen(category: category, title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF0F1F1A)
          : const Color(0xFFF7FAF8),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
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
                        'Education Services',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    FloatingAssistantButton(
                      label: 'Education AI Assistant',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const EducationChatScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              const ModuleServiceNav(
                selected: 'Education',
                accent: Color(0xFF006B3C),
              ),
              const SizedBox(height: 14),
              EducationViewSwitch(
                onSwitch: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const EducationMapScreen()),
                ),
              ),
              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      Image.asset(
                        'assets/images/dashboard/education_campus.png',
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
                              colors: [
                                Colors.transparent,
                                const Color(0xFF006B3C).withValues(alpha: .92),
                              ],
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
                              'EDUCATION PORTAL',
                              style: TextStyle(
                                color: Color(0xFFBDE8D1),
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                            SizedBox(height: 5),
                            AppText(
                              'Learn, compare and choose your future',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            AppText(
                              'Institutes, recommendations and nearby options',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: _EducationSearchField(),
              ),

              const SizedBox(height: 22),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: AppText(
                  'Education services',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF17211C),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.62,
                  ),
                  children: [
                    _CategoryCard(
                      title: 'Universities',
                      subtitle: 'Compare programs and fees',
                      icon: Icons.account_balance,
                      backgroundColor: const Color(0xFFEAF7F0),
                      iconColor: const Color(0xFF006B3C),
                      onTap: () {
                        _openCategory(
                          context,
                          category: 'university',
                          title: 'Universities',
                        );
                      },
                    ),

                    _CategoryCard(
                      title: 'Colleges',
                      subtitle: 'Explore nearby colleges',
                      icon: Icons.apartment,
                      backgroundColor: const Color(0xFFEAF7F0),
                      iconColor: const Color(0xFF006B3C),
                      onTap: () {
                        _openCategory(
                          context,
                          category: 'college',
                          title: 'Colleges',
                        );
                      },
                    ),

                    _CategoryCard(
                      title: 'Schools',
                      subtitle: 'Find schools around you',
                      icon: Icons.school,
                      backgroundColor: const Color(0xFFEAF7F0),
                      iconColor: const Color(0xFF006B3C),
                      onTap: () {
                        _openCategory(
                          context,
                          category: 'school',
                          title: 'Schools',
                        );
                      },
                    ),

                    _CategoryCard(
                      title: 'Coaching Centres',
                      subtitle: 'Discover coaching academies',
                      icon: Icons.co_present,
                      backgroundColor: const Color(0xFFEAF7F0),
                      iconColor: const Color(0xFF006B3C),
                      onTap: () {
                        _openCategory(
                          context,
                          category: 'coaching',
                          title: 'Coaching Centres',
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: _BestUniversityCard(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EducationSearchField extends StatefulWidget {
  const _EducationSearchField();

  @override
  State<_EducationSearchField> createState() => _EducationSearchFieldState();
}

class _EducationSearchFieldState extends State<_EducationSearchField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openBestUniversity() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const BestUniversityScreen()),
    );
  }

  void _openList({
    required String category,
    required String title,
    required String searchText,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => InstitutesListScreen(
          category: category,
          title: title,
          initialSearch: searchText,
        ),
      ),
    );
  }

  void _runSearch() {
    final query = _controller.text.trim();

    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Please type something to search.')),
      );
      return;
    }

    final normalized = query.toLowerCase();

    if (normalized.contains('best') ||
        normalized.contains('match') ||
        normalized.contains('recommend')) {
      _openBestUniversity();
      return;
    }

    if (normalized.contains('college')) {
      _openList(
        category: 'college',
        title: 'Colleges',
        searchText:
            _categoryOnlySearch(normalized, const ['college', 'colleges'])
            ? ''
            : query,
      );
      return;
    }

    if (normalized.contains('school')) {
      _openList(
        category: 'school',
        title: 'Schools',
        searchText: _categoryOnlySearch(normalized, const ['school', 'schools'])
            ? ''
            : query,
      );
      return;
    }

    if (normalized.contains('coaching') ||
        normalized.contains('academy') ||
        normalized.contains('tuition')) {
      _openList(
        category: 'coaching',
        title: 'Coaching Centres',
        searchText:
            _categoryOnlySearch(normalized, const [
              'coaching',
              'coaching centre',
              'coaching centres',
              'academy',
              'academies',
              'tuition',
            ])
            ? ''
            : query,
      );
      return;
    }

    _openList(
      category: 'university',
      title: 'Universities',
      searchText:
          _categoryOnlySearch(normalized, const ['university', 'universities'])
          ? ''
          : query,
    );
  }

  bool _categoryOnlySearch(String normalized, List<String> words) {
    final compact = normalized.trim();
    return words.any((word) => compact == word);
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      textCapitalization: TextCapitalization.words,
      onSubmitted: (_) => _runSearch(),
      decoration: InputDecoration(
        hintText: 'Search institutes, programs, scholarships...'.tr(context),
        hintStyle: const TextStyle(color: Color(0xFF7B8580), fontSize: 14),
        prefixIcon: const Icon(Icons.search, color: Color(0xFF006B3C)),
        suffixIcon: IconButton(
          onPressed: _runSearch,
          icon: const Icon(
            Icons.arrow_forward_rounded,
            color: Color(0xFF006B3C),
          ),
        ),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF172E26)
            : Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE0E7E3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE0E7E3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF006B3C), width: 1.4),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: iconColor.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.028),
                blurRadius: 9,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.76),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: AppText(
                        title,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 12.2,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF17211C),
                        ),
                      ),
                    ),

                    const SizedBox(height: 5),

                    AppText(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.2,
                        height: 1.25,
                        color: Color(0xFF66716B),
                      ),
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
}

class _BestUniversityCard extends StatefulWidget {
  const _BestUniversityCard();

  @override
  State<_BestUniversityCard> createState() => _BestUniversityCardState();
}

class _BestUniversityCardState extends State<_BestUniversityCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _openBestUniversityScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const BestUniversityScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final value = _animationController.value;

        final arrowOffset = 3.0 * math.sin(value * math.pi * 2);

        return Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            onTap: _openBestUniversityScreen,
            borderRadius: BorderRadius.circular(24),
            splashColor: Colors.white.withValues(alpha: 0.15),
            child: Container(
              constraints: const BoxConstraints(minHeight: 158),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF006B3C).withValues(alpha: 0.18),
                    blurRadius: 22,
                    offset: const Offset(0, 9),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.network(
                        'https://images.unsplash.com/photo-1562774053-701939374585?auto=format&fit=crop&w=1200&q=80',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFF0B6D45),
                            child: const Center(
                              child: Icon(
                                Icons.account_balance_rounded,
                                color: Colors.white24,
                                size: 100,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xED003C24),
                              Color(0xC9006B3C),
                              Color(0x8F008B50),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                      ),
                    ),

                    Positioned(
                      top: -90,
                      bottom: -90,
                      left: -120 + (value * 560),
                      child: Transform.rotate(
                        angle: -0.28,
                        child: Container(
                          width: 54,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0),
                                Colors.white.withValues(alpha: 0.14),
                                Colors.white.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.18,
                                      ),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.auto_awesome_rounded,
                                        size: 13,
                                        color: Color(0xFFB9FFD4),
                                      ),
                                      SizedBox(width: 6),
                                      AppText(
                                        'SMART MATCHING',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9.5,
                                          letterSpacing: 0.55,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 12),

                                const AppText(
                                  'Find My Best University',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    height: 1.15,
                                  ),
                                ),

                                const SizedBox(height: 7),

                                const AppText(
                                  'Get university matches based on your marks, program and semester budget.',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Color(0xFFE6F5EC),
                                    fontSize: 12.5,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 12),

                          Transform.translate(
                            offset: Offset(arrowOffset, 0),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.14),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.arrow_forward_rounded,
                                color: Color(0xFF006B3C),
                                size: 23,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

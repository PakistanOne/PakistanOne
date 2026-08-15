import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'package:pakistanone/features/education/services/institutes_service.dart';
import 'package:pakistanone/features/education/screens/institute_detail_screen.dart';

class InstitutesListScreen extends StatefulWidget {
  final String category;
  final String title;
  final String initialSearch;

  const InstitutesListScreen({
    super.key,
    required this.category,
    required this.title,
    this.initialSearch = '',
  });

  @override
  State<InstitutesListScreen> createState() =>
      _InstitutesListScreenState();
}

class _InstitutesListScreenState
    extends State<InstitutesListScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController =
      TextEditingController();

  late final AnimationController _headerAnimationController;

  List<Institute> _allInstitutes = [];
  List<Institute> _visibleInstitutes = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    if (widget.initialSearch.trim().isNotEmpty) {
      _searchController.text = widget.initialSearch.trim();
    }

    _headerAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    _searchController.addListener(
      _filterInstitutes,
    );

    _loadInstitutes();
  }

  @override
  void dispose() {
    _headerAnimationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  IconData get _categoryIcon {
    switch (widget.category.toLowerCase()) {
      case 'university':
        return Icons.account_balance_rounded;
      case 'college':
        return Icons.apartment_rounded;
      case 'school':
        return Icons.school_rounded;
      default:
        return Icons.co_present_rounded;
    }
  }

  String get _categoryDescription {
    switch (widget.category.toLowerCase()) {
      case 'university':
        return 'Compare nearby universities, programs and fees.';
      case 'college':
        return 'Explore colleges arranged from nearest to farthest.';
      case 'school':
        return 'Discover schools closest to your current location.';
      default:
        return 'Find coaching centres and academies near you.';
    }
  }

  Future<Position> _getFastPosition() async {
    final lastKnownPosition =
        await Geolocator.getLastKnownPosition();

    if (lastKnownPosition != null) {
      return lastKnownPosition;
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
    );
  }

  Future<void> _loadInstitutes() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception(
          'Please turn on your phone location.',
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
          'Location permission is permanently denied. Enable it from app settings.',
        );
      }

      final position = await _getFastPosition();

      final institutes =
          await InstitutesService
              .fetchInstitutesByCategory(
        category: widget.category,
        userLatitude: position.latitude,
        userLongitude: position.longitude,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _allInstitutes = institutes;
        _visibleInstitutes = _filterList(
          institutes,
          _searchController.text,
        );
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
        _errorMessage = error
            .toString()
            .replaceFirst(
              'Exception: ',
              '',
            );
      });
    }
  }

  void _filterInstitutes() {
    setState(() {
      _visibleInstitutes = _filterList(
        _allInstitutes,
        _searchController.text,
      );
    });
  }

  List<Institute> _filterList(
    List<Institute> source,
    String searchText,
  ) {
    final query = searchText.trim().toLowerCase();

    if (query.isEmpty) {
      return List<Institute>.from(source);
    }

    return source.where((institute) {
      return institute.name.toLowerCase().contains(query) ||
          institute.city.toLowerCase().contains(query) ||
          institute.address.toLowerCase().contains(query) ||
          institute.category.toLowerCase().contains(query) ||
          institute.admissionInfo.toLowerCase().contains(query) ||
          institute.feeRange.toLowerCase().contains(query) ||
          _programsMatch(institute, query) ||
          _scholarshipsMatch(institute, query);
    }).toList();
  }

  bool _programsMatch(
    Institute institute,
    String query,
  ) {
    for (final program in institute.programs) {
      if (program is Map) {
        final name =
            program['name']?.toString().toLowerCase() ?? '';
        final field =
            program['field']?.toString().toLowerCase() ?? '';
        final fee =
            program['fee']?.toString().toLowerCase() ?? '';

        if (name.contains(query) ||
            field.contains(query) ||
            fee.contains(query)) {
          return true;
        }
      } else if (program.toString().toLowerCase().contains(query)) {
        return true;
      }
    }

    return false;
  }

  bool _scholarshipsMatch(
    Institute institute,
    String query,
  ) {
    for (final scholarship in institute.scholarships) {
      if (scholarship is Map) {
        final name =
            scholarship['name']?.toString().toLowerCase() ?? '';
        final type =
            scholarship['type']?.toString().toLowerCase() ?? '';
        final description = scholarship['description']
                ?.toString()
                .toLowerCase() ??
            '';

        if (name.contains(query) ||
            type.contains(query) ||
            description.contains(query)) {
          return true;
        }
      } else if (scholarship
          .toString()
          .toLowerCase()
          .contains(query)) {
        return true;
      }
    }

    return false;
  }

  String _resultHeading() {
    if (_isLoading) {
      return 'Finding nearby institutes';
    }

    final count = _visibleInstitutes.length;
    final singularTitle = widget.title.endsWith('s')
        ? widget.title.substring(
            0,
            widget.title.length - 1,
          )
        : widget.title;

    return count == 1
        ? '1 $singularTitle found'
        : '$count ${widget.title.toLowerCase()} found';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B3C),
        foregroundColor: Colors.white,
        surfaceTintColor: const Color(0xFF006B3C),
        elevation: 0,
        title: Text(
          widget.title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            onPressed:
                _isLoading
                    ? null
                    : _loadInstitutes,
            tooltip: 'Refresh',
            icon: const Icon(
              Icons.refresh_rounded,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: const Color(0xFF006B3C),
        onRefresh: _loadInstitutes,
        child: CustomScrollView(
          physics:
              const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.fromLTRB(
                  16,
                  14,
                  16,
                  0,
                ),
                child: _buildSearchField(),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.fromLTRB(
                  18,
                  18,
                  18,
                  12,
                ),
                child: _buildListHeading(),
              ),
            ),

            if (_isLoading)
              _buildSkeletonList()
            else if (_errorMessage != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildErrorState(),
              )
            else if (_visibleInstitutes.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(),
              )
            else
              SliverPadding(
                padding:
                    const EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  30,
                ),
                sliver: SliverList(
                  delegate:
                      SliverChildBuilderDelegate(
                    (context, index) {
                      if (index.isOdd) {
                        return const SizedBox(
                          height: 11,
                        );
                      }

                      final instituteIndex =
                          index ~/ 2;

                      final institute =
                          _visibleInstitutes[
                              instituteIndex];

                      return GestureDetector(
                        behavior:
                            HitTestBehavior.opaque,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  InstituteDetailScreen(
                                institute: institute,
                              ),
                            ),
                          );
                        },
                        child: _InstituteListCard(
                          institute: institute,
                          position:
                              instituteIndex + 1,
                        ),
                      );
                    },
                    childCount:
                        (_visibleInstitutes.length *
                                2) -
                            1,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
  final headerImageUrl =
      _allInstitutes.isNotEmpty
          ? _allInstitutes.first.imageUrl.trim()
          : '';

  return AnimatedBuilder(
    animation: _headerAnimationController,
    builder: (context, child) {
      final value =
          _headerAnimationController.value;

      final breathingScale =
          0.988 +
          ((math.sin(value * math.pi * 2) + 1) / 2) *
              0.012;

      return Container(
        margin: const EdgeInsets.fromLTRB(
          16,
          13,
          16,
          0,
        ),
        height: 142,
        decoration: BoxDecoration(
          borderRadius:
              BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: 0.09,
              ),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius:
              BorderRadius.circular(22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (headerImageUrl.isNotEmpty)
                Image.network(
                  _optimizedHeaderImageUrl(
                    headerImageUrl,
                  ),
                  fit: BoxFit.cover,
                  filterQuality:
                      FilterQuality.medium,
                  loadingBuilder: (
                    context,
                    child,
                    loadingProgress,
                  ) {
                    if (loadingProgress == null) {
                      return child;
                    }

                    return _headerFallback();
                  },
                  errorBuilder: (
                    context,
                    error,
                    stackTrace,
                  ) {
                    return _headerFallback();
                  },
                )
              else
                _headerFallback(),

              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xE6003922),
                      Color(0xB8006B3C),
                      Color(0x84117A50),
                    ],
                    begin:
                        Alignment.centerLeft,
                    end:
                        Alignment.centerRight,
                  ),
                ),
              ),

              Positioned(
                top: 11,
                left: 13,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color:
                        Colors.white.withValues(
                      alpha: 0.18,
                    ),
                    borderRadius:
                        BorderRadius.circular(30),
                    border: Border.all(
                      color:
                          Colors.white.withValues(
                        alpha: 0.22,
                      ),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize:
                        MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.my_location_rounded,
                        size: 10,
                        color: Colors.white,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'LIVE NEARBY RESULTS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8.2,
                          letterSpacing: 0.3,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Positioned(
                top: 10,
                right: 13,
                child: Container(
                  width: 37,
                  height: 37,
                  decoration: BoxDecoration(
                    color:
                        Colors.white.withValues(
                      alpha: 0.18,
                    ),
                    borderRadius:
                        BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          Colors.white.withValues(
                        alpha: 0.22,
                      ),
                    ),
                  ),
                  child: Icon(
                    _categoryIcon,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),

              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: Transform.scale(
                  scale: breathingScale,
                  alignment:
                      Alignment.centerLeft,
                  child: Column(
                    mainAxisSize:
                        MainAxisSize.min,
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Explore ${widget.title}',
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18.5,
                          height: 1.05,
                          fontWeight:
                              FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        _categoryDescription,
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                        style: const TextStyle(
                          color:
                              Color(0xFFF0FFF6),
                          fontSize: 10.2,
                          height: 1.3,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Container(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration:
                            BoxDecoration(
                          color: Colors.white
                              .withValues(
                            alpha: 0.18,
                          ),
                          borderRadius:
                              BorderRadius
                                  .circular(30),
                        ),
                        child: const Row(
                          mainAxisSize:
                              MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.near_me_rounded,
                              size: 10,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Sorted by distance',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 8.8,
                                fontWeight:
                                    FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
  String _optimizedHeaderImageUrl(
    String url,
  ) {
    final cleanUrl = url.trim();

    if (cleanUrl.contains(
          'res.cloudinary.com',
        ) &&
        cleanUrl.contains('/upload/')) {
      return cleanUrl.replaceFirst(
        '/upload/',
        '/upload/f_auto,q_auto,c_fill,w_1000,h_520/',
      );
    }

    return cleanUrl;
  }

  Widget _headerFallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF006B3C),
            Color(0xFF219565),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        _categoryIcon,
        color: Colors.white24,
        size: 88,
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.05,
            ),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        textCapitalization:
            TextCapitalization.words,
        decoration: InputDecoration(
          hintText:
              'Search by name, city or address',
          hintStyle: const TextStyle(
            fontSize: 12.5,
            color: Color(0xFF7C8781),
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF006B3C),
          ),
          suffixIcon:
              _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                      ),
                    ),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(17),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(17),
            borderSide: const BorderSide(
              color: Color(0xFFE0E9E3),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(17),
            borderSide: const BorderSide(
              color: Color(0xFF006B3C),
              width: 1.4,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListHeading() {
    return Row(
      children: [
        Expanded(
          child: Text(
            _resultHeading(),
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1C2922),
            ),
          ),
        ),

        if (!_isLoading &&
            _visibleInstitutes.isNotEmpty)
          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color:
                  const Color(0xFFE8F5ED),
              borderRadius:
                  BorderRadius.circular(30),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.sort_rounded,
                  size: 14,
                  color:
                      Color(0xFF006B3C),
                ),
                SizedBox(width: 5),
                Text(
                  'Distance',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        FontWeight.w700,
                    color:
                        Color(0xFF006B3C),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  SliverPadding _buildSkeletonList() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        16,
        0,
        16,
        30,
      ),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return Padding(
              padding:
                  const EdgeInsets.only(
                bottom: 11,
              ),
              child: Container(
                height: 106,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(18),
                  border: Border.all(
                    color:
                        const Color(0xFFE2EBE5),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      margin:
                          const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: const Color(
                          0xFFE8F1EB,
                        ),
                        borderRadius:
                            BorderRadius.circular(
                          14,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding:
                            const EdgeInsets
                                .fromLTRB(
                          0,
                          17,
                          15,
                          17,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            Container(
                              height: 12,
                              width: 150,
                              decoration:
                                  BoxDecoration(
                                color: const Color(
                                  0xFFE8F1EB,
                                ),
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                  10,
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 12,
                            ),
                            Container(
                              height: 10,
                              width: 112,
                              decoration:
                                  BoxDecoration(
                                color: const Color(
                                  0xFFE8F1EB,
                                ),
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                  10,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              height: 22,
                              width: 92,
                              decoration:
                                  BoxDecoration(
                                color: const Color(
                                  0xFFE8F1EB,
                                ),
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                  20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          childCount: 4,
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: Color(0xFFFFECEA),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFC0392B),
              size: 35,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Unable to load institutes',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF738078),
              height: 1.5,
            ),
          ),

          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: _loadInstitutes,
            icon: const Icon(
              Icons.refresh_rounded,
            ),
            label: const Text(
              'Try Again',
            ),
            style: FilledButton.styleFrom(
              backgroundColor:
                  const Color(0xFF006B3C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: Color(0xFFE5F4EB),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _categoryIcon,
              color:
                  const Color(0xFF006B3C),
              size: 34,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            _searchController.text.isEmpty
                ? 'No ${widget.title.toLowerCase()} found'
                : 'No matching institute found',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            _searchController.text.isEmpty
                ? 'There are currently no records available for this category.'
                : 'Try searching with a different name, city or address.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF738078),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _InstituteListCard
    extends StatelessWidget {
  final Institute institute;
  final int position;

  const _InstituteListCard({
    required this.institute,
    required this.position,
  });

  String _optimizedImageUrl(String url) {
    final cleanUrl = url.trim();

    if (cleanUrl.contains(
          'res.cloudinary.com',
        ) &&
        cleanUrl.contains('/upload/')) {
      return cleanUrl.replaceFirst(
        '/upload/',
        '/upload/f_auto,q_auto,c_fill,w_260,h_200/',
      );
    }

    return cleanUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 108,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFDDE7E1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.04,
            ),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            height: 84,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                    child:
                        _buildInstituteImage(),
                  ),
                ),

                Positioned(
                  left: 6,
                  top: 6,
                  child: Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color:
                          const Color(
                        0xFF006B3C,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      '$position',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight:
                            FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  institute.name,
                  maxLines: 2,
                  overflow:
                      TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    color: Color(0xFF19241E),
                  ),
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color:
                          Color(0xFF748078),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        institute.address.isNotEmpty
                            ? institute.address
                            : institute.city,
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.8,
                          color:
                              Color(0xFF748078),
                        ),
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                Row(
                  children: [
                    Container(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color:
                            const Color(
                          0xFFE8F5ED,
                        ),
                        borderRadius:
                            BorderRadius.circular(
                          30,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.near_me_rounded,
                            size: 12,
                            color:
                                Color(
                              0xFF006B3C,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            institute
                                .formattedDistance,
                            style: const TextStyle(
                              color:
                                  Color(
                                0xFF006B3C,
                              ),
                              fontSize: 9.8,
                              fontWeight:
                                  FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    Flexible(
                      child: Text(
                        institute.city,
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color:
                              Color(0xFF8B958F),
                          fontSize: 9.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstituteImage() {
    if (institute.imageUrl.trim().isEmpty) {
      return _imageFallback();
    }

    return Image.network(
      _optimizedImageUrl(
        institute.imageUrl,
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

        return Container(
          color: const Color(0xFFE5F4EB),
          alignment: Alignment.center,
          child: const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 1.8,
              color: Color(0xFF006B3C),
            ),
          ),
        );
      },
      errorBuilder: (
        context,
        error,
        stackTrace,
      ) {
        return _imageFallback();
      },
    );
  }

  Widget _imageFallback() {
    return Container(
      color: const Color(0xFFE5F4EB),
      alignment: Alignment.center,
      child: const Icon(
        Icons.account_balance_rounded,
        size: 30,
        color: Color(0xFF006B3C),
      ),
    );
  }
}
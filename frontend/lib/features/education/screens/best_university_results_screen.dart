import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';

class BestUniversityResultsScreen extends StatelessWidget {
  final List<Map<String, dynamic>> recommendations;
  final Map<String, dynamic> response;
  final double enteredBudget;
  final String desiredProgram;
  final String preferredCity;

  const BestUniversityResultsScreen({
    super.key,
    required this.recommendations,
    required this.response,
    required this.enteredBudget,
    required this.desiredProgram,
    required this.preferredCity,
  });

  num? _readNumber(
    Map<String, dynamic> item,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = item[key];

      if (value is num) {
        return value;
      }

      if (value != null) {
        final normalized = value
            .toString()
            .replaceAll(',', '')
            .replaceAll(RegExp(r'[^0-9.\-]'), '');
        final parsed = num.tryParse(normalized);
        if (parsed != null) {
          return parsed;
        }
      }
    }

    return null;
  }

  bool _isAboveBudget(Map<String, dynamic> item) {
    final withinBudget = item['withinBudget'];

    if (withinBudget is bool) {
      return !withinBudget;
    }

    final fee = _readNumber(
      item,
      const ['semesterFee', 'fee', 'programFee'],
    );

    if (fee == null || enteredBudget <= 0) {
      return false;
    }

    return fee > enteredBudget;
  }

  String _formatAmount(num? amount) {
    if (amount == null) {
      return 'Not available';
    }

    final value = amount.round().toString();
    final buffer = StringBuffer();

    for (var index = 0; index < value.length; index++) {
      final positionFromEnd = value.length - index;
      buffer.write(value[index]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }

    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final withinBudget = recommendations
        .where((item) => !_isAboveBudget(item))
        .toList();
    final fundingRequired = recommendations
        .where(_isAboveBudget)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B3C),
        foregroundColor: Colors.white,
        surfaceTintColor: const Color(0xFF006B3C),
        elevation: 0,
        titleSpacing: 0,
        title: const AppText(
          'Your University Matches',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 34),
        children: [
          _ResultsSummaryCard(
            total: recommendations.length,
            withinBudget: withinBudget.length,
            fundingRequired: fundingRequired.length,
            desiredProgram: desiredProgram,
            preferredCity: preferredCity,
            enteredBudget: enteredBudget,
            formatAmount: _formatAmount,
          ),
          const SizedBox(height: 20),
          if (recommendations.isEmpty)
            _EmptyResultsCard(response: response)
          else ...[
            if (withinBudget.isNotEmpty) ...[
              const _SectionTitle(
                icon: Icons.verified_rounded,
                title: 'Best matches within budget',
                subtitle:
                    'These universities fit your academic profile and entered semester budget.',
                color: Color(0xFF006B3C),
              ),
              const SizedBox(height: 12),
              ...withinBudget.asMap().entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _UniversityMatchCard(
                        rank: entry.key + 1,
                        recommendation: entry.value,
                        enteredBudget: enteredBudget,
                        fundingRequired: false,
                      ),
                    ),
                  ),
            ],
            if (fundingRequired.isNotEmpty) ...[
              if (withinBudget.isNotEmpty)
                const SizedBox(height: 6),
              const _SectionTitle(
                icon: Icons.workspace_premium_rounded,
                title: 'Academic matches needing funding',
                subtitle:
                    'These fit your academic profile, but the fee is above your budget. Consider scholarships or financial aid before applying.',
                color: Color(0xFFB56A00),
              ),
              const SizedBox(height: 12),
              ...fundingRequired.asMap().entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _UniversityMatchCard(
                        rank: withinBudget.length + entry.key + 1,
                        recommendation: entry.value,
                        enteredBudget: enteredBudget,
                        fundingRequired: true,
                      ),
                    ),
                  ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ResultsSummaryCard extends StatelessWidget {
  final int total;
  final int withinBudget;
  final int fundingRequired;
  final String desiredProgram;
  final String preferredCity;
  final double enteredBudget;
  final String Function(num?) formatAmount;

  const _ResultsSummaryCard({
    required this.total,
    required this.withinBudget,
    required this.fundingRequired,
    required this.desiredProgram,
    required this.preferredCity,
    required this.enteredBudget,
    required this.formatAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF005F36),
            Color(0xFF008B50),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF006B3C)
                .withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      '$total university matches found',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AppText(
                      '$withinBudget within budget • $fundingRequired may need funding',
                      style: const TextStyle(
                        color: Color(0xFFE1F4E9),
                        fontSize: 11.8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _SummaryChip(
                icon: Icons.school_outlined,
                text: desiredProgram,
              ),
              _SummaryChip(
                icon: Icons.location_on_outlined,
                text: preferredCity,
              ),
              _SummaryChip(
                icon: Icons.account_balance_wallet_outlined,
                text: 'PKR ${formatAmount(enteredBudget)}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SummaryChip({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: AppText(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10.8,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF17211C),
                ),
              ),
              const SizedBox(height: 3),
              AppText(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.3,
                  height: 1.4,
                  color: Color(0xFF748078),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UniversityMatchCard extends StatelessWidget {
  final int rank;
  final Map<String, dynamic> recommendation;
  final double enteredBudget;
  final bool fundingRequired;

  const _UniversityMatchCard({
    required this.rank,
    required this.recommendation,
    required this.enteredBudget,
    required this.fundingRequired,
  });

  String _text(
    List<dynamic> values, {
    String fallback = 'Not available',
  }) {
    for (final value in values) {
      if (value == null) {
        continue;
      }
      final text = value.toString().trim();
      if (text.isNotEmpty && text.toLowerCase() != 'null') {
        return text;
      }
    }
    return fallback;
  }

  num? _number(List<dynamic> values) {
    for (final value in values) {
      if (value is num) {
        return value;
      }
      if (value != null) {
        final normalized = value
            .toString()
            .replaceAll(',', '')
            .replaceAll(RegExp(r'[^0-9.\-]'), '');
        final parsed = num.tryParse(normalized);
        if (parsed != null) {
          return parsed;
        }
      }
    }
    return null;
  }

  List<dynamic> _list(dynamic value) {
    return value is List ? value : const [];
  }

  String _formatAmount(num? amount) {
    if (amount == null || amount <= 0) {
      return 'Not available';
    }

    final value = amount.round().toString();
    final buffer = StringBuffer();

    for (var index = 0; index < value.length; index++) {
      final positionFromEnd = value.length - index;
      buffer.write(value[index]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }

    return buffer.toString();
  }

  String _campusImage(String universityName) {
    final customImage = _text(
      [
        recommendation['imageUrl'],
        recommendation['universityImage'],
        recommendation['image'],
      ],
      fallback: '',
    );

    if (customImage.isNotEmpty) {
      return customImage;
    }

    const images = [
      'https://images.unsplash.com/photo-1562774053-701939374585?auto=format&fit=crop&w=1200&q=82',
      'https://images.unsplash.com/photo-1606761568499-6d2451b23c66?auto=format&fit=crop&w=1200&q=82',
      'https://images.unsplash.com/photo-1541339907198-e08756dedf3f?auto=format&fit=crop&w=1200&q=82',
      'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?auto=format&fit=crop&w=1200&q=82',
    ];

    return images[universityName.hashCode.abs() % images.length];
  }

  Color _levelColor(String level) {
    final normalized = level.toLowerCase();

    if (normalized.contains('strong')) {
      return const Color(0xFF087443);
    }

    if (normalized.contains('moderate') ||
        normalized.contains('possible')) {
      return const Color(0xFFC77800);
    }

    if (normalized.contains('closed')) {
      return const Color(0xFF6B716E);
    }

    return const Color(0xFF365EAF);
  }

  void _showSelectionProof(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _SelectionProofSheet(
          recommendation: recommendation,
          enteredBudget: enteredBudget,
          fundingRequired: fundingRequired,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final universityName = _text([
      recommendation['universityName'],
      recommendation['instituteName'],
      recommendation['name'],
    ]);
    final city = _text(
      [
        recommendation['universityCity'],
        recommendation['city'],
      ],
      fallback: '',
    );
    final address = _text(
      [
        recommendation['universityAddress'],
        recommendation['address'],
      ],
      fallback: '',
    );
    final program = _text([
      recommendation['programName'],
      recommendation['selectedProgram'],
      recommendation['program'],
    ]);
    final level = _text(
      [
        recommendation['recommendationLevel'],
        recommendation['recommendation'],
        recommendation['status'],
      ],
      fallback: 'Recommended',
    );
    final aggregate = _number([
      recommendation['calculatedAggregate'],
      recommendation['aggregate'],
    ]);
    final closingMerit = _number([
      recommendation['estimatedClosingMerit'],
      recommendation['closingMerit'],
    ]);
    final semesterFee = _number([
      recommendation['semesterFee'],
      recommendation['fee'],
      recommendation['programFee'],
    ]);
    final matchScore = _number([
      recommendation['matchScore'],
      recommendation['score'],
    ]);
    final minimumMarks = _number([
      recommendation['minimumIntermediatePercentage'],
      recommendation['minimumMarks'],
    ]);
    final admissionStatus = _text(
      [recommendation['admissionStatus']],
      fallback: 'Not confirmed',
    );
    final lastDate = _text(
      [recommendation['lastDateToApply']],
      fallback: '',
    );
    final scholarships = _list(
      recommendation['scholarships'] ??
          recommendation['matchingScholarships'],
    );
    final reasons = _list(recommendation['reasons']);
    final levelColor = _levelColor(level);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: fundingRequired
              ? const Color(0xFFF0D8B3)
              : const Color(0xFFD9E7DF),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.055),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 148,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      _campusImage(universityName),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: const Color(0xFFE4F1E9),
                          child: const Center(
                            child: Icon(
                              Icons.account_balance_rounded,
                              size: 72,
                              color: Color(0x55006B3C),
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
                            Color(0x18000000),
                            Color(0xC9003220),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 13,
                    left: 13,
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: AppText(
                        '$rank',
                        style: const TextStyle(
                          color: Color(0xFF006B3C),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          universityName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            height: 1.18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (city.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 15,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: AppText(
                                  city,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFFE6F5EC),
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      _Badge(
                        label: level,
                        color: levelColor,
                      ),
                      _Badge(
                        label: fundingRequired
                            ? 'Funding needed'
                            : 'Within budget',
                        color: fundingRequired
                            ? const Color(0xFFB56A00)
                            : const Color(0xFF087443),
                      ),
                      if (matchScore != null)
                        _Badge(
                          label:
                              '${matchScore.toStringAsFixed(0)}% match',
                          color: const Color(0xFF365EAF),
                        ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F8F5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5F4EB),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.school_outlined,
                            size: 21,
                            color: Color(0xFF006B3C),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AppText(
                                'Matched program',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: Color(0xFF758079),
                                ),
                              ),
                              const SizedBox(height: 3),
                              AppText(
                                program,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1D3026),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricBox(
                          label: 'Your aggregate',
                          value: aggregate == null
                              ? 'N/A'
                              : '${aggregate.toStringAsFixed(1)}%',
                          icon: Icons.analytics_outlined,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: _MetricBox(
                          label: 'Closing merit',
                          value: closingMerit == null
                              ? 'N/A'
                              : '${closingMerit.toStringAsFixed(1)}%',
                          icon: Icons.trending_up_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricBox(
                          label: 'Semester fee',
                          value: semesterFee == null || semesterFee <= 0
                              ? 'N/A'
                              : 'PKR ${_formatAmount(semesterFee)}',
                          icon: Icons.payments_outlined,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: _MetricBox(
                          label: 'Minimum marks',
                          value: minimumMarks == null
                              ? 'N/A'
                              : '${minimumMarks.toStringAsFixed(0)}%',
                          icon: Icons.fact_check_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: fundingRequired
                          ? const Color(0xFFFFF5E6)
                          : const Color(0xFFEAF7F0),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: fundingRequired
                            ? const Color(0xFFF0D0A0)
                            : const Color(0xFFCBE4D6),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          fundingRequired
                              ? Icons.workspace_premium_outlined
                              : Icons.check_circle_outline_rounded,
                          color: fundingRequired
                              ? const Color(0xFFB56A00)
                              : const Color(0xFF087443),
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppText(
                            fundingRequired
                                ? 'This university matches your academic profile, but its semester fee is above your PKR ${_formatAmount(enteredBudget)} budget. Apply only after checking merit-based, need-based or university financial-aid options.'
                                : 'This option matches your academic profile and is within your entered semester budget.',
                            style: TextStyle(
                              fontSize: 11.8,
                              height: 1.45,
                              color: fundingRequired
                                  ? const Color(0xFF85510A)
                                  : const Color(0xFF315B48),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InformationPill(
                        icon: Icons.event_available_outlined,
                        label: 'Admissions: $admissionStatus',
                      ),
                      if (lastDate.isNotEmpty)
                        _InformationPill(
                          icon: Icons.calendar_month_outlined,
                          label: 'Apply by: $lastDate',
                        ),
                    ],
                  ),
                  if (address.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.pin_drop_outlined,
                          size: 18,
                          color: Color(0xFF006B3C),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: AppText(
                            address,
                            style: const TextStyle(
                              fontSize: 11.5,
                              height: 1.4,
                              color: Color(0xFF66736D),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 13),
                  _ScholarshipSection(
                    scholarships: scholarships,
                    fundingRequired: fundingRequired,
                  ),
                  const SizedBox(height: 13),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showSelectionProof(context),
                      icon: const Icon(
                        Icons.insights_rounded,
                        size: 19,
                      ),
                      label: const AppText('View Selection Proof'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF006B3C),
                        side: const BorderSide(
                          color: Color(0xFFC7DDCF),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12.8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (reasons.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                      ),
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: const EdgeInsets.only(bottom: 2),
                        title: const AppText(
                          'Why this university?',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF203128),
                          ),
                        ),
                        children: reasons
                            .take(6)
                            .map(
                              (reason) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      fundingRequired
                                          ? Icons.info_outline_rounded
                                          : Icons.check_circle_rounded,
                                      size: 17,
                                      color: fundingRequired
                                          ? const Color(0xFFB56A00)
                                          : const Color(0xFF087443),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: AppText(
                                        reason.toString(),
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          height: 1.4,
                                          color: Color(0xFF56645D),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: color.withValues(alpha: 0.22),
        ),
      ),
      child: AppText(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MetricBox({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 84),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F9F7),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFE1EAE5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 19,
            color: const Color(0xFF006B3C),
          ),
          const SizedBox(height: 7),
          AppText(
            label,
            style: const TextStyle(
              fontSize: 9.8,
              color: Color(0xFF758079),
            ),
          ),
          const SizedBox(height: 3),
          AppText(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.8,
              fontWeight: FontWeight.w700,
              color: Color(0xFF203128),
            ),
          ),
        ],
      ),
    );
  }
}

class _InformationPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InformationPill({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8F5),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0xFFDDE7E1),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: const Color(0xFF006B3C),
          ),
          const SizedBox(width: 6),
          AppText(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4F5F57),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScholarshipSection extends StatelessWidget {
  final List<dynamic> scholarships;
  final bool fundingRequired;

  const _ScholarshipSection({
    required this.scholarships,
    required this.fundingRequired,
  });

  String _scholarshipTitle(dynamic scholarship) {
    if (scholarship is Map) {
      return scholarship['name']?.toString() ??
          scholarship['title']?.toString() ??
          scholarship['scholarshipName']?.toString() ??
          'Scholarship opportunity';
    }
    return scholarship.toString();
  }

  String _scholarshipDetail(dynamic scholarship) {
    if (scholarship is! Map) {
      return '';
    }

    return scholarship['description']?.toString() ??
        scholarship['amount']?.toString() ??
        scholarship['eligibility']?.toString() ??
        '';
  }

  @override
  Widget build(BuildContext context) {
    if (scholarships.isEmpty && !fundingRequired) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F5ED),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEADFC5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.workspace_premium_outlined,
                size: 20,
                color: Color(0xFF9B640B),
              ),
              SizedBox(width: 8),
              AppText(
                'Scholarship and funding options',
                style: TextStyle(
                  fontSize: 12.8,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF65430C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          if (scholarships.isEmpty)
            const AppText(
              'Scholarship information is not currently listed for this program. Check the institute scholarship section for available merit-based or need-based support.',
              style: TextStyle(
                fontSize: 11.3,
                height: 1.45,
                color: Color(0xFF765A2D),
              ),
            )
          else
            ...scholarships.take(4).map(
              (scholarship) {
                final detail = _scholarshipDetail(scholarship);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Icon(
                          Icons.circle,
                          size: 7,
                          color: Color(0xFF9B640B),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              _scholarshipTitle(scholarship),
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF65430C),
                              ),
                            ),
                            if (detail.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              AppText(
                                detail,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  height: 1.35,
                                  color: Color(0xFF806A45),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _SelectionProofSheet extends StatelessWidget {
  final Map<String, dynamic> recommendation;
  final double enteredBudget;
  final bool fundingRequired;

  const _SelectionProofSheet({
    required this.recommendation,
    required this.enteredBudget,
    required this.fundingRequired,
  });

  Map<String, dynamic> _map(dynamic value) {
    return value is Map
        ? Map<String, dynamic>.from(value)
        : <String, dynamic>{};
  }

  List<dynamic> _list(dynamic value) {
    return value is List ? value : const [];
  }

  String _text(
    List<dynamic> values, {
    String fallback = 'Not available',
  }) {
    for (final value in values) {
      if (value == null) {
        continue;
      }

      final text = value.toString().trim();
      if (text.isNotEmpty && text.toLowerCase() != 'null') {
        return text;
      }
    }

    return fallback;
  }

  num? _number(List<dynamic> values) {
    for (final value in values) {
      if (value is num) {
        return value;
      }

      if (value != null) {
        final normalized = value
            .toString()
            .replaceAll(',', '')
            .replaceAll(RegExp(r'[^0-9.\-]'), '');
        final parsed = num.tryParse(normalized);
        if (parsed != null) {
          return parsed;
        }
      }
    }

    return null;
  }

  bool? _boolValue(dynamic value) {
    if (value is bool) {
      return value;
    }

    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == 'yes') {
        return true;
      }
      if (normalized == 'false' || normalized == 'no') {
        return false;
      }
    }

    return null;
  }

  String _formatAmount(num? amount) {
    if (amount == null) {
      return 'Not available';
    }

    final isNegative = amount < 0;
    final value = amount.abs().round().toString();
    final buffer = StringBuffer();

    for (var index = 0; index < value.length; index++) {
      final positionFromEnd = value.length - index;
      buffer.write(value[index]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }

    return '${isNegative ? '-' : ''}PKR ${buffer.toString()}';
  }

  String _formatPercent(num? value) {
    if (value == null) {
      return 'Not available';
    }

    return '${value.toStringAsFixed(1)}%';
  }

  String _formatStatus(bool? value) {
    if (value == null) {
      return 'Not available';
    }

    return value ? 'Passed' : 'Not passed';
  }

  String _formatDate(dynamic value) {
    final text = value?.toString().trim() ?? '';

    if (text.isEmpty || text.toLowerCase() == 'null') {
      return 'Not available';
    }

    final parsed = DateTime.tryParse(text);
    if (parsed == null) {
      return text;
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${parsed.day.toString().padLeft(2, '0')} ${months[parsed.month - 1]} ${parsed.year}';
  }

  @override
  Widget build(BuildContext context) {
    final proof = _map(recommendation['selectionProof']);
    final programMatch = _map(proof['programMatch']);
    final eligibility = _map(proof['eligibility']);
    final matric = _map(eligibility['matric']);
    final intermediate = _map(eligibility['intermediate']);
    final entryTest = _map(eligibility['entryTest']);
    final resultAwaiting = _map(eligibility['resultAwaiting']);
    final merit = _map(proof['merit']);
    final budget = _map(proof['budget']);
    final admission = _map(proof['admission']);
    final ranking = _map(proof['ranking']);
    final scholarships = _map(proof['scholarships']);

    final universityName = _text([
      programMatch['universityName'],
      recommendation['universityName'],
      recommendation['name'],
    ]);
    final matchedProgram = _text([
      programMatch['matchedProgram'],
      recommendation['programName'],
    ]);
    final matchedField = _text([
      programMatch['matchedField'],
      recommendation['field'],
    ]);
    final aggregate = _number([
      merit['calculatedAggregate'],
      recommendation['calculatedAggregate'],
    ]);
    final closingMerit = _number([
      merit['closingMerit'],
      recommendation['closingMerit'],
      recommendation['estimatedClosingMerit'],
    ]);
    final meritDifference = _number([
      merit['meritDifference'],
      recommendation['meritDifference'],
    ]);
    final semesterFee = _number([
      budget['semesterFee'],
      recommendation['semesterFee'],
    ]);
    final semesterBudget = _number([
      budget['enteredSemesterBudget'],
      recommendation['enteredSemesterBudget'],
      enteredBudget,
    ]);
    final budgetDifference = _number([
      budget['difference'],
      recommendation['budgetDifference'],
    ]);
    final withinBudget = _boolValue(
      budget['withinBudget'] ?? recommendation['withinBudget'],
    );
    final matchScore = _number([
      ranking['matchScore'],
      recommendation['matchScore'],
    ]);
    final matchedScholarships = _list(scholarships['matched']);
    final availableScholarships = _list(
      scholarships['available'] ?? recommendation['availableScholarships'],
    );

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.96,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6E3DC),
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5F4EB),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.insights_rounded,
                            color: Color(0xFF006B3C),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AppText(
                                'Why this university was selected',
                                style: TextStyle(
                                  color: Color(0xFF17211C),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              AppText(
                                universityName,
                                style: const TextStyle(
                                  color: Color(0xFF708078),
                                  fontSize: 12,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF7F0),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFCFE7D9),
                        ),
                      ),
                      child: const AppText(
                        'This recommendation is calculated from institute data available in PakistanOne: program requirements, merit formula, budget, admission status and scholarship information.',
                        style: TextStyle(
                          color: Color(0xFF315B48),
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _ProofMetricCard(
                            label: 'Match score',
                            value: matchScore == null
                                ? 'N/A'
                                : '${matchScore.toStringAsFixed(0)}%',
                            icon: Icons.auto_graph_rounded,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: _ProofMetricCard(
                            label: 'Aggregate',
                            value: _formatPercent(aggregate),
                            icon: Icons.analytics_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Expanded(
                          child: _ProofMetricCard(
                            label: 'Closing merit',
                            value: _formatPercent(closingMerit),
                            icon: Icons.trending_up_rounded,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: _ProofMetricCard(
                            label: 'Fee check',
                            value: withinBudget == null
                                ? 'N/A'
                                : withinBudget
                                    ? 'Within budget'
                                    : 'Funding needed',
                            icon: Icons.payments_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _ProofSection(
                      title: 'Program match',
                      icon: Icons.school_outlined,
                      children: [
                        _ProofRow(label: 'Matched program', value: matchedProgram),
                        _ProofRow(label: 'Matched field', value: matchedField),
                        _ProofRow(
                          label: 'Preferred city match',
                          value: _formatStatus(
                            _boolValue(programMatch['cityMatched']),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _ProofSection(
                      title: 'Eligibility check',
                      icon: Icons.fact_check_outlined,
                      children: [
                        _ProofRow(
                          label: 'Matric',
                          value:
                              '${_formatPercent(_number([matric['entered']]))} entered • ${_formatPercent(_number([matric['required']]))} required • ${_formatStatus(_boolValue(matric['passed']))}',
                        ),
                        _ProofRow(
                          label: 'Intermediate',
                          value:
                              '${_formatPercent(_number([intermediate['entered']]))} entered • ${_formatPercent(_number([intermediate['required']]))} required • ${_formatStatus(_boolValue(intermediate['passed']))}',
                        ),
                        _ProofRow(
                          label: 'Entry test',
                          value:
                              '${_formatPercent(_number([entryTest['entered']]))} entered • ${_formatPercent(_number([entryTest['required']]))} required • ${_formatStatus(_boolValue(entryTest['passed']))}',
                        ),
                        _ProofRow(
                          label: 'Result awaiting rule',
                          value: _text([
                            resultAwaiting['rule'],
                            recommendation['resultAwaitingRule'],
                          ]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _ProofSection(
                      title: 'Merit calculation',
                      icon: Icons.calculate_outlined,
                      children: [
                        _ProofRow(
                          label: 'Formula weights',
                          value:
                              'Matric ${_formatPercent(_number([merit['matricWeight']]))} • Intermediate ${_formatPercent(_number([merit['intermediateWeight']]))} • Entry test ${_formatPercent(_number([merit['entryTestWeight']]))}',
                        ),
                        _ProofRow(
                          label: 'Calculated aggregate',
                          value: _formatPercent(aggregate),
                        ),
                        _ProofRow(
                          label: 'Closing merit',
                          value: _formatPercent(closingMerit),
                        ),
                        _ProofRow(
                          label: 'Difference',
                          value: meritDifference == null
                              ? 'Not available'
                              : meritDifference >= 0
                                  ? '${_formatPercent(meritDifference)} above closing merit'
                                  : '${_formatPercent(meritDifference.abs())} below closing merit',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _ProofSection(
                      title: 'Budget check',
                      icon: Icons.account_balance_wallet_outlined,
                      children: [
                        _ProofRow(
                          label: 'Entered budget',
                          value: _formatAmount(semesterBudget),
                        ),
                        _ProofRow(
                          label: 'Semester fee',
                          value: _formatAmount(semesterFee),
                        ),
                        _ProofRow(
                          label: 'Difference',
                          value: budgetDifference == null
                              ? 'Not available'
                              : budgetDifference >= 0
                                  ? '${_formatAmount(budgetDifference)} remaining'
                                  : '${_formatAmount(budgetDifference.abs())} above budget',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _ProofSection(
                      title: 'Admission details',
                      icon: Icons.event_available_outlined,
                      children: [
                        _ProofRow(
                          label: 'Admission status',
                          value: _text([
                            admission['status'],
                            recommendation['admissionStatus'],
                          ]),
                        ),
                        _ProofRow(
                          label: 'Admission opens',
                          value: _formatDate(admission['admissionOpenDate']),
                        ),
                        _ProofRow(
                          label: 'Last date to apply',
                          value: _formatDate(
                            admission['lastDateToApply'] ??
                                recommendation['lastDateToApply'],
                          ),
                        ),
                        _ProofRow(
                          label: 'Entry test date',
                          value: _formatDate(admission['entryTestDate']),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _ProofSection(
                      title: 'Scholarship information',
                      icon: Icons.workspace_premium_outlined,
                      children: [
                        _ProofRow(
                          label: 'Matched scholarships',
                          value: '${matchedScholarships.length}',
                        ),
                        _ProofRow(
                          label: 'Available scholarships',
                          value: '${availableScholarships.length}',
                        ),
                        if (availableScholarships.isNotEmpty)
                          ...availableScholarships.take(4).map((item) {
                            final scholarship = _map(item);
                            return _ProofRow(
                              label: _text([
                                scholarship['name'],
                                'Scholarship',
                              ]),
                              value: _text([
                                scholarship['coverageDetails'],
                                scholarship['description'],
                                scholarship['type'],
                              ]),
                            );
                          }),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF006B3C),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const AppText('Close'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProofMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _ProofMetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 82,
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6FAF8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE0EAE4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: const Color(0xFF006B3C),
            size: 20,
          ),
          const SizedBox(height: 8),
          AppText(
            label,
            style: const TextStyle(
              color: Color(0xFF748078),
              fontSize: 10.3,
            ),
          ),
          const SizedBox(height: 3),
          AppText(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF203128),
              fontSize: 12.2,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProofSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _ProofSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE0EAE4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F4EB),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: const Color(0xFF006B3C),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: AppText(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF17211C),
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _ProofRow extends StatelessWidget {
  final String label;
  final String value;

  const _ProofRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: AppText(
              label,
              style: const TextStyle(
                color: Color(0xFF748078),
                fontSize: 10.8,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppText(
              value,
              style: const TextStyle(
                color: Color(0xFF25372E),
                fontSize: 11.6,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyResultsCard extends StatelessWidget {
  final Map<String, dynamic> response;

  const _EmptyResultsCard({required this.response});

  @override
  Widget build(BuildContext context) {
    final matchingPrograms = response['matchingProgramCount'];
    final ineligiblePrograms = response['ineligibleProgramCount'];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFDDE7E1),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF4DE),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 32,
              color: Color(0xFFB66B00),
            ),
          ),
          const SizedBox(height: 15),
          const AppText(
            'No eligible match found',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17211C),
            ),
          ),
          const SizedBox(height: 7),
          AppText(
            matchingPrograms != null && ineligiblePrograms != null
                ? '$matchingPrograms matching programs were checked, but $ineligiblePrograms did not meet the current eligibility rules. Go back and adjust your marks, program, city or budget.'
                : 'Go back and adjust your marks, program, city or budget, then search again.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.45,
              color: Color(0xFF748078),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.edit_rounded),
            label: const AppText('Change information'),
          ),
        ],
      ),
    );
  }
}
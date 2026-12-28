import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:pakistanone/features/education/services/best_university_service.dart';
import 'package:pakistanone/features/education/screens/best_university_results_screen.dart';

class BestUniversityScreen extends StatefulWidget {
  const BestUniversityScreen({super.key});

  @override
  State<BestUniversityScreen> createState() =>
      _BestUniversityScreenState();
}

class _BestUniversityScreenState extends State<BestUniversityScreen> {
  final _formKey = GlobalKey<FormState>();

  final _matricController = TextEditingController();
  final _intermediateController = TextEditingController();
  final _entryTestController = TextEditingController();
  final _budgetController = TextEditingController();
  final _manualProgramController = TextEditingController();
  final _manualCityController = TextEditingController();

  final List<String> _programOptions = const [
    'Computer Science',
    'Software Engineering',
    'Electrical Engineering',
    'Electronics Engineering',
    'Business Administration',
    'Psychology',
    'Commerce',
    'Accounting and Finance',
    'Business Analytics',
    'Other / Enter manually',
  ];

  final List<String> _cityOptions = const [
    'Abbottabad',
    'Mansehra',
    'Haripur',
    'Peshawar',
    'Islamabad',
    'Other / Enter manually',
  ];

  String? _selectedProgram;
  String _selectedCity = 'Abbottabad';
  bool _resultAwaiting = false;
  bool _isLoading = false;
  String? _errorMessage;

  bool get _isManualProgram =>
      _selectedProgram == 'Other / Enter manually';

  bool get _isManualCity =>
      _selectedCity == 'Other / Enter manually';

  @override
  void dispose() {
    _matricController.dispose();
    _intermediateController.dispose();
    _entryTestController.dispose();
    _budgetController.dispose();
    _manualProgramController.dispose();
    _manualCityController.dispose();
    super.dispose();
  }

  double? _parseNumber(String value) {
    var normalized = value.trim();

    const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';

    for (var index = 0; index < 10; index++) {
      normalized = normalized
          .replaceAll(persianDigits[index], index.toString())
          .replaceAll(arabicDigits[index], index.toString());
    }

    normalized = normalized
        .replaceAll(
          RegExp(r'pkr|rs\.?|rupees?|₨', caseSensitive: false),
          '',
        )
        .replaceAll(',', '')
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll(RegExp(r'[^0-9.\-]'), '');

    if (normalized.isEmpty || normalized == '-' || normalized == '.') {
      return null;
    }

    return double.tryParse(normalized);
  }

  String? _validatePercentage(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter $label';
    }

    final number = _parseNumber(value);

    if (number == null) {
      return 'Enter a valid number';
    }

    if (number < 0 || number > 100) {
      return 'Use a percentage from 0 to 100';
    }

    return null;
  }

  String? _validateBudget(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your semester budget';
    }

    final number = _parseNumber(value);

    if (number == null || number <= 0) {
      return 'Enter a valid positive budget';
    }

    return null;
  }

  String _selectedProgramValue() {
    if (_isManualProgram) {
      return _manualProgramController.text.trim();
    }

    return _selectedProgram?.trim() ?? '';
  }

  String _selectedCityValue() {
    if (_isManualCity) {
      return _manualCityController.text.trim();
    }

    return _selectedCity.trim();
  }

  List<Map<String, dynamic>> _extractRecommendations(
    Map<String, dynamic> response,
  ) {
    dynamic list = response['recommendations'] ??
        response['matches'] ??
        response['results'] ??
        response['bestOptions'] ??
        response['data'];

    if (list is Map) {
      list = list['recommendations'] ??
          list['matches'] ??
          list['results'] ??
          list['bestOptions'];
    }

    if (list is! List) {
      return [];
    }

    return list
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final program = _selectedProgramValue();
    final city = _selectedCityValue();
    final budget = _parseNumber(_budgetController.text)!;

    if (program.isEmpty) {
      setState(() {
        _errorMessage = 'Please select or enter your desired program.';
      });
      return;
    }

    if (city.isEmpty) {
      setState(() {
        _errorMessage = 'Please select or enter your preferred city.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response =
          await BestUniversityService.findBestUniversities(
        matricPercentage: _parseNumber(_matricController.text)!,
        intermediatePercentage:
            _parseNumber(_intermediateController.text)!,
        entryTestPercentage: _parseNumber(_entryTestController.text)!,
        desiredProgram: program,
        semesterBudget: budget,
        preferredCity: city,
        resultAwaiting: _resultAwaiting,
      );

      final recommendations = _extractRecommendations(response);

      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
      });

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => BestUniversityResultsScreen(
            recommendations: recommendations,
            response: response,
            enteredBudget: budget,
            desiredProgram: program,
            preferredCity: city,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
        _errorMessage = error
            .toString()
            .replaceFirst('Exception: ', '')
            .replaceFirst('FormatException: ', '');
      });
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _matricController.clear();
    _intermediateController.clear();
    _entryTestController.clear();
    _budgetController.clear();
    _manualProgramController.clear();
    _manualCityController.clear();

    setState(() {
      _selectedProgram = null;
      _selectedCity = 'Abbottabad';
      _resultAwaiting = false;
      _isLoading = false;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B3C),
        foregroundColor: Colors.white,
        surfaceTintColor: const Color(0xFF006B3C),
        elevation: 0,
        titleSpacing: 0,
        title: const AppText(
          'Find My Best University',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _resetForm,
            tooltip: 'Reset form',
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 34),
          children: [
            _buildCompactHero(),
            const SizedBox(height: 14),
            _buildAcademicCard(),
            const SizedBox(height: 14),
            _buildPreferencesCard(),
            if (_errorMessage != null) ...[
              const SizedBox(height: 14),
              _buildErrorCard(),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isLoading ? null : _submitForm,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.auto_awesome_rounded),
                label: AppText(
                  _isLoading
                      ? 'Finding Your Matches...'
                      : 'Show My University Matches',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF006B3C),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFF8EB7A3),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactHero() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 176,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.network(
                'https://images.unsplash.com/photo-1562774053-701939374585?auto=format&fit=crop&w=1200&q=82',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFF0A7545),
                    child: const Center(
                      child: Icon(
                        Icons.account_balance_rounded,
                        size: 84,
                        color: Colors.white24,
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
                      Color(0x3A000000),
                      Color(0xA8004B2D),
                      Color(0xED003A23),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _TinyLabel(
                    icon: Icons.auto_awesome_rounded,
                    text: 'SMART MATCHING',
                  ),
                  SizedBox(height: 10),
                  AppText(
                    'Tell us what you need',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 5),
                  AppText(
                    'Use actual marks or your honest expected marks. We will show the results on a separate page.',
                    style: TextStyle(
                      color: Color(0xFFE9F7EF),
                      fontSize: 12,
                      height: 1.4,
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

  Widget _buildAcademicCard() {
    return _FormSectionCard(
      icon: Icons.school_rounded,
      title: 'Academic profile',
      subtitle: 'Enter actual or expected percentages',
      child: Column(
        children: [
          _CompactNumberField(
            controller: _matricController,
            label: 'Matric percentage',
            hint: 'Example: 85',
            helper: 'Use your actual or expected percentage.',
            icon: Icons.menu_book_rounded,
            suffix: '%',
            validator: (value) =>
                _validatePercentage(value, 'matric percentage'),
          ),
          const SizedBox(height: 12),
          _CompactNumberField(
            controller: _intermediateController,
            label: _resultAwaiting
                ? 'Expected intermediate percentage'
                : 'Intermediate percentage',
            hint: _resultAwaiting
                ? 'Enter your expected percentage'
                : 'Example: 78',
            helper: _resultAwaiting
                ? 'Use the percentage you honestly expect to receive.'
                : 'Turn on result awaiting when final marks are unavailable.',
            icon: Icons.school_outlined,
            suffix: '%',
            validator: (value) => _validatePercentage(
              value,
              _resultAwaiting
                  ? 'expected intermediate percentage'
                  : 'intermediate percentage',
            ),
          ),
          const SizedBox(height: 12),
          _CompactNumberField(
            controller: _entryTestController,
            label: 'Entry-test percentage',
            hint: 'Example: 70',
            helper: 'Actual score or your best realistic estimate.',
            icon: Icons.quiz_outlined,
            suffix: '%',
            validator: (value) =>
                _validatePercentage(value, 'entry-test percentage'),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(13, 8, 8, 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF7F0),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFCFE7D9),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.hourglass_top_rounded,
                    size: 20,
                    color: Color(0xFF006B3C),
                  ),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        'Intermediate result awaiting',
                        style: TextStyle(
                          fontSize: 12.8,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1B3227),
                        ),
                      ),
                      SizedBox(height: 2),
                      AppText(
                        'Use expected marks for matching',
                        style: TextStyle(
                          fontSize: 10.8,
                          color: Color(0xFF66766E),
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _resultAwaiting,
                  activeThumbColor: const Color(0xFF006B3C),
                  onChanged: (value) {
                    setState(() {
                      _resultAwaiting = value;
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesCard() {
    return _FormSectionCard(
      icon: Icons.tune_rounded,
      title: 'Your preferences',
      subtitle: 'Program, city and maximum semester budget',
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            initialValue: _selectedProgram,
            isExpanded: true,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF1D2C24),
            ),
            decoration: _compactDecoration(
              label: 'Desired program',
              hint: 'Select your program',
              icon: Icons.computer_rounded,
            ),
            items: _programOptions
                .map(
                  (program) => DropdownMenuItem<String>(
                    value: program,
                    child: AppText(
                      program,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Select a desired program';
              }
              return null;
            },
            onChanged: (value) {
              setState(() {
                _selectedProgram = value;
              });
            },
          ),
          if (_isManualProgram) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _manualProgramController,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(fontSize: 13.5),
              decoration: _compactDecoration(
                label: 'Program name',
                hint: 'Example: Data Science',
                icon: Icons.edit_rounded,
              ),
              validator: (value) {
                if (!_isManualProgram) {
                  return null;
                }
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a program name';
                }
                return null;
              },
            ),
          ],
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedCity,
            isExpanded: true,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF1D2C24),
            ),
            decoration: _compactDecoration(
              label: 'Preferred city',
              hint: 'Select preferred city',
              icon: Icons.location_city_rounded,
            ),
            items: _cityOptions
                .map(
                  (city) => DropdownMenuItem<String>(
                    value: city,
                    child: AppText(city),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) {
                return;
              }
              setState(() {
                _selectedCity = value;
              });
            },
          ),
          if (_isManualCity) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _manualCityController,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(fontSize: 13.5),
              decoration: _compactDecoration(
                label: 'City name',
                hint: 'Example: Lahore',
                icon: Icons.edit_location_alt_rounded,
              ),
              validator: (value) {
                if (!_isManualCity) {
                  return null;
                }
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a city name';
                }
                return null;
              },
            ),
          ],
          const SizedBox(height: 12),
          _CompactNumberField(
            controller: _budgetController,
            label: 'Maximum semester budget',
            hint: 'Example: 100000',
            helper: 'The highest amount you can manage for one semester.',
            icon: Icons.account_balance_wallet_rounded,
            prefix: 'PKR ',
            validator: _validateBudget,
          ),
        ],
      ),
    );
  }

  InputDecoration _compactDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(fontSize: 12.5),
      hintStyle: const TextStyle(
        fontSize: 12.5,
        color: Color(0xFF8A9690),
      ),
      prefixIcon: Icon(
        icon,
        size: 20,
        color: const Color(0xFF006B3C),
      ),
      filled: true,
      fillColor: const Color(0xFFF7FAF8),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: Color(0xFFDCE7E0),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: Color(0xFFDCE7E0),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: Color(0xFF006B3C),
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: Color(0xFFC8392B),
        ),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFC8C3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 21,
            color: Color(0xFFC62828),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppText(
              _errorMessage!,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: Color(0xFF8D1B1B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TinyLabel extends StatelessWidget {
  final IconData icon;
  final String text;

  const _TinyLabel({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: const Color(0xFFC6FFDB),
          ),
          const SizedBox(width: 6),
          AppText(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9.3,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  const _FormSectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFDCE7E0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F4EB),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: const Color(0xFF006B3C),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      title,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF17211C),
                      ),
                    ),
                    const SizedBox(height: 2),
                    AppText(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10.8,
                        color: Color(0xFF758079),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _CompactNumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String helper;
  final IconData icon;
  final String? prefix;
  final String? suffix;
  final String? Function(String?) validator;

  const _CompactNumberField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.helper,
    required this.icon,
    required this.validator,
    this.prefix,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
      ),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          RegExp(r'[0-9۰-۹٠-٩.,\s]'),
        ),
      ],
      style: const TextStyle(
        fontSize: 13.5,
        color: Color(0xFF1D2C24),
      ),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helper,
        helperMaxLines: 2,
        labelStyle: const TextStyle(fontSize: 12.5),
        hintStyle: const TextStyle(
          fontSize: 12.5,
          color: Color(0xFF8A9690),
        ),
        helperStyle: const TextStyle(
          fontSize: 10.3,
          height: 1.25,
          color: Color(0xFF7B8781),
        ),
        prefixIcon: Icon(
          icon,
          size: 20,
          color: const Color(0xFF006B3C),
        ),
        prefixText: prefix,
        suffixText: suffix,
        filled: true,
        fillColor: const Color(0xFFF7FAF8),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFFDCE7E0),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFFDCE7E0),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFF006B3C),
            width: 1.4,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFFC8392B),
          ),
        ),
      ),
    );
  }
}
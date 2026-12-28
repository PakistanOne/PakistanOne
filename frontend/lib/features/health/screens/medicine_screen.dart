import '../widgets/health_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/auth/providers/auth_provider.dart';

import '../services/health_service.dart';
import 'medicine_barcode_scanner_screen.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

import 'package:pakistanone/core/localization/app_localizations.dart';

const healthGreen = AppColors.primaryGreen;

class MedicineScreen extends StatefulWidget {
  const MedicineScreen({super.key});

  @override
  State<MedicineScreen> createState() => _MedicineScreenState();
}

class _MedicineScreenState extends State<MedicineScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Medicine> _medicines = [];

  bool _loading = false;
  bool _searched = false;
  String _error = '';
  String _lastSearch = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==========================================================
  // SEARCH MEDICINES
  // ==========================================================

  Future<void> _searchMedicines() async {
    final query = _searchController.text.trim();

    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Please enter a medicine name.')),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
      _searched = true;
      _error = '';
      _lastSearch = query;
      _medicines = [];
    });

    try {
      final medicines = await HealthService.searchMedicines(query);

      if (!mounted) return;

      setState(() {
        _medicines = medicines;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // ==========================================================
  // BARCODE SCANNER
  // ==========================================================

  Future<void> _scanBarcode() async {
    final barcode = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const MedicineBarcodeScannerScreen()),
    );

    if (!mounted || barcode == null || barcode.trim().isEmpty) {
      return;
    }

    final scannedBarcode = barcode.trim();

    setState(() {
      _loading = true;
      _searched = false;
      _error = '';
      _medicines = [];
      _lastSearch = '';
    });

    try {
      final medicine = await HealthService.fetchMedicineByBarcode(
        scannedBarcode,
      );

      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText('Medicine found for barcode $scannedBarcode'),
        ),
      );

      _showMedicineDetails(medicine);
    } catch (error) {
      if (!mounted) return;

      final message = error.toString().replaceFirst('Exception: ', '');

      setState(() {
        _loading = false;
        _error = message;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(
            'Unable to find medicine for barcode '
            '$scannedBarcode',
          ),
        ),
      );
    }
  }

  // ==========================================================
  // MEDICINE DETAILS
  // ==========================================================

  void _showMedicineDetails(Medicine medicine) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  medicine.productName,
                  style: Theme.of(
                    sheetContext,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                if (medicine.imageUrl.isNotEmpty) ...[
                  SizedBox(
                    height: 180,
                    child: HealthImage(
                      url: medicine.imageUrl,
                      fit: BoxFit.contain,
                      label: medicine.productName,
                      fallback: Icons.medication_outlined,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                _detailRow('Formula', medicine.formula),
                _detailRow('Manufacturer', medicine.manufacturer),
                _detailRow('Pack Size', medicine.packSize),
                _detailRow(
                  'Price',
                  medicine.priceText.isNotEmpty
                      ? medicine.priceText
                      : medicine.price != null
                      ? 'Rs ${medicine.price}'
                      : 'Not available',
                ),
                _detailRow('Registration Number', medicine.registrationNumber),
                _detailRow('Barcode', medicine.barcode ?? ''),
                _detailRow('Category', medicine.category),
                _detailRow('Effective From', medicine.effectiveFrom),
                _detailRow('Source', medicine.source),

                const Divider(height: 32),

                const AppText(
                  'Community Feedback',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 6),

                const AppText(
                  'Read ratings and experiences shared by users.',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();

                          Future.delayed(Duration.zero, () {
                            if (mounted) {
                              _showMedicineReviews(medicine);
                            }
                          });
                        },
                        icon: const Icon(Icons.reviews_outlined),
                        label: const AppText('Read Reviews'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: healthGreen,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();

                          Future.delayed(Duration.zero, () {
                            if (mounted) {
                              _writeMedicineFeedback(medicine);
                            }
                          });
                        },
                        icon: const Icon(Icons.star_outline_rounded),
                        label: const AppText('Write Feedback'),
                        style: FilledButton.styleFrom(
                          backgroundColor: healthGreen,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================================
  // READ REVIEWS
  // ==========================================================

  Future<void> _showMedicineReviews(Medicine medicine) async {
    try {
      final summary = await HealthService.fetchMedicineFeedback(medicine.id);

      if (!mounted) return;

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (sheetContext) {
          final maxHeight = MediaQuery.of(sheetContext).size.height * 0.75;

          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      'User Reviews',
                      style: Theme.of(sheetContext).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 5),

                    AppText(
                      medicine.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: healthGreen.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Colors.amber,
                            size: 30,
                          ),
                          const SizedBox(width: 8),
                          AppText(
                            summary.averageRating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          AppText(
                            '${summary.reviewCount} '
                            '${summary.reviewCount == 1 ? 'review' : 'reviews'}',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    if (summary.reviews.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 25),
                        child: Center(
                          child: AppText(
                            'No reviews yet.\nBe the first to review this medicine.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: summary.reviews.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 28),
                          itemBuilder: (_, index) {
                            final review = summary.reviews[index];

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor: healthGreen.withValues(
                                        alpha: 0.10,
                                      ),
                                      child: const Icon(
                                        Icons.person,
                                        size: 19,
                                        color: healthGreen,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    const Expanded(
                                      child: AppText(
                                        'User',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Row(
                                      children: List.generate(
                                        5,
                                        (star) => Icon(
                                          star < review.rating
                                              ? Icons.star_rounded
                                              : Icons.star_border_rounded,
                                          size: 18,
                                          color: Colors.amber,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                AppText(
                                  review.feedback,
                                  style: const TextStyle(height: 1.4),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  // ==========================================================
  // WRITE FEEDBACK
  // ==========================================================

  Future<void> _writeMedicineFeedback(Medicine medicine) async {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.user;

    if (user == null || user.id.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText('Please log in before writing a review.'),
        ),
      );
      return;
    }

    final feedbackController = TextEditingController();

    int selectedRating = 5;
    bool submitting = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  MediaQuery.of(context).viewInsets.bottom + 24,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        'Write Feedback',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      AppText(
                        medicine.productName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 22),

                      const AppText(
                        'Your Rating',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: List.generate(
                          5,
                          (index) => IconButton(
                            onPressed: submitting
                                ? null
                                : () {
                                    setSheetState(() {
                                      selectedRating = index + 1;
                                    });
                                  },
                            icon: Icon(
                              index < selectedRating
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: Colors.amber,
                              size: 35,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: feedbackController,
                        enabled: !submitting,
                        maxLines: 4,
                        maxLength: 500,
                        decoration: InputDecoration(
                          labelText: 'Your feedback'.tr(context),
                          hintText: 'Share your experience with this medicine...'.tr(context),
                          alignLabelWithHint: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: submitting
                              ? null
                              : () async {
                                  final feedback = feedbackController.text
                                      .trim();

                                  if (feedback.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: AppText(
                                          'Please write your feedback.',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  setSheetState(() {
                                    submitting = true;
                                  });

                                  try {
                                    await HealthService.submitMedicineFeedback(
                                      medicineId: medicine.id,
                                      userId: user.id,
                                      rating: selectedRating,
                                      feedback: feedback,
                                    );

                                    if (!context.mounted) {
                                      return;
                                    }

                                    Navigator.of(context).pop();

                                    if (!mounted) {
                                      return;
                                    }

                                    ScaffoldMessenger.of(
                                      this.context,
                                    ).showSnackBar(
                                      const SnackBar(
                                        content: AppText(
                                          'Your feedback has been saved.',
                                        ),
                                      ),
                                    );

                                    // Show refreshed reviews
                                    await Future.delayed(
                                      const Duration(milliseconds: 250),
                                    );

                                    if (mounted) {
                                      _showMedicineReviews(medicine);
                                    }
                                  } catch (error) {
                                    if (!context.mounted) {
                                      return;
                                    }

                                    setSheetState(() {
                                      submitting = false;
                                    });

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: AppText(
                                          error.toString().replaceFirst(
                                            'Exception: ',
                                            '',
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: healthGreen,
                          ),
                          child: submitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const AppText(
                                  'Submit Feedback',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    feedbackController.dispose();
  }

  // ==========================================================
  // BEST RATED MEDICINES
  // ==========================================================

  Future<void> _showBestRatedMedicines() async {
    try {
      final medicines = await HealthService.fetchBestRatedMedicines();

      if (!mounted) return;

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (sheetContext) {
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetContext).size.height * 0.75,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      'Best Rated by Users',
                      style: Theme.of(sheetContext).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 6),

                    const AppText(
                      'Medicines ranked from feedback shared by users.',
                    ),

                    const SizedBox(height: 18),

                    if (medicines.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(25),
                        child: Center(
                          child: AppText('No medicines have been rated yet.'),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: medicines.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (_, index) {
                            final item = medicines[index];

                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: healthGreen.withValues(
                                  alpha: 0.10,
                                ),
                                child: const Icon(
                                  Icons.medication_outlined,
                                  color: healthGreen,
                                ),
                              ),
                              title: AppText(
                                item.medicine.productName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 19,
                                      color: Colors.amber,
                                    ),
                                    const SizedBox(width: 4),
                                    AppText(
                                      item.averageRating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    AppText(
                                      '(${item.reviewCount} ${item.reviewCount == 1 ? 'review' : 'reviews'})',
                                    ),
                                  ],
                                ),
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () {
                                Navigator.of(sheetContext).pop();

                                Future.delayed(Duration.zero, () {
                                  if (mounted) {
                                    _showMedicineDetails(item.medicine);
                                  }
                                });
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  // ==========================================================
  // DETAIL ROW
  // ==========================================================

  Widget _detailRow(String label, String value) {
    final displayValue = value.trim().isEmpty ? 'Not available' : value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            label,
            style: const TextStyle(
              color: healthGreen,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          AppText(
            displayValue,
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      appBar: AppBar(
        title: const AppText(
          'Find My Best Medicine',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
              children: [
                _buildHeader(theme, isDark),

                const SizedBox(height: 24),

                AppText(
                  'Search Medicine',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                AppText(
                  'Enter a medicine name or formula. '
                  'Product information will be loaded '
                  'from our medicine database.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.white70 : AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),

                const SizedBox(height: 16),

                _buildSearchBox(theme, isDark),

                const SizedBox(height: 20),

                _buildOrDivider(isDark),

                const SizedBox(height: 20),

                _buildBarcodeButton(),

                const SizedBox(height: 12),

                SizedBox(
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: _loading ? null : _showBestRatedMedicines,
                    icon: const Icon(Icons.star_rounded),
                    label: const AppText(
                      'Best Rated by Users',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: healthGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                if (_loading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(color: healthGreen),
                    ),
                  )
                else if (_error.isNotEmpty)
                  _buildMessage(
                    icon: Icons.error_outline_rounded,
                    title: 'Unable to search medicines',
                    message: _error,
                    isDark: isDark,
                  )
                else if (_searched && _medicines.isEmpty)
                  _buildMessage(
                    icon: Icons.medication_outlined,
                    title: 'Medicine not found',
                    message:
                        'No medicine matching '
                        '"$_lastSearch" was found in '
                        'our current database.',
                    isDark: isDark,
                  )
                else if (_medicines.isNotEmpty)
                  _buildResults(theme, isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // HEADER
  // ==========================================================

  Widget _buildHeader(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF005C35), Color(0xFF008A50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white24,
            child: Icon(
              Icons.medication_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  'SMART MEDICINE FINDER',
                  style: TextStyle(
                    color: Color(0xFFB9FFD4),
                    fontSize: 10,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6),
                AppText(
                  'Find My Best Medicine',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                AppText(
                  'Search or scan medicines, compare '
                  'details and see community feedback.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // SEARCH BOX
  // ==========================================================

  Widget _buildSearchBox(ThemeData theme, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: healthGreen.withValues(alpha: 0.15)),
      ),
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _searchMedicines(),
        decoration: InputDecoration(
          hintText: 'e.g. Paracetamol, Omeprazole...'.tr(context),
          prefixIcon: const Icon(Icons.search_rounded, color: healthGreen),
          suffixIcon: IconButton(
            onPressed: _searchMedicines,
            icon: const Icon(Icons.arrow_forward_rounded, color: healthGreen),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 17),
        ),
      ),
    );
  }

  Widget _buildOrDivider(bool isDark) {
    return Row(
      children: [
        Expanded(
          child: Divider(color: isDark ? Colors.white24 : Colors.black12),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: AppText(
            'OR',
            style: TextStyle(
              color: isDark ? Colors.white60 : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: Divider(color: isDark ? Colors.white24 : Colors.black12),
        ),
      ],
    );
  }

  // ==========================================================
  // BARCODE BUTTON
  // ==========================================================

  Widget _buildBarcodeButton() {
    return SizedBox(
      height: 54,
      child: OutlinedButton.icon(
        onPressed: _loading ? null : _scanBarcode,
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: const AppText(
          'Scan Medicine Barcode',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: healthGreen,
          side: const BorderSide(color: healthGreen),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // SEARCH RESULTS
  // ==========================================================

  Widget _buildResults(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          _lastSearch,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        AppText(
          '${_medicines.length} '
          'product${_medicines.length == 1 ? '' : 's'} found',
          style: TextStyle(
            color: isDark ? Colors.white70 : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        ..._medicines.map((medicine) => _medicineCard(medicine, theme, isDark)),
      ],
    );
  }

  Widget _medicineCard(Medicine medicine, ThemeData theme, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: healthGreen.withValues(alpha: 0.12)),
      ),
      child: InkWell(
        onTap: () => _showMedicineDetails(medicine),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: healthGreen.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: HealthImage(
                        url: medicine.imageUrl,
                        fit: BoxFit.contain,
                        label: medicine.productName,
                        fallback: Icons.medication_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppText(
                      medicine.productName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 13),

              if (medicine.manufacturer.isNotEmpty)
                AppText(
                  medicine.manufacturer,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.white70 : AppColors.textSecondary,
                  ),
                ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (medicine.packSize.isNotEmpty)
                    _chip(Icons.inventory_2_outlined, medicine.packSize),
                  if (medicine.formula.isNotEmpty)
                    _chip(Icons.science_outlined, medicine.formula),
                ],
              ),

              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: AppText(
                      medicine.priceText.isNotEmpty
                          ? medicine.priceText
                          : medicine.price != null
                          ? 'Rs ${medicine.price}'
                          : 'Price not available',
                      style: const TextStyle(
                        color: healthGreen,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const AppText(
                    'View Details',
                    style: TextStyle(
                      color: healthGreen,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: healthGreen,
                    size: 13,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: healthGreen.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: healthGreen),
          const SizedBox(width: 5),
          AppText(
            text,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String message,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : AppColors.lightGreenBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: healthGreen, size: 42),
          const SizedBox(height: 12),
          AppText(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 7),
          AppText(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark ? Colors.white70 : AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

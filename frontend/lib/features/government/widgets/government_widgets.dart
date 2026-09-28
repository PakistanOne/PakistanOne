import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';
import 'package:pakistanone/features/government/models/government_models.dart';

IconData governmentIconFor(String value) {
  final text = value.toLowerCase();
  if (text.contains('identity') ||
      text.contains('nadra') ||
      text.contains('cnic')) {
    return Icons.badge_outlined;
  }
  if (text.contains('passport')) return Icons.menu_book_rounded;
  if (text.contains('driving') || text.contains('vehicle')) {
    return Icons.directions_car_outlined;
  }
  if (text.contains('tax') || text.contains('fbr')) {
    return Icons.receipt_long_outlined;
  }
  if (text.contains('police')) return Icons.local_police_outlined;
  if (text.contains('education') || text.contains('degree')) {
    return Icons.school_outlined;
  }
  if (text.contains('certificate') || text.contains('record')) {
    return Icons.description_outlined;
  }
  return Icons.account_balance_outlined;
}

String governmentServiceImageFor(String serviceId) =>
    'assets/images/government/$serviceId.jpg';

class GovernmentSectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GovernmentSectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.borderColor),
      boxShadow: const [
        BoxShadow(
          color: AppColors.shadowColor,
          blurRadius: 18,
          offset: Offset(0, 7),
        ),
      ],
    ),
    child: child,
  );
}

class GovernmentServiceCard extends StatelessWidget {
  final GovernmentServiceItem service;
  final VoidCallback onTap;

  const GovernmentServiceCard({
    super.key,
    required this.service,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: GovernmentSectionCard(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.lightGreenBackground,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  governmentIconFor('${service.category} ${service.title}'),
                  color: AppColors.primary,
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.title,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      service.shortDescription,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      service.department,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class GovernmentBulletList extends StatelessWidget {
  final List<String> values;

  const GovernmentBulletList({super.key, required this.values});

  @override
  Widget build(BuildContext context) => Column(
    children: values
        .map(
          (value) => Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      height: 1.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
        .toList(),
  );
}

import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class BillsViewSwitch extends StatelessWidget {
  final bool mapSelected;
  final VoidCallback onSwitch;

  const BillsViewSwitch({
    super.key,
    required this.mapSelected,
    required this.onSwitch,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    child: Row(
      children: [
        _option(context, 'Dashboard', Icons.dashboard_outlined, !mapSelected),
        const SizedBox(width: 12),
        _option(context, 'Payment map', Icons.map_outlined, mapSelected),
      ],
    ),
  );

  Widget _option(
    BuildContext context,
    String label,
    IconData icon,
    bool selected,
  ) => Expanded(
    child: Material(
      color: selected
          ? AppColors.lightGreenBackground
          : Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: selected ? null : onSwitch,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: selected
                  ? AppColors.primaryLight
                  : Theme.of(context).colorScheme.outlineVariant,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowColor,
                blurRadius: 12,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary, size: 19),
              const SizedBox(width: 8),
              Flexible(
                child: AppText(
                  label,
                  style: TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

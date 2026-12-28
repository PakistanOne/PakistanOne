import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

const _educationGreen = Color(0xFF006B3C);

class EducationViewSwitch extends StatelessWidget {
  final bool mapSelected;
  final VoidCallback onSwitch;

  const EducationViewSwitch({
    super.key,
    this.mapSelected = false,
    required this.onSwitch,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    child: Row(
      children: [
        _option(context, 'Dashboard', Icons.dashboard_outlined, !mapSelected),
        const SizedBox(width: 12),
        _option(context, 'Education map', Icons.map_outlined, mapSelected),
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
          ? const Color(0xFFEAF7F0)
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
                  ? _educationGreen.withValues(alpha: .35)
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
              Icon(icon, color: _educationGreen, size: 19),
              const SizedBox(width: 8),
              Flexible(
                child: AppText(
                  label,
                  style: TextStyle(
                    color: _educationGreen,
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

import 'package:flutter/material.dart';

import 'package:pakistanone/core/routing/route_names.dart';

class ModuleServiceNav extends StatelessWidget {
  final String selected;
  final Color accent;

  const ModuleServiceNav({
    super.key,
    required this.selected,
    required this.accent,
  });

  static const _items = <(String, String, IconData)>[
    ('Education', RouteNames.education, Icons.school_outlined),
    ('Alerts & Safety', RouteNames.alerts, Icons.shield_outlined),
    (
      'Government',
      RouteNames.governmentServices,
      Icons.account_balance_outlined,
    ),
    ('Bills', RouteNames.bills, Icons.receipt_long_outlined),
    ('Health', RouteNames.health, Icons.favorite_outline_rounded),
    ('Transport', RouteNames.transport, Icons.directions_bus_outlined),
    ('Islamic', RouteNames.islamicServices, Icons.mosque_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final items = [
      ..._items.where((item) => item.$1 == selected),
      ..._items.where((item) => item.$1 != selected),
    ];
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final item = items[index];
          final active = item.$1 == selected;
          return Material(
            color: active ? accent : Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: active
                  ? null
                  : () => Navigator.pushReplacementNamed(context, item.$2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: active ? accent : const Color(0xFFE0E7E3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: active
                          ? accent.withValues(alpha: .18)
                          : Colors.black.withValues(alpha: .025),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      item.$3,
                      size: 16,
                      color: active ? Colors.white : const Color(0xFF6B7770),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      item.$1,
                      style: TextStyle(
                        color: active ? Colors.white : const Color(0xFF66716B),
                        fontSize: 12.5,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}


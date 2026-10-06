import 'package:flutter/material.dart';

class ServiceShortcut {
  final String key;
  final String module;
  final String title;
  final String subtitle;
  final String kind;
  final String targetId;
  final String iconKey;

  const ServiceShortcut({
    required this.key,
    required this.module,
    required this.title,
    required this.subtitle,
    required this.kind,
    required this.targetId,
    required this.iconKey,
  });

  factory ServiceShortcut.fromJson(Map<String, dynamic> json) =>
      ServiceShortcut(
        key: json['key']?.toString() ?? '',
        module: json['module']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        subtitle: json['subtitle']?.toString() ?? '',
        kind: json['kind']?.toString() ?? '',
        targetId: json['targetId']?.toString() ?? '',
        iconKey: json['iconKey']?.toString() ?? 'service',
      );

  Map<String, dynamic> toJson() => {
    'key': key,
    'module': module,
    'title': title,
    'subtitle': subtitle,
    'kind': kind,
    'targetId': targetId,
    'iconKey': iconKey,
  };

  IconData get icon => switch (iconKey) {
    'government' => Icons.account_balance_rounded,
    'university' => Icons.account_balance_rounded,
    'college' => Icons.apartment_rounded,
    'school' => Icons.school_rounded,
    'coaching' => Icons.co_present_rounded,
    'certificate' => Icons.workspace_premium_rounded,
    'identity' => Icons.badge_rounded,
    'transport' => Icons.directions_bus_rounded,
    'health' => Icons.favorite_rounded,
    'hospital' => Icons.local_hospital_rounded,
    'clinic' => Icons.medical_services_rounded,
    'medicine' => Icons.medication_rounded,
    'assistant' => Icons.chat_bubble_outline_rounded,
    'prayer' => Icons.access_time_rounded,
    'qibla' => Icons.explore_rounded,
    'azkar' => Icons.auto_stories_rounded,
    'names' => Icons.auto_awesome_rounded,
    'tasbeeh' => Icons.touch_app_rounded,
    'bill' => Icons.receipt_long_rounded,
    _ => Icons.apps_rounded,
  };
}

class PersonalizationSnapshot {
  final List<ServiceShortcut> recent;
  final List<ServiceShortcut> saved;

  const PersonalizationSnapshot({required this.recent, required this.saved});

  factory PersonalizationSnapshot.fromJson(Map<String, dynamic> json) {
    List<ServiceShortcut> parse(dynamic value) => value is List
        ? value
              .whereType<Map<String, dynamic>>()
              .map(ServiceShortcut.fromJson)
              .where((item) => item.key.isNotEmpty && item.title.isNotEmpty)
              .toList()
        : const [];
    return PersonalizationSnapshot(
      recent: parse(json['recentServices']),
      saved: parse(json['savedServices']),
    );
  }
}

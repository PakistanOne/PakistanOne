import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';

const alertCategories = <String, String>{
  'accident': 'Accident',
  'missing-person,missing-child': 'Missing Person',
  'safety,suspicious-activity,harassment,theft': 'Safety Alert',
  'weather': 'Weather',
  'road-closure': 'Road Closure',
  'lost-item,found-item': 'Lost & Found',
  'fire': 'Fire / Hazard',
  'medical': 'Medical Emergency',
  'community': 'Community',
  'other': 'Other',
};

String alertCategoryLabel(String category) =>
    alertCategories[category] ??
    switch (category) {
      'missing-child' => 'Missing Child',
      'missing-person' => 'Missing Person',
      'suspicious-activity' => 'Suspicious Activity',
      'safety' => 'Safety Alert',
      'lost-item' => 'Lost Item',
      'found-item' => 'Found Item',
      'theft' => 'Theft / Crime',
      'harassment' => 'Harassment',
      _ => 'Alert',
    };

IconData alertCategoryIcon(String category) => switch (category) {
  'accident' || 'road-closure' => Icons.directions_car_outlined,
  'missing-person' ||
  'missing-child' ||
  'missing-person,missing-child' => Icons.person_search,
  'weather' => Icons.thunderstorm_outlined,
  'community' => Icons.campaign_outlined,
  'fire' => Icons.local_fire_department_outlined,
  'medical' => Icons.medical_services_outlined,
  'lost-item' || 'found-item' || 'lost-item,found-item' => Icons.work_outline,
  _ => Icons.warning_amber_rounded,
};

Color alertCategoryColor(String category) => switch (category) {
  'accident' || 'fire' => const Color(0xFFCB1729),
  'weather' => const Color(0xFF075CBF),
  'safety' ||
  'suspicious-activity' ||
  'harassment' ||
  'theft' => const Color(0xFF9B5800),
  _ => AppColors.primary,
};

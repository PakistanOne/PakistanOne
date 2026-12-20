import 'package:flutter/material.dart';
import 'package:pakistanone/features/dashboard/models/service_shortcut.dart';
import 'package:pakistanone/features/education/screens/institutes_list_screen.dart';
import 'package:pakistanone/features/government/screens/category_browse_screen.dart';
import 'package:pakistanone/features/government/screens/service_detail_screen.dart';
import 'package:pakistanone/features/government/services/government_api_service.dart';
import 'package:pakistanone/features/health/screens/health_assistant_screen.dart';
import 'package:pakistanone/features/health/screens/health_screen.dart';
import 'package:pakistanone/features/health/screens/medicine_screen.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

class ServiceShortcutNavigation {
  static Future<void> open(
    BuildContext context,
    ServiceShortcut shortcut,
  ) async {
    if (shortcut.kind == 'namedRoute') {
      await Navigator.pushNamed(context, shortcut.targetId);
      return;
    }
    if (shortcut.kind == 'educationCategory') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => InstitutesListScreen(
            category: shortcut.targetId,
            title: shortcut.title,
          ),
        ),
      );
      return;
    }
    if (shortcut.kind == 'governmentCategory') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CategoryBrowseScreen(category: shortcut.targetId),
        ),
      );
      return;
    }
    if (shortcut.kind == 'governmentService') {
      final service = await GovernmentApiService().getService(
        shortcut.targetId,
      );
      if (!context.mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ServiceDetailScreen(service: service),
        ),
      );
      return;
    }
    if (shortcut.kind == 'healthCategory') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => HealthScreen(category: shortcut.targetId),
        ),
      );
      return;
    }
    if (shortcut.kind == 'healthMedicines') {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MedicineScreen()),
      );
      return;
    }
    if (shortcut.kind == 'healthAssistant') {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const HealthAssistantScreen()),
      );
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText('This service is not available right now.'),
        ),
      );
    }
  }
}

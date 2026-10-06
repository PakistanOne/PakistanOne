import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pakistanone/features/dashboard/models/service_shortcut.dart';
import 'package:pakistanone/features/dashboard/services/personalization_service.dart';

class ServiceActivityTracker {
  const ServiceActivityTracker._();

  static void record(ServiceShortcut shortcut) {
    unawaited(
      PersonalizationService.instance
          .addToQuickAccess(shortcut)
          .catchError((_) {}),
    );
  }

  static Future<T?> openNamed<T>(
    BuildContext context, {
    required String key,
    required String module,
    required String title,
    required String subtitle,
    required String routeName,
    String iconKey = 'service',
  }) {
    final shortcut = ServiceShortcut(
      key: key,
      module: module,
      title: title,
      subtitle: subtitle,
      kind: 'namedRoute',
      targetId: routeName,
      iconKey: iconKey,
    );
    record(shortcut);
    return Navigator.pushNamed<T>(context, routeName);
  }
}

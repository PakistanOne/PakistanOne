import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/alerts/screens/alerts_admin_screen.dart';
import 'package:pakistanone/features/alerts/services/alerts_api.dart';

class _ModerationApi extends AlertsApi {
  _ModerationApi(this.path);

  final String path;
  final mutations = <String>[];
  final reads = <String>[];

  @override
  Future<Map<String, dynamic>> gatewayRequest(
    String path,
    Map<String, String> params, {
    Map<String, dynamic>? body,
    String method = 'GET',
    Map<String, String> headers = const {},
  }) async {
    if (path.endsWith('/internal/session')) return {'role': 'admin'};
    if (method == 'DELETE') mutations.add(path);
    if (method == 'GET') reads.add(path);
    return {
      'data': [
        if (path == this.path && mutations.isEmpty)
          {
            'id': '100000000000000000000001',
            'status': 'published',
            'title': 'Test alert',
            'group': 'A+',
            'hospital': 'Test hospital',
            'name': 'Test manager',
            'reason': 'spam',
          },
      ],
    };
  }
}

void main() {
  final sections = {
    'Manage alerts': '/api/alerts/admin/announcements',
    'Manage reports': '/api/alerts/admin/reports',
    'Blood requests': '/api/alerts/admin/blood-requests',
    'Mosque managers': '/api/islamic/admin/mosque-managers',
  };
  for (final entry in sections.entries) {
    testWidgets(
      '${entry.key} requires confirmation and refreshes after removal',
      (tester) async {
        final api = _ModerationApi(entry.value);
        await tester.pumpWidget(MaterialApp(home: AlertsAdminScreen(api: api)));
        await tester.pumpAndSettle();
        expect(api.reads, ['/api/alerts/admin/announcements']);
        if (entry.key != 'Manage alerts') {
          await tester.tap(find.text('Manage alerts'));
          await tester.pumpAndSettle();
          await tester.tap(find.text(entry.key).last);
          await tester.pumpAndSettle();
        }
      final removeLabel = entry.key == 'Mosque managers' ? 'Remove mosque manager' : 'Delete';
      await tester.tap(find.text(removeLabel));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(api.mutations, isEmpty);
      await tester.tap(find.text(removeLabel));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Remove'),
          ),
        );
        await tester.pumpAndSettle();
        expect(api.mutations, ['${entry.value}/100000000000000000000001']);
        expect(find.text('No records in this view.'), findsOneWidget);
      },
    );
  }
}

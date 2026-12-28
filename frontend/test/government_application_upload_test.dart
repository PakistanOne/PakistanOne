import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/e_identity/models/identity_document.dart';
import 'package:pakistanone/features/e_identity/screens/document_vault_screen.dart';
import 'package:pakistanone/features/e_identity/services/e_identity_service.dart';
import 'package:pakistanone/features/government/models/government_models.dart';
import 'package:pakistanone/features/government/screens/government_application_screen.dart';
import 'package:pakistanone/features/government/services/government_api_service.dart';

class _Government extends GovernmentApiService {
  @override
  Future<GovernmentApplicationRequirements> getApplicationRequirements(
    String id,
  ) async {
    expect(id, 'driving-license');
    return const GovernmentApplicationRequirements(
      fields: [],
      documents: [
        GovernmentDocumentRequirement(
          type: 'cnic',
          label: 'CNIC',
          permanent: true,
        ),
        GovernmentDocumentRequirement(
          type: 'medical-certificate',
          label: 'Medical certificate',
          permanent: false,
        ),
      ],
    );
  }
}

class _Identity extends EIdentityService {
  @override
  Future<List<IdentityDocumentItem>> getDocuments() async => [
    for (final name in ['Existing CNIC', 'Parent or guardian CNIC'])
      IdentityDocumentItem.fromJson({
        'id': name,
        'type': 'cnic',
        'displayName': name,
      }),
  ];
}

void main() {
  testWidgets('driving medical certificate opens its own upload form', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GovernmentApplicationScreen(
          governmentApi: _Government(),
          identityApi: _Identity(),
          service: GovernmentServiceItem.fromJson({
            'serviceId': 'driving-license',
            'title': 'Driving licence',
          }),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('I meet these eligibility requirements.'));
    await tester.pump();
    await tester.tap(find.text('Continue').hitTestable());
    await tester.pumpAndSettle();
    final row = find.ancestor(
      of: find.text('Medical certificate'),
      matching: find.byType(ListTile),
    );
    await tester.tap(find.descendant(of: row, matching: find.text('Add')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AddVaultDocumentScreen>(find.byType(AddVaultDocumentScreen))
          .initialType,
      'medical-certificate',
    );
    expect(find.byType(DocumentVaultScreen), findsNothing);
    expect(find.text('Parent or guardian CNIC'), findsNothing);
    expect(find.text('Existing CNIC'), findsNothing);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/government/models/government_models.dart';

void main() {
  test(
    'government service parses transactional and informational templates',
    () {
      final transactional = GovernmentServiceItem.fromJson({
        'serviceId': 'passport-renewal',
        'title': 'Passport Renewal',
        'serviceType': 'transactional',
        'processingTime': {'min': 2, 'max': 21, 'unit': 'working days'},
        'workflow': ['Application Submitted', 'Completed'],
        'fees': [
          {'tier': 'Normal', 'amount': 4500, 'currency': 'PKR'},
        ],
      });
      final informational = GovernmentServiceItem.fromJson({
        'serviceId': 'tax-filer-status',
        'title': 'Tax Filer Status',
        'serviceType': 'informational',
      });

      expect(transactional.isTransactional, isTrue);
      expect(transactional.workflow, ['Application Submitted', 'Completed']);
      expect(transactional.fees.single.amount, 4500);
      expect(informational.isTransactional, isFalse);
    },
  );

  test('application keeps the submission-time workflow snapshot', () {
    final application = GovernmentApplicationItem.fromJson({
      '_id': 'application-id',
      'serviceId': 'passport-renewal',
      'trackingId': 'PKO-DGIP-2026-test',
      'status': 'Application Submitted',
      'workflowSnapshot': [
        'Application Submitted',
        'Under Verification',
        'Completed',
      ],
    });

    expect(application.workflow.length, 3);
    expect(application.workflow.first, application.status);
  });
}

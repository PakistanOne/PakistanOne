import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/health/services/health_contact.dart';

void main() {
  test(
    'phone links keep country codes and repair published local area codes',
    () {
      expect(healthContactUri('+92 314 5032533', 'tel')?.path, '+923145032533');
      expect(healthContactUri('(099)-2406-615', 'tel')?.path, '0992406615');
      expect(healthContactUri('992 390101', 'tel')?.path, '0992390101');
      expect(healthContactUri('0092 992 370007', 'tel')?.path, '+92992370007');
      expect(healthContactUri('0992-406982 / 406983', 'tel'), isNull);
      expect(healthContactUri('Not available', 'tel'), isNull);
    },
  );
  test('email links reject placeholders and preserve valid addresses', () {
    expect(
      healthContactUri(' info@jinnahhosp.com ', 'mailto')?.toString(),
      'mailto:info@jinnahhosp.com',
    );
    expect(
      healthContactUri('mailto:info@sjh.org.pk', 'mailto')?.path,
      'info@sjh.org.pk',
    );
    expect(healthContactUri('not available', 'mailto'), isNull);
  });
}

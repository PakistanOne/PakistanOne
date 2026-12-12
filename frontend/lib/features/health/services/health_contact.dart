import 'package:geolocator/geolocator.dart';

import 'health_service.dart';

/// Contact links open a dialer/composer; no call or email is sent.
Uri? healthContactUri(String value, String scheme) {
  var text = value.trim();
  if (scheme == 'mailto') {
    text = text.replaceFirst(RegExp(r'^mailto:', caseSensitive: false), '');
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) return null;
    return Uri(scheme: 'mailto', path: text);
  }
  if (scheme != 'tel') return null;
  text = text.replaceFirst(RegExp(r'^tel:', caseSensitive: false), '');
  if (RegExp(r'[a-zA-Z,;/]').hasMatch(text)) return null;
  var number = text.replaceAll(RegExp(r'[^0-9+]'), '');
  if (number.startsWith('0092')) number = '+92${number.substring(4)}';
  if (number.startsWith('+920')) number = '+92${number.substring(4)}';
  if (RegExp(r'^92[0-9]{9,10}$').hasMatch(number)) number = '+$number';
  if (RegExp(r'^992[0-9]{6,7}$').hasMatch(number)) number = '0$number';
  if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(number)) return null;
  return Uri(scheme: 'tel', path: number);
}

Uri healthDirectionsUri(HealthFacility facility, {Position? origin}) {
  final destination = facility.hasLocation
      ? '${facility.latitude},${facility.longitude}'
      : [
          facility.name,
          facility.address,
          facility.city,
          'Pakistan',
        ].where((part) => part.trim().isNotEmpty).join(', ');
  return Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': destination,
    if (origin != null) 'origin': '${origin.latitude},${origin.longitude}',
  });
}

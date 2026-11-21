import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const emergencyDirectory = [
  (
    name: 'Police Emergency',
    number: '15',
    icon: Icons.local_police_outlined,
    source: 'https://www.kppolice.gov.pk/phone-directory.php?tid=2',
  ),
  (
    name: 'Rescue',
    number: '1122',
    icon: Icons.medical_services_outlined,
    source: 'https://www.rescuekp.gov.pk/site/faq',
  ),
  (
    name: 'Bolo Helpline',
    number: '080022227',
    icon: Icons.support_agent,
    source: 'https://mail.swkpk.gov.pk/bolohelpline.php',
  ),
];

Future<void> openSafetyLink(BuildContext context, Uri uri) async {
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (_) {
    // Keep the number visible if no dialer or messaging app is available.
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open an app for this action.')),
    );
  }
}

class EmergencyDirectory extends StatelessWidget {
  const EmergencyDirectory({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Official services · Khyber Pakhtunkhwa',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      for (final service in emergencyDirectory)
        Card(
          child: ListTile(
            leading: Icon(service.icon),
            title: Text('${service.name} · ${service.number}'),
            subtitle: Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () =>
                    openSafetyLink(context, Uri.parse(service.source)),
                child: const Text('Official directory'),
              ),
            ),
            trailing: IconButton(
              tooltip: 'Dial ${service.name}',
              icon: const Icon(Icons.phone_outlined),
              onPressed: () => openSafetyLink(
                context,
                Uri(scheme: 'tel', path: service.number),
              ),
            ),
          ),
        ),
    ],
  );
}

class ContactActions extends StatelessWidget {
  const ContactActions(this.phone, {super.key});
  final String phone;

  @override
  Widget build(BuildContext context) => Wrap(
    children: [
      IconButton(
        tooltip: 'Open dialer',
        icon: const Icon(Icons.phone_outlined),
        onPressed: () =>
            openSafetyLink(context, Uri(scheme: 'tel', path: phone)),
      ),
      IconButton(
        tooltip: 'Open SMS composer',
        icon: const Icon(Icons.sms_outlined),
        onPressed: () =>
            openSafetyLink(context, Uri(scheme: 'sms', path: phone)),
      ),
    ],
  );
}

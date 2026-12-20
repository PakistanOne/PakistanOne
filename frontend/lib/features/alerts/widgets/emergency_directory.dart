import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

const emergencyDirectory = [
  (
    name: 'Police Emergency',
    number: '15',
    description: 'Report crime, security threats and request urgent help.',
    icon: Icons.local_police_outlined,
    source: 'https://www.kppolice.gov.pk/phone-directory.php?tid=2',
  ),
  (
    name: 'Rescue',
    number: '1122',
    description: 'Medical emergencies, accidents, fire and disaster response.',
    icon: Icons.medical_services_outlined,
    source: 'https://www.rescuekp.gov.pk/site/faq',
  ),
  (
    name: 'Bolo Helpline',
    number: '080022227',
    description: 'Confidential support and assistance for people in need.',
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
      const SnackBar(
        content: AppText('Could not open an app for this action.'),
      ),
    );
  }
}

class EmergencyDirectory extends StatelessWidget {
  const EmergencyDirectory({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AppText(
        'Official Emergency Services',
        style: TextStyle(
          color: Color(0xFF17211C),
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 10),
      for (final service in emergencyDirectory)
        Container(
          margin: const EdgeInsets.only(bottom: 9),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F8F4),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE1ECE5)),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE0EBE4)),
                ),
                child: Icon(service.icon, color: const Color(0xFF08734F)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      service.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF17211C),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    AppText(
                      service.number,
                      style: const TextStyle(
                        color: Color(0xFF17211C),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    AppText(
                      service.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF68766E),
                        fontSize: 10.5,
                        height: 1.2,
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          openSafetyLink(context, Uri.parse(service.source)),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 26),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: const Color(0xFF08734F),
                      ),
                      child: const AppText('Official directory'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () => openSafetyLink(
                  context,
                  Uri(scheme: 'tel', path: service.number),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF08734F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 11,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.call_rounded, size: 15),
                label: AppText('Call ${service.number}'),
              ),
            ],
          ),
        ),
    ],
  );
}

class ContactActions extends StatelessWidget {
  const ContactActions(this.phone, {super.key});
  final String phone;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _ContactActionButton(
        icon: Icons.call_outlined,
        label: 'Call',
        onTap: () => openSafetyLink(context, Uri(scheme: 'tel', path: phone)),
      ),
      const SizedBox(width: 6),
      _ContactActionButton(
        icon: Icons.chat_bubble_outline_rounded,
        label: 'Message',
        onTap: () => openSafetyLink(context, Uri(scheme: 'sms', path: phone)),
      ),
    ],
  );
}

class _ContactActionButton extends StatelessWidget {
  const _ContactActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFF08734F),
      side: const BorderSide(color: Color(0xFFD9E8DF)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    icon: Icon(icon, size: 14),
    label: AppText(label, style: const TextStyle(fontSize: 10)),
  );
}
